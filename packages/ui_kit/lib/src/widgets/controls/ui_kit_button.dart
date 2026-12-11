import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';

/// Cross-platform button with native / automatic / custom rendering modes.
///
/// On iOS in automatic/native modes with Liquid Glass enabled, embeds a real
/// SwiftUI control (label + optional SF Symbols + `glassEffect` on iOS 26+).
class UIKitButton extends StatefulWidget {
  /// Creates a button.
  const UIKitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.renderingMode,
    this.isDestructive = false,
    this.style,
    this.useLiquidGlass,
    this.leadingSymbol,
    this.trailingSymbol,
    this.tint,
    this.labelColor,
    this.borderRadius,
  });

  /// Button label (rendered natively on the iOS glass path).
  final String label;

  /// Press callback. Null disables the button.
  final VoidCallback? onPressed;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Whether this action is destructive.
  final bool isDestructive;

  /// Optional custom [ButtonStyle] used in custom mode.
  final ButtonStyle? style;

  /// Override Liquid Glass / native control (null = follow config).
  final bool? useLiquidGlass;

  /// Optional leading SF Symbol name (iOS native path).
  final String? leadingSymbol;

  /// Optional trailing SF Symbol name (iOS native path).
  final String? trailingSymbol;

  /// Optional glass tint (iOS native path).
  final Color? tint;

  /// Optional native label color.
  final Color? labelColor;

  /// Optional corner radius; null → capsule on native path.
  final double? borderRadius;

  @override
  State<UIKitButton> createState() => _UIKitButtonState();
}

class _UIKitButtonState extends State<UIKitButton>
    with UIKitPlatformViewMixin<UIKitButton> {
  @override
  String get nativeViewType => UIKitNativeViewTypes.button;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() {
    final config = UIKitScope.of(context);
    final tint = widget.tint ??
        (widget.isDestructive ? const Color(0xCCFF3B30) : null);
    return <String, dynamic>{
      'title': widget.label,
      'leadingSymbol': widget.leadingSymbol,
      'trailingSymbol': widget.trailingSymbol,
      'tint': tint == null ? null : uiKitColorToArgb(tint),
      'labelColor':
          widget.labelColor == null ? null : uiKitColorToArgb(widget.labelColor!),
      'cornerRadius': widget.borderRadius,
      'interactive': widget.onPressed != null,
      'respectAccessibility': config.respectAccessibilitySettings,
      'enabled': widget.onPressed != null,
    };
  }

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method == 'onPressed') widget.onPressed?.call();
    return null;
  }

  Size _estimatedSize() {
    final tp = TextPainter(
      text: TextSpan(
        text: widget.label,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    const iconWidth = 20.0;
    const iconSpacing = 6.0;
    const hPadding = 40.0;
    const vPadding = 24.0;
    var width = tp.width + hPadding;
    if (widget.leadingSymbol != null) width += iconWidth + iconSpacing;
    if (widget.trailingSymbol != null) width += iconWidth + iconSpacing;
    return Size(width.ceilToDouble(), (tp.height + vPadding).ceilToDouble());
  }

  @override
  void didUpdateWidget(UIKitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = widget.renderingMode ?? config.renderingMode;
    UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);

    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      return nativeGlassView(estimatedSize: _estimatedSize());
    }

    switch (mode) {
      case UIKitRenderingMode.native:
      case UIKitRenderingMode.automatic:
        return _buildAutomatic(context);
      case UIKitRenderingMode.custom:
        return _buildCustom(context);
    }
  }

  Widget _buildAutomatic(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isCupertino = platform == TargetPlatform.iOS ||
        platform == TargetPlatform.macOS;

    if (isCupertino) {
      return CupertinoButton(
        onPressed: widget.onPressed,
        color: widget.isDestructive ? CupertinoColors.destructiveRed : null,
        child: Text(widget.label),
      );
    }

    if (widget.isDestructive) {
      return FilledButton(
        onPressed: widget.onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
        child: Text(widget.label),
      );
    }

    return FilledButton(
      onPressed: widget.onPressed,
      child: Text(widget.label),
    );
  }

  Widget _buildCustom(BuildContext context) {
    return ElevatedButton(
      onPressed: widget.onPressed,
      style: widget.style,
      child: Text(widget.label),
    );
  }
}
