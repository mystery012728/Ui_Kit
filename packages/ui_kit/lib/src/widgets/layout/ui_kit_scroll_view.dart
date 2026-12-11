import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Adaptive scroll view.
///
/// **Renderer:** automatic → CustomScrollView / SingleChildScrollView;
/// custom → same with authored physics; native → not applicable.
class UIKitScrollView extends StatelessWidget {
  /// Creates a scroll view with a single [child].
  const UIKitScrollView({
    super.key,
    required this.child,
    this.controller,
    this.padding,
    this.physics,
    this.reverse = false,
    this.renderingMode,
  });

  /// Scrollable child.
  final Widget child;

  /// Scroll controller.
  final ScrollController? controller;

  /// Padding.
  final EdgeInsetsGeometry? padding;

  /// Scroll physics.
  final ScrollPhysics? physics;

  /// Reverse scroll direction.
  final bool reverse;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    final resolvedPhysics = physics ??
        (uiKitUseCustom(mode)
            ? const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              )
            : uiKitIsCupertino(context)
                ? const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  )
                : null);

    return SingleChildScrollView(
      controller: controller,
      padding: padding,
      physics: resolvedPhysics,
      reverse: reverse,
      child: child,
    );
  }
}

/// Simple list builder wrapper.
///
/// **Renderer:** Flutter [ListView.builder]. Native → not applicable.
class UIKitList extends StatelessWidget {
  /// Creates a list.
  const UIKitList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.separatorBuilder,
    this.renderingMode,
  });

  /// Item count.
  final int itemCount;

  /// Item builder.
  final IndexedWidgetBuilder itemBuilder;

  /// Controller.
  final ScrollController? controller;

  /// Padding.
  final EdgeInsetsGeometry? padding;

  /// Physics.
  final ScrollPhysics? physics;

  /// Shrink wrap.
  final bool shrinkWrap;

  /// Optional separator builder.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);

    if (separatorBuilder != null) {
      return ListView.separated(
        controller: controller,
        padding: padding,
        physics: physics,
        shrinkWrap: shrinkWrap,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        separatorBuilder: separatorBuilder!,
      );
    }

    return ListView.builder(
      controller: controller,
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
