import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../effects/ui_kit_liquid_glass.dart';

/// Style tokens for [UIKitSlider] in custom mode.
class UIKitSliderStyle {
  /// Creates slider style overrides.
  const UIKitSliderStyle({
    this.activeColor,
    this.thumbColor,
    this.inactiveColor,
  });

  /// Active track / accent color.
  final Color? activeColor;

  /// Thumb color.
  final Color? thumbColor;

  /// Inactive track color.
  final Color? inactiveColor;
}

/// Cross-platform slider with native / automatic / custom rendering modes.
///
/// On iOS automatic/native with Liquid Glass enabled, embeds a real SwiftUI
/// `Slider` (continuous only — [divisions] falls back to Flutter on glass
/// chrome).
class UIKitSlider extends StatefulWidget {
  /// Creates a slider.
  const UIKitSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.renderingMode,
    this.style,
    this.semanticLabel,
    this.useLiquidGlass,
    this.tint,
  });

  /// Current value.
  final double value;

  /// Change callback. Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// Minimum value.
  final double min;

  /// Maximum value.
  final double max;

  /// Discrete division count.
  final int? divisions;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Optional custom style (honored in custom mode).
  final UIKitSliderStyle? style;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  /// Native track tint (defaults to [UIKitSliderStyle.activeColor]).
  final Color? tint;

  @override
  State<UIKitSlider> createState() => _UIKitSliderState();
}

class _UIKitSliderState extends State<UIKitSlider>
    with UIKitPlatformViewMixin<UIKitSlider> {
  double get value => widget.value;
  double get min => widget.min;
  double get max => widget.max;
  int? get divisions => widget.divisions;
  ValueChanged<double>? get onChanged => widget.onChanged;
  UIKitSliderStyle? get style => widget.style;

  @override
  String get nativeViewType => UIKitNativeViewTypes.slider;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'value': value.clamp(min, max).toDouble(),
    'min': min,
    'max': max,
    'tint': uiKitColorToArgbOrNull(widget.tint ?? style?.activeColor),
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    final next = call.arguments;
    if (call.method == 'onChanged' && next is num) {
      onChanged?.call(next.toDouble());
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = widget.renderingMode ?? config.renderingMode;
    UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);

    final native =
        divisions == null &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        );

    var child = native
        ? uiKitNativeEnabled(
            enabled: onChanged != null,
            child: nativeGlassView(
              width: double.infinity,
              height: 32,
              gesture: UIKitNativeGesture.eager,
            ),
          )
        : switch (mode) {
            UIKitRenderingMode.native ||
            UIKitRenderingMode.automatic => _buildAutomatic(context),
            UIKitRenderingMode.custom => _buildCustom(context),
          };

    if (widget.semanticLabel != null) {
      child = Semantics(
        slider: true,
        value: value.toStringAsFixed(2),
        label: widget.semanticLabel,
        enabled: onChanged != null,
        child: child,
      );
    }

    final wantGlass = widget.useLiquidGlass ?? true;
    if (native ||
        !wantGlass ||
        mode == UIKitRenderingMode.custom ||
        Theme.of(context).platform != TargetPlatform.iOS) {
      return child;
    }

    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.slider,
      style: UIKitGlassStyle.regular,
      interactive: true,
      cornerRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      renderingMode: mode,
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isCupertino =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    if (isCupertino) {
      return CupertinoSlider(
        value: value.clamp(min, max),
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: style?.activeColor,
        thumbColor: style?.thumbColor ?? CupertinoColors.white,
      );
    }

    return Slider(
      value: value.clamp(min, max),
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      activeColor: style?.activeColor,
      inactiveColor: style?.inactiveColor,
      thumbColor: style?.thumbColor,
    );
  }

  Widget _buildCustom(BuildContext context) {
    return Slider(
      value: value.clamp(min, max),
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      activeColor: style?.activeColor,
      inactiveColor: style?.inactiveColor,
      thumbColor: style?.thumbColor,
    );
  }
}
