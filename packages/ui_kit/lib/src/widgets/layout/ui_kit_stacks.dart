import 'package:flutter/widgets.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Vertical stack (Column).
///
/// **Renderer:** Flutter [Column]. Native → not applicable.
class UIKitVStack extends StatelessWidget {
  /// Creates a vertical stack.
  const UIKitVStack({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.spacing = 0,
    this.renderingMode,
  });

  /// Children.
  final List<Widget> children;

  /// Main axis alignment.
  final MainAxisAlignment mainAxisAlignment;

  /// Cross axis alignment.
  final CrossAxisAlignment crossAxisAlignment;

  /// Main axis size.
  final MainAxisSize mainAxisSize;

  /// Gap between children.
  final double spacing;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      spacing: spacing,
      children: children,
    );
  }
}

/// Horizontal stack (Row).
///
/// **Renderer:** Flutter [Row]. Native → not applicable.
class UIKitHStack extends StatelessWidget {
  /// Creates a horizontal stack.
  const UIKitHStack({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.spacing = 0,
    this.renderingMode,
  });

  /// Children.
  final List<Widget> children;

  /// Main axis alignment.
  final MainAxisAlignment mainAxisAlignment;

  /// Cross axis alignment.
  final CrossAxisAlignment crossAxisAlignment;

  /// Main axis size.
  final MainAxisSize mainAxisSize;

  /// Gap between children.
  final double spacing;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      spacing: spacing,
      children: children,
    );
  }
}

/// Z-axis stack.
///
/// **Renderer:** Flutter [Stack]. Native → not applicable.
class UIKitZStack extends StatelessWidget {
  /// Creates a z-stack.
  const UIKitZStack({
    super.key,
    required this.children,
    this.alignment = AlignmentDirectional.topStart,
    this.fit = StackFit.loose,
    this.clipBehavior = Clip.hardEdge,
    this.renderingMode,
  });

  /// Children.
  final List<Widget> children;

  /// Alignment.
  final AlignmentGeometry alignment;

  /// Fit.
  final StackFit fit;

  /// Clip.
  final Clip clipBehavior;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return Stack(
      alignment: alignment,
      fit: fit,
      clipBehavior: clipBehavior,
      children: children,
    );
  }
}
