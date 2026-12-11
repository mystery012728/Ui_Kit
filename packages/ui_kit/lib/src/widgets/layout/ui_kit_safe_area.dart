import 'package:flutter/widgets.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Safe area inset wrapper.
///
/// **Renderer:** Flutter [SafeArea] (all modes). Native inset host → N/A.
class UIKitSafeArea extends StatelessWidget {
  /// Creates a safe area.
  const UIKitSafeArea({
    super.key,
    required this.child,
    this.left = true,
    this.top = true,
    this.right = true,
    this.bottom = true,
    this.minimum = EdgeInsets.zero,
    this.maintainBottomViewPadding = false,
    this.renderingMode,
  });

  /// Child.
  final Widget child;

  /// Whether to avoid left inset.
  final bool left;

  /// Whether to avoid top inset.
  final bool top;

  /// Whether to avoid right inset.
  final bool right;

  /// Whether to avoid bottom inset.
  final bool bottom;

  /// Minimum padding.
  final EdgeInsets minimum;

  /// Maintain bottom view padding.
  final bool maintainBottomViewPadding;

  /// Optional mode override (documented for API consistency).
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return SafeArea(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      minimum: minimum,
      maintainBottomViewPadding: maintainBottomViewPadding,
      child: child,
    );
  }
}
