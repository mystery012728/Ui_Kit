import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';
import 'ui_kit_dialog.dart';
import 'ui_kit_menu_entry.dart';

/// Long-press context menu (Cupertino preview · Material popup).
///
/// iOS / macOS automatic → [CupertinoContextMenu]; Material / custom →
/// long-press [showMenu] with icons and destructive styling.
class UIKitContextMenu extends StatelessWidget {
  /// Creates a context menu around [child].
  const UIKitContextMenu({
    super.key,
    required this.child,
    required this.actions,
    this.renderingMode,
  });

  /// Widget that receives the long-press.
  final Widget child;

  /// Menu rows (dividers allowed on Material; Cupertino lists actions only).
  final List<UIKitMenuEntry> actions;

  /// Optional mode override.
  final UIKitRenderingMode? renderingMode;

  List<UIKitMenuItem> get _items => [
        for (final e in actions)
          if (e is UIKitMenuItem) e,
      ];

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);

    if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      return CupertinoContextMenu(
        actions: [
          for (final item in _items)
            CupertinoContextMenuAction(
              isDestructiveAction: item.role == UIKitActionRole.destructive,
              onPressed: () {
                Navigator.of(context, rootNavigator: true).maybePop();
                item.onPressed();
              },
              trailingIcon: item.icon,
              child: Text(item.title),
            ),
        ],
        child: child,
      );
    }

    return GestureDetector(
      onLongPressStart: (details) => _showMaterialMenu(context, details),
      child: child,
    );
  }

  Future<void> _showMaterialMenu(
    BuildContext context,
    LongPressStartDetails details,
  ) async {
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final menuItems = <PopupMenuEntry<int>>[];
    for (final entry in actions) {
      if (entry is UIKitMenuDivider) {
        menuItems.add(const PopupMenuDivider());
        continue;
      }
      if (entry is! UIKitMenuItem) continue;
      final index = _items.indexOf(entry);
      menuItems.add(
        PopupMenuItem<int>(
          value: index,
          child: Builder(
            builder: (ctx) {
              final destructive = entry.role == UIKitActionRole.destructive;
              final color =
                  destructive ? Theme.of(ctx).colorScheme.error : null;
              return Row(
                children: [
                  if (entry.icon != null) ...[
                    Icon(entry.icon, size: 20, color: color),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    entry.title,
                    style: color == null ? null : TextStyle(color: color),
                  ),
                ],
              );
            },
          ),
        ),
      );
    }

    final selected = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(
        details.globalPosition & const Size(1, 1),
        Offset.zero & overlay.size,
      ),
      items: menuItems,
    );

    if (selected != null && selected >= 0 && selected < _items.length) {
      _items[selected].onPressed();
    }
  }
}
