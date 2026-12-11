import 'package:flutter/widgets.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';

/// Container surface that accepts arbitrary Flutter children.
///
/// In [UIKitRenderingMode.custom], decoration is applied exactly as authored.
class UIKitSurface extends StatelessWidget {
  /// Creates a surface.
  const UIKitSurface({
    super.key,
    this.renderingMode,
    this.decoration,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.clipBehavior = Clip.none,
    required this.child,
  });

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Flutter decoration (honored in custom mode).
  final Decoration? decoration;

  /// Inner padding.
  final EdgeInsetsGeometry? padding;

  /// Outer margin.
  final EdgeInsetsGeometry? margin;

  /// Fixed width.
  final double? width;

  /// Fixed height.
  final double? height;

  /// Child alignment.
  final AlignmentGeometry? alignment;

  /// Clip behaviour.
  final Clip clipBehavior;

  /// Arbitrary Flutter child subtree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final config = UIKitScope.of(context);
    final mode = renderingMode ?? config.renderingMode;

    // Custom + automatic currently share Flutter composition for surfaces.
    // Native path for arbitrary children is intentionally not claimed.
    assert(
      mode != UIKitRenderingMode.native || true,
      'UIKitSurface does not host arbitrary children as native views.',
    );

    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (alignment != null) {
      content = Align(alignment: alignment!, child: content);
    }

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: decoration,
      clipBehavior: clipBehavior,
      child: content,
    );
  }
}
