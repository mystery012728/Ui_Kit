import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';
import 'ui_kit_bar_action.dart';

/// Bottom toolbar of icon actions.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → native glass
/// toolbar of SF Symbol buttons; automatic → Cupertino buttons on a bar /
/// [BottomAppBar]; custom → [BottomAppBar].
class UIKitToolbar extends StatefulWidget {
  /// Creates a toolbar.
  const UIKitToolbar({
    super.key,
    this.actions = const <UIKitBarAction>[],
    this.height = 50,
    this.backgroundColor,
    this.renderingMode,
    this.useLiquidGlass,
  });

  /// Toolbar actions, laid out evenly.
  final List<UIKitBarAction> actions;

  /// Bar height. Width always fills the parent.
  final double height;

  /// Flutter fallback background.
  final Color? backgroundColor;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitToolbar> createState() => _UIKitToolbarState();
}

class _UIKitToolbarState extends State<UIKitToolbar>
    with UIKitPlatformViewMixin<UIKitToolbar> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.toolbar;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'actions': [
      for (final a in widget.actions)
        <String, dynamic>{
          'id': a.id,
          'sfSymbol': a.resolvedSfSymbol,
          'tint': uiKitColorToArgbOrNull(a.tint),
          'iconColor': uiKitColorToArgbOrNull(a.iconColor),
        },
    ],
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method != 'onAction') return null;
    for (final a in widget.actions) {
      if (a.id == call.arguments) {
        a.onPressed?.call();
        break;
      }
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);

    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      return nativeGlassView(width: double.infinity, height: widget.height);
    }

    if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      return ColoredBox(
        color:
            widget.backgroundColor ??
            CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: widget.height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final a in widget.actions)
                  Semantics(
                    button: true,
                    label: a.semanticLabel,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: a.onPressed,
                      child: Icon(a.fallbackIcon, color: a.iconColor),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return BottomAppBar(
      color: widget.backgroundColor,
      height: widget.height + 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final a in widget.actions)
            IconButton(
              icon: Icon(a.fallbackIcon),
              color: a.iconColor,
              tooltip: a.semanticLabel,
              onPressed: a.onPressed,
            ),
        ],
      ),
    );
  }
}
