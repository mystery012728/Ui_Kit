import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Elevated material surface (Flutter Material, not OS materials).
///
/// **Renderer:** Flutter [Material] / [Card]-like surface.
/// Not Android system Material You chrome via platform views.
class UIKitMaterial extends StatelessWidget {
  /// Creates a material surface.
  const UIKitMaterial({
    super.key,
    required this.child,
    this.elevation = 1,
    this.color,
    this.shadowColor,
    this.borderRadius,
    this.padding,
    this.renderingMode,
  });

  /// Child.
  final Widget child;

  /// Elevation.
  final double elevation;

  /// Surface color.
  final Color? color;

  /// Shadow color.
  final Color? shadowColor;

  /// Corner radius.
  final BorderRadius? borderRadius;

  /// Padding.
  final EdgeInsetsGeometry? padding;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    final radius = borderRadius ??
        BorderRadius.circular(uiKitUseCustom(mode) ? 16 : 12);

    return Material(
      elevation: elevation,
      color: color ?? Theme.of(context).colorScheme.surface,
      shadowColor: shadowColor,
      borderRadius: radius,
      child: padding == null
          ? child
          : Padding(padding: padding!, child: child),
    );
  }
}
