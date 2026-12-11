import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Navigation drawer.
///
/// **Renderer:** Flutter [Drawer] for automatic + custom.
/// iOS typically prefers sheets / push; this remains Material-style on all
/// platforms unless custom [child] is authored. Native → not applicable yet.
class UIKitDrawer extends StatelessWidget {
  /// Creates a drawer.
  const UIKitDrawer({
    super.key,
    required this.child,
    this.renderingMode,
    this.backgroundColor,
    this.width,
    this.semanticLabel,
  });

  /// Drawer body (arbitrary Flutter children).
  final Widget child;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Background color.
  final Color? backgroundColor;

  /// Drawer width.
  final double? width;

  /// Accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    final drawer = Drawer(
      backgroundColor: backgroundColor,
      width: width,
      child: child,
    );
    if (semanticLabel == null) return drawer;
    return Semantics(label: semanticLabel, child: drawer);
  }
}
