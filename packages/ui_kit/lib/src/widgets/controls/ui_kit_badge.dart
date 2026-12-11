import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';

/// Small badge / count chip.
///
/// **Renderer:** Flutter badge decoration (all modes). Native → not yet.
class UIKitBadge extends StatelessWidget {
  /// Creates a badge.
  const UIKitBadge({
    super.key,
    required this.label,
    this.color,
    this.foregroundColor,
    this.renderingMode,
  });

  /// Badge text.
  final String label;

  /// Background color.
  final Color? color;

  /// Text color.
  final Color? foregroundColor;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    final bg = color ?? Theme.of(context).colorScheme.error;
    final fg = foregroundColor ?? Theme.of(context).colorScheme.onError;

    return Semantics(
      label: label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: uiKitUseCustom(mode) ? 8 : 6,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(uiKitUseCustom(mode) ? 10 : 99),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
        ),
      ),
    );
  }
}

/// Filter / action chip.
///
/// **Renderer:** Flutter [Chip] / [FilterChip]. Native → not yet.
class UIKitChip extends StatelessWidget {
  /// Creates a chip.
  const UIKitChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.avatar,
    this.renderingMode,
  });

  /// Label.
  final String label;

  /// Selected state.
  final bool selected;

  /// Selection callback (makes it a filter chip).
  final ValueChanged<bool>? onSelected;

  /// Delete callback.
  final VoidCallback? onDeleted;

  /// Optional avatar.
  final Widget? avatar;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  @override
  Widget build(BuildContext context) {
    uiKitResolveMode(context, renderingMode);

    if (onSelected != null) {
      return FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        avatar: avatar,
      );
    }

    return Chip(
      label: Text(label),
      avatar: avatar,
      onDeleted: onDeleted,
    );
  }
}
