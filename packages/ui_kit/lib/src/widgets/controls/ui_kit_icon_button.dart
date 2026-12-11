import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../../native/ui_kit_sf_symbol.dart';

/// Cross-platform icon button with native / automatic / custom rendering modes.
///
/// On iOS automatic/native with Liquid Glass enabled, embeds a real SwiftUI
/// circular glass button with an SF Symbol (from [sfSymbol] or icon mapping).
class UIKitIconButton extends StatefulWidget {
  /// Creates an icon button.
  const UIKitIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.renderingMode,
    this.color,
    this.iconSize,
    this.style,
    this.semanticLabel,
    this.useLiquidGlass,
    this.sfSymbol,
    this.tint,
    this.size = 44,
  });

  /// Icon to display (Flutter fallback + SF Symbol mapping).
  final IconData icon;

  /// Press callback. Null disables the button.
  final VoidCallback? onPressed;

  /// Optional tooltip (Material path / a11y).
  final String? tooltip;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Icon color override.
  final Color? color;

  /// Icon size override.
  final double? iconSize;

  /// Optional custom [ButtonStyle] used in custom mode.
  final ButtonStyle? style;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Explicit SF Symbol for the iOS native path (preferred over [icon] mapping).
  final String? sfSymbol;

  /// Optional glass tint (iOS native path).
  final Color? tint;

  /// Diameter of the circular native control.
  final double size;

  @override
  State<UIKitIconButton> createState() => _UIKitIconButtonState();
}

class _UIKitIconButtonState extends State<UIKitIconButton>
    with UIKitPlatformViewMixin<UIKitIconButton> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.iconButton;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() {
    final config = UIKitScope.of(context);
    return <String, dynamic>{
      'sfSymbol': uiKitResolveSfSymbol(widget.icon, sfSymbol: widget.sfSymbol),
      'size': widget.size,
      'iconSize': widget.iconSize ?? 20,
      'tint': widget.tint == null ? null : uiKitColorToArgb(widget.tint!),
      'iconColor':
          widget.color == null ? null : uiKitColorToArgb(widget.color!),
      'interactive': widget.onPressed != null,
      'enabled': widget.onPressed != null,
      'respectAccessibility': config.respectAccessibilitySettings,
    };
  }

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method == 'onPressed') widget.onPressed?.call();
    return null;
  }

  @override
  void didUpdateWidget(UIKitIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = widget.renderingMode ?? config.renderingMode;
    UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);

    Widget child;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      child = nativeGlassView(
        estimatedSize: Size(widget.size, widget.size),
      );
    } else {
      child = switch (mode) {
        UIKitRenderingMode.native || UIKitRenderingMode.automatic =>
          _buildAutomatic(context),
        UIKitRenderingMode.custom => _buildCustom(context),
      };
    }

    if (widget.semanticLabel != null) {
      child = Semantics(
        button: true,
        label: widget.semanticLabel,
        enabled: widget.onPressed != null,
        child: child,
      );
    }
    return child;
  }

  Widget _buildAutomatic(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isCupertino = platform == TargetPlatform.iOS ||
        platform == TargetPlatform.macOS;

    if (isCupertino) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: widget.onPressed,
        child: Icon(
          widget.icon,
          size: widget.iconSize,
          color: widget.color,
          semanticLabel: widget.semanticLabel,
        ),
      );
    }

    return IconButton(
      onPressed: widget.onPressed,
      icon: Icon(
        widget.icon,
        size: widget.iconSize,
        semanticLabel: widget.semanticLabel,
      ),
      color: widget.color,
      tooltip: widget.tooltip,
      iconSize: widget.iconSize,
    );
  }

  Widget _buildCustom(BuildContext context) {
    return IconButton(
      onPressed: widget.onPressed,
      icon: Icon(
        widget.icon,
        size: widget.iconSize,
        semanticLabel: widget.semanticLabel,
      ),
      color: widget.color,
      tooltip: widget.tooltip,
      iconSize: widget.iconSize,
      style: widget.style,
    );
  }
}
