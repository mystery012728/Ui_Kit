import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../../native/ui_kit_sf_symbol.dart';
import '../_internal/platform_utils.dart';
import 'ui_kit_button.dart';
import 'ui_kit_icon_button.dart';

/// One button inside a [UIKitButtonGroup]: a [label], a symbol, or both.
class UIKitGroupButton {
  /// Creates a group button.
  const UIKitGroupButton({
    required this.id,
    this.label,
    this.sfSymbol,
    this.icon,
    this.onPressed,
  }) : assert(
         label != null || sfSymbol != null || icon != null,
         'Provide a label and/or an icon.',
       );

  /// Stable identifier used to route native taps back to [onPressed].
  final String id;

  /// Optional text label.
  final String? label;

  /// Optional SF Symbol (iOS native path).
  final String? sfSymbol;

  /// Optional Flutter icon (fallbacks + SF Symbol mapping).
  final IconData? icon;

  /// Tap callback.
  final VoidCallback? onPressed;

  String? get _resolvedSfSymbol =>
      sfSymbol ?? (icon == null ? null : uiKitResolveSfSymbol(icon!));
}

/// Row of buttons that share one Liquid Glass container.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI buttons in
/// a `GlassEffectContainer` (adjacent glass merges and morphs); otherwise a
/// [Row] of [UIKitButton] / [UIKitIconButton].
class UIKitButtonGroup extends StatefulWidget {
  /// Creates a button group.
  const UIKitButtonGroup({
    super.key,
    required this.buttons,
    this.spacing = 8,
    this.renderingMode,
    this.useLiquidGlass,
  });

  /// Buttons, in order.
  final List<UIKitGroupButton> buttons;

  /// Gap between buttons.
  final double spacing;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitButtonGroup> createState() => _UIKitButtonGroupState();
}

class _UIKitButtonGroupState extends State<UIKitButtonGroup>
    with UIKitPlatformViewMixin<UIKitButtonGroup> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.buttonGroup;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'buttons': [
      for (final b in widget.buttons)
        <String, dynamic>{
          'id': b.id,
          'label': b.label,
          'sfSymbol': b._resolvedSfSymbol,
        },
    ],
    'spacing': widget.spacing,
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method != 'onPressed') return null;
    for (final b in widget.buttons) {
      if (b.id == call.arguments) {
        b.onPressed?.call();
        break;
      }
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitButtonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, widget.renderingMode);

    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      return nativeGlassView(estimatedSize: const Size(200, 44));
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.buttons.length; i++) ...[
          if (i > 0) SizedBox(width: widget.spacing),
          _fallbackButton(widget.buttons[i]),
        ],
      ],
    );
  }

  Widget _fallbackButton(UIKitGroupButton b) {
    if (b.label == null) {
      return UIKitIconButton(
        icon: b.icon ?? CupertinoIcons.circle,
        sfSymbol: b.sfSymbol,
        onPressed: b.onPressed,
        renderingMode: widget.renderingMode,
        useLiquidGlass: widget.useLiquidGlass,
      );
    }
    return UIKitButton(
      label: b.label!,
      onPressed: b.onPressed,
      leadingSymbol: b._resolvedSfSymbol,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    );
  }
}
