import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Adaptive divider.
///
/// **Renderer:** automatic → Cupertino / Divider; custom → Divider; native → N/A.
class UIKitDivider extends StatelessWidget {
  /// Creates a divider.
  const UIKitDivider({
    super.key,
    this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.renderingMode,
  });

  /// Layout height.
  final double? height;

  /// Line thickness.
  final double? thickness;

  /// Start indent.
  final double? indent;

  /// End indent.
  final double? endIndent;

  /// Color.
  final Color? color;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      return Container(
        height: height ?? 1,
        margin: EdgeInsetsDirectional.only(
          start: indent ?? 0,
          end: endIndent ?? 0,
        ),
        color: color ?? CupertinoColors.separator.resolveFrom(context),
      );
    }

    return Divider(
      height: height,
      thickness: thickness,
      indent: indent,
      endIndent: endIndent,
      color: color,
    );
  }
}

/// Flexible / fixed spacer.
///
/// **Renderer:** Flutter [SizedBox] / [Spacer]. Native → N/A.
class UIKitSpacer extends StatelessWidget {
  /// Creates a fixed-size spacer.
  const UIKitSpacer({
    super.key,
    this.width,
    this.height,
    this.flex,
    this.renderingMode,
  });

  /// Creates an expanded flexible spacer.
  const UIKitSpacer.expand({
    super.key,
    this.flex = 1,
    this.renderingMode,
  })  : width = null,
        height = null;

  /// Width.
  final double? width;

  /// Height.
  final double? height;

  /// Flex factor (when non-null, uses [Spacer]).
  final int? flex;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);
    if (flex != null) return Spacer(flex: flex!);
    return SizedBox(width: width, height: height);
  }
}
