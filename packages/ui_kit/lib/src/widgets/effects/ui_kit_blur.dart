import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Flutter backdrop blur effect.
///
/// **Renderer:** Flutter [ImageFilter.blur] (adaptive / custom).
/// This is **not** system Liquid Glass. Native OS materials → use [UIKitGlass]
/// with honest availability checks (currently adaptive blur fallback).
class UIKitBlur extends StatelessWidget {
  /// Creates a blur wrapper.
  const UIKitBlur({
    super.key,
    required this.child,
    this.sigmaX = 12,
    this.sigmaY = 12,
    this.tileMode = TileMode.clamp,
    this.renderingMode,
  });

  /// Child drawn above the blur of content behind this widget's bounds
  /// when used with a backdrop (see [UIKitBlur.backdrop]).
  final Widget child;

  /// Horizontal blur sigma.
  final double sigmaX;

  /// Vertical blur sigma.
  final double sigmaY;

  /// Tile mode.
  final TileMode tileMode;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Backdrop blur over existing content.
  const UIKitBlur.backdrop({
    super.key,
    required this.child,
    this.sigmaX = 12,
    this.sigmaY = 12,
    this.tileMode = TileMode.clamp,
    this.renderingMode,
  });

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: sigmaX,
          sigmaY: sigmaY,
          tileMode: tileMode,
        ),
        child: child,
      ),
    );
  }
}
