import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';

/// Style for [UIKitProgress].
class UIKitProgressStyle {
  /// Creates progress style.
  const UIKitProgressStyle({
    this.color,
    this.backgroundColor,
    this.minHeight = 4,
  });

  /// Active track color (also the native tint).
  final Color? color;

  /// Background track color.
  final Color? backgroundColor;

  /// Minimum bar height (Material / custom).
  final double minHeight;
}

/// Determinate progress bar with native / automatic / custom modes.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI linear
/// `ProgressView`; automatic → Cupertino / LinearProgressIndicator;
/// custom → LinearProgressIndicator with [UIKitProgressStyle].
class UIKitProgress extends StatefulWidget {
  /// Creates a progress bar.
  const UIKitProgress({
    super.key,
    required this.value,
    this.renderingMode,
    this.style,
    this.semanticLabel,
    this.useLiquidGlass,
  });

  /// Progress from 0.0 to 1.0.
  final double value;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Optional style overrides.
  final UIKitProgressStyle? style;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitProgress> createState() => _UIKitProgressState();
}

class _UIKitProgressState extends State<UIKitProgress>
    with UIKitPlatformViewMixin<UIKitProgress> {
  double get _clamped => widget.value.clamp(0.0, 1.0).toDouble();

  @override
  String get nativeViewType => UIKitNativeViewTypes.progress;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'value': _clamped,
    'tint': uiKitColorToArgbOrNull(widget.style?.color),
  };

  @override
  void didUpdateWidget(UIKitProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final clamped = _clamped;

    final Widget child;
    if (uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    )) {
      final minHeight = widget.style?.minHeight ?? 4;
      child = nativeGlassView(
        width: double.infinity,
        height: minHeight > 8 ? minHeight : 8,
        gesture: UIKitNativeGesture.none,
      );
    } else {
      child = uiKitUseCustom(mode)
          ? _buildCustom(context, clamped)
          : _buildAutomatic(context, clamped);
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      label: widget.semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context, double clamped) {
    if (uiKitIsCupertino(context)) {
      return CupertinoActivityIndicator.partiallyRevealed(
        progress: clamped,
        color: widget.style?.color,
      );
    }

    return _buildCustom(context, clamped);
  }

  Widget _buildCustom(BuildContext context, double clamped) {
    return LinearProgressIndicator(
      value: clamped,
      color: widget.style?.color,
      backgroundColor: widget.style?.backgroundColor,
      minHeight: widget.style?.minHeight ?? 4,
    );
  }
}
