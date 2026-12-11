import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';
import '../effects/ui_kit_liquid_glass.dart';

/// Increment / decrement stepper.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI glass
/// stepper (whole-number [value]/[min]/[max]/[step] only; fractional values
/// fall back to Flutter); automatic → Cupertino / IconButton pair on glass
/// chrome; custom → IconButton pair.
class UIKitStepper extends StatefulWidget {
  /// Creates a stepper.
  const UIKitStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.renderingMode,
    this.semanticLabel,
    this.useLiquidGlass,
  });

  /// Current value.
  final double value;

  /// Change callback.
  final ValueChanged<double>? onChanged;

  /// Minimum.
  final double min;

  /// Maximum.
  final double max;

  /// Step size.
  final double step;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// A11y label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitStepper> createState() => _UIKitStepperState();
}

class _UIKitStepperState extends State<UIKitStepper>
    with UIKitPlatformViewMixin<UIKitStepper> {
  static bool _isWhole(double v) => v.isFinite && v == v.roundToDouble();

  bool get _integral =>
      _isWhole(widget.value) &&
      _isWhole(widget.min) &&
      _isWhole(widget.max) &&
      _isWhole(widget.step) &&
      widget.step > 0;

  @override
  String get nativeViewType => UIKitNativeViewTypes.stepper;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'value': widget.value.clamp(widget.min, widget.max).round(),
    'step': widget.step.round(),
    'min': widget.min.round(),
    'max': widget.max.round(),
  };

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    final next = call.arguments;
    if (call.method == 'onChanged' && next is num) {
      widget.onChanged?.call(next.toDouble());
      reconcileNativeValue();
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final enabled = widget.onChanged != null;

    if (_integral &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        )) {
      Widget native = uiKitNativeEnabled(
        enabled: enabled,
        child: nativeGlassView(estimatedSize: const Size(160, 44)),
      );
      if (widget.semanticLabel != null) {
        native = Semantics(
          label: widget.semanticLabel,
          value: '${widget.value.round()}',
          child: native,
        );
      }
      return native;
    }

    return _buildFlutter(context, mode, enabled);
  }

  Widget _buildFlutter(
    BuildContext context,
    UIKitRenderingMode mode,
    bool enabled,
  ) {
    final value = widget.value;
    final min = widget.min;
    final max = widget.max;
    final step = widget.step;
    final onChanged = widget.onChanged;

    Widget child;
    if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: !enabled || value <= min
                ? null
                : () => onChanged!((value - step).clamp(min, max)),
            child: const Icon(CupertinoIcons.minus_circle),
          ),
          Text('$value'),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: !enabled || value >= max
                ? null
                : () => onChanged!((value + step).clamp(min, max)),
            child: const Icon(CupertinoIcons.plus_circle),
          ),
        ],
      );
    } else {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: !enabled || value <= min
                ? null
                : () => onChanged!((value - step).clamp(min, max)),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$value'),
          IconButton(
            onPressed: !enabled || value >= max
                ? null
                : () => onChanged!((value + step).clamp(min, max)),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      );
    }

    if (widget.semanticLabel != null) {
      child = Semantics(
        label: widget.semanticLabel,
        value: '$value',
        child: child,
      );
    }

    final wantGlass = widget.useLiquidGlass ?? true;
    if (!wantGlass ||
        uiKitUseCustom(mode) ||
        Theme.of(context).platform != TargetPlatform.iOS) {
      return child;
    }

    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.control,
      interactive: enabled,
      cornerRadius: 100,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      renderingMode: mode,
      child: child,
    );
  }
}
