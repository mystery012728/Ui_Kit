import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Adaptive list tile.
///
/// **Renderer:** automatic → CupertinoListTile / ListTile;
/// custom → ListTile; native → not yet.
class UIKitListTile extends StatelessWidget {
  /// Creates a list tile.
  const UIKitListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.renderingMode,
    this.semanticLabel,
  });

  /// Leading widget.
  final Widget? leading;

  /// Title.
  final Widget? title;

  /// Subtitle.
  final Widget? subtitle;

  /// Trailing.
  final Widget? trailing;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    final child = (!uiKitUseCustom(mode) && uiKitIsCupertino(context))
        ? CupertinoListTile(
            leading: leading,
            title: title ?? const SizedBox.shrink(),
            subtitle: subtitle,
            trailing: trailing,
            onTap: onTap,
          )
        : ListTile(
            leading: leading,
            title: title,
            subtitle: subtitle,
            trailing: trailing,
            onTap: onTap,
          );

    if (semanticLabel == null) return child;
    return Semantics(label: semanticLabel, button: onTap != null, child: child);
  }
}
