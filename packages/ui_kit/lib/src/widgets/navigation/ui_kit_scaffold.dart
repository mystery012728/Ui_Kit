import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Adaptive page scaffold.
///
/// **Renderer:** Flutter [Scaffold] for automatic + custom. Top chrome should
/// be [UIKitNavigationBar] (or any [PreferredSizeWidget]), which itself
/// adapts Cupertino vs Material. Native platform chrome → not yet.
class UIKitScaffold extends StatelessWidget {
  /// Creates a scaffold.
  const UIKitScaffold({
    super.key,
    required this.body,
    this.navigationBar,
    this.drawer,
    this.endDrawer,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.renderingMode,
  });

  /// Page body.
  final Widget body;

  /// Top navigation bar ([UIKitNavigationBar] / [AppBar] / etc.).
  final PreferredSizeWidget? navigationBar;

  /// Optional drawer.
  final Widget? drawer;

  /// Optional end drawer.
  final Widget? endDrawer;

  /// Optional FAB.
  final Widget? floatingActionButton;

  /// Optional bottom bar.
  final Widget? bottomNavigationBar;

  /// Background color.
  final Color? backgroundColor;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);

    return Scaffold(
      appBar: navigationBar,
      body: body,
      drawer: drawer,
      endDrawer: endDrawer,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      backgroundColor: backgroundColor,
    );
  }
}
