import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../_internal/platform_utils.dart';

/// Indeterminate activity / spinner with native / automatic / custom modes.
///
/// **Renderer:** iOS automatic/native with Liquid Glass → SwiftUI circular
/// `ProgressView` (while [animating]); automatic → CupertinoActivityIndicator
/// / CircularProgressIndicator; custom → CircularProgressIndicator.
class UIKitActivityIndicator extends StatefulWidget {
  /// Creates an activity indicator.
  const UIKitActivityIndicator({
    super.key,
    this.animating = true,
    this.radius = 10,
    this.color,
    this.renderingMode,
    this.semanticLabel,
    this.useLiquidGlass,
  });

  /// Whether the indicator is animating.
  final bool animating;

  /// Cupertino radius / Material size hint.
  final double radius;

  /// Indicator color.
  final Color? color;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Accessibility label.
  final String? semanticLabel;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitActivityIndicator> createState() => _UIKitActivityIndicatorState();
}

class _UIKitActivityIndicatorState extends State<UIKitActivityIndicator>
    with UIKitPlatformViewMixin<UIKitActivityIndicator> {
  double get _diameter => widget.radius * 2;

  @override
  String get nativeViewType => UIKitNativeViewTypes.activityIndicator;

  @override
  Map<String, dynamic> buildNativeParams() => <String, dynamic>{
    'size': _diameter,
    'tint': uiKitColorToArgbOrNull(widget.color),
  };

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);

    final Widget child;
    if (widget.animating &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        )) {
      // No channel on the native host: recreate it when config changes.
      child = KeyedSubtree(
        key: ValueKey<Object?>(Object.hash(_diameter, widget.color)),
        child: nativeGlassView(
          width: _diameter,
          height: _diameter,
          gesture: UIKitNativeGesture.none,
        ),
      );
    } else {
      child = uiKitUseCustom(mode)
          ? _buildCustom(context)
          : _buildAutomatic(context);
    }

    if (widget.semanticLabel == null) return child;
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: widget.animating,
      child: child,
    );
  }

  Widget _buildAutomatic(BuildContext context) {
    if (uiKitIsCupertino(context)) {
      return CupertinoActivityIndicator(
        animating: widget.animating,
        radius: widget.radius,
        color: widget.color,
      );
    }

    return _buildCustom(context);
  }

  Widget _buildCustom(BuildContext context) {
    if (!widget.animating) {
      return SizedBox(width: _diameter, height: _diameter);
    }

    return SizedBox(
      width: _diameter,
      height: _diameter,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: widget.color),
    );
  }
}
