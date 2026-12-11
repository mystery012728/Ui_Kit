import 'package:flutter/widgets.dart';

import 'ui_kit_dialog.dart';

/// A row or separator inside [UIKitMenu] / [UIKitContextMenu].
sealed class UIKitMenuEntry {
  /// Creates a menu entry.
  const UIKitMenuEntry();
}

/// Selectable menu row (title + optional icons + role).
final class UIKitMenuItem extends UIKitMenuEntry {
  /// Creates a menu item.
  const UIKitMenuItem({
    required this.title,
    required this.onPressed,
    this.id,
    this.sfSymbol,
    this.icon,
    this.role = UIKitActionRole.normal,
  });

  /// Builds from a dialog/sheet [UIKitAction].
  factory UIKitMenuItem.fromAction(UIKitAction action, {IconData? icon}) {
    return UIKitMenuItem(
      title: action.title,
      onPressed: action.onPressed,
      id: action.id,
      sfSymbol: action.sfSymbol,
      icon: icon,
      role: action.role,
    );
  }

  /// Optional stable id for native callbacks.
  final String? id;

  /// Visible label.
  final String title;

  /// Tap callback.
  final VoidCallback onPressed;

  /// SF Symbol for native iOS menus.
  final String? sfSymbol;

  /// Material / Cupertino icon for Flutter menu paths.
  final IconData? icon;

  /// Semantic role (destructive → red styling).
  final UIKitActionRole role;
}

/// Visual separator between groups of [UIKitMenuItem]s.
final class UIKitMenuDivider extends UIKitMenuEntry {
  /// Creates a menu divider.
  const UIKitMenuDivider();
}

/// Converts legacy [UIKitAction] lists used by older call sites.
List<UIKitMenuEntry> uiKitMenuEntriesFromActions(List<UIKitAction> actions) {
  return [for (final a in actions) UIKitMenuItem.fromAction(a)];
}
