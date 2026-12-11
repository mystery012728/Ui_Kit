import 'package:flutter/widgets.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Generic container accepting arbitrary Flutter children.
///
/// **Renderer:** Flutter [Container] (all modes). Native → not applicable.
class UIKitContainer extends StatelessWidget {
  /// Creates a container.
  const UIKitContainer({
    super.key,
    this.alignment,
    this.padding,
    this.color,
    this.decoration,
    this.foregroundDecoration,
    this.width,
    this.height,
    this.constraints,
    this.margin,
    this.transform,
    this.clipBehavior = Clip.none,
    this.renderingMode,
    this.child,
  });

  /// Child alignment.
  final AlignmentGeometry? alignment;

  /// Inner padding.
  final EdgeInsetsGeometry? padding;

  /// Solid background color.
  final Color? color;

  /// Decoration.
  final Decoration? decoration;

  /// Foreground decoration.
  final Decoration? foregroundDecoration;

  /// Width.
  final double? width;

  /// Height.
  final double? height;

  /// Constraints.
  final BoxConstraints? constraints;

  /// Margin.
  final EdgeInsetsGeometry? margin;

  /// Transform.
  final Matrix4? transform;

  /// Clip.
  final Clip clipBehavior;

  /// Mode override (API consistency).
  final UIKitRenderingMode? renderingMode;

  /// Child.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return Container(
      alignment: alignment,
      padding: padding,
      color: color,
      decoration: decoration,
      foregroundDecoration: foregroundDecoration,
      width: width,
      height: height,
      constraints: constraints,
      margin: margin,
      transform: transform,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}
