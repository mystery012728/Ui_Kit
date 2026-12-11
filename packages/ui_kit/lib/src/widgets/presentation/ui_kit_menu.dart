import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../../native/ui_kit_sf_symbol.dart';
import '../_internal/platform_utils.dart';
import 'ui_kit_dialog.dart';
import 'ui_kit_menu_entry.dart';

export 'ui_kit_menu_entry.dart';

/// Adaptive popup / pull-down menu (Material · glass iOS · action sheet).
///
/// **Renderer:**
/// - iOS automatic/native + Liquid Glass → SwiftUI glass `Menu`
/// - iOS Cupertino fallback → action sheet (like classic iOS)
/// - Material / custom → [PopupMenuButton] with icons
///
/// Prefer [UIKitMenu.text], [UIKitMenu.icon], or [UIKitMenu.widget] factories.
class UIKitMenu extends StatefulWidget {
  /// Creates a menu anchored to [child] (legacy-friendly).
  ///
  /// [items] may be [UIKitMenuEntry]s. For older call sites that pass
  /// [UIKitAction]s, use [UIKitMenu.fromActions].
  const UIKitMenu({
    super.key,
    required this.child,
    required this.items,
    this.renderingMode,
    this.semanticLabel,
    this.label,
    this.sfSymbol,
    this.tint,
    this.iconColor,
    this.useLiquidGlass,
  });

  /// Text-labeled trigger (AdaptivePopupMenuButton.text style).
  factory UIKitMenu.text({
    Key? key,
    required String label,
    required List<UIKitMenuEntry> items,
    UIKitRenderingMode? renderingMode,
    String? semanticLabel,
    String? sfSymbol,
    Color? tint,
    Color? iconColor,
    bool? useLiquidGlass,
  }) {
    return UIKitMenu(
      key: key,
      label: label,
      sfSymbol: sfSymbol,
      items: items,
      renderingMode: renderingMode,
      semanticLabel: semanticLabel,
      tint: tint,
      iconColor: iconColor,
      useLiquidGlass: useLiquidGlass,
      child: Text(label),
    );
  }

  /// Icon-only trigger (AdaptivePopupMenuButton.icon style).
  factory UIKitMenu.icon({
    Key? key,
    required IconData icon,
    required List<UIKitMenuEntry> items,
    String? sfSymbol,
    UIKitRenderingMode? renderingMode,
    String? semanticLabel,
    Color? tint,
    Color? iconColor,
    bool? useLiquidGlass,
    double iconSize = 22,
  }) {
    final symbol = sfSymbol ?? uiKitResolveSfSymbol(icon);
    return UIKitMenu(
      key: key,
      label: '',
      sfSymbol: symbol,
      items: items,
      renderingMode: renderingMode,
      semanticLabel: semanticLabel,
      tint: tint,
      iconColor: iconColor,
      useLiquidGlass: useLiquidGlass,
      child: Icon(icon, size: iconSize, color: iconColor),
    );
  }

  /// Custom Flutter [child] as the trigger.
  factory UIKitMenu.widget({
    Key? key,
    required Widget child,
    required List<UIKitMenuEntry> items,
    UIKitRenderingMode? renderingMode,
    String? semanticLabel,
    String? label,
    String? sfSymbol,
    Color? tint,
    Color? iconColor,
    bool? useLiquidGlass,
  }) {
    return UIKitMenu(
      key: key,
      items: items,
      renderingMode: renderingMode,
      semanticLabel: semanticLabel,
      label: label,
      sfSymbol: sfSymbol,
      tint: tint,
      iconColor: iconColor,
      useLiquidGlass: useLiquidGlass,
      child: child,
    );
  }

  /// Convenience for older [UIKitAction] lists.
  factory UIKitMenu.fromActions({
    Key? key,
    required Widget child,
    required List<UIKitAction> actions,
    UIKitRenderingMode? renderingMode,
    String? semanticLabel,
    String? label,
    String? sfSymbol,
    Color? tint,
    Color? iconColor,
    bool? useLiquidGlass,
  }) {
    return UIKitMenu(
      key: key,
      items: uiKitMenuEntriesFromActions(actions),
      renderingMode: renderingMode,
      semanticLabel: semanticLabel,
      label: label,
      sfSymbol: sfSymbol,
      tint: tint,
      iconColor: iconColor,
      useLiquidGlass: useLiquidGlass,
      child: child,
    );
  }

  /// Anchor widget (Flutter paths).
  final Widget child;

  /// Menu rows and optional [UIKitMenuDivider]s.
  final List<UIKitMenuEntry> items;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Accessibility label.
  final String? semanticLabel;

  /// Native trigger label. Defaults to [child]'s text when it is a [Text].
  final String? label;

  /// Native trigger SF Symbol.
  final String? sfSymbol;

  /// Native glass tint.
  final Color? tint;

  /// Native trigger label / symbol color.
  final Color? iconColor;

  /// Override Liquid Glass / native control.
  final bool? useLiquidGlass;

  @override
  State<UIKitMenu> createState() => _UIKitMenuState();
}

class _UIKitMenuState extends State<UIKitMenu>
    with UIKitPlatformViewMixin<UIKitMenu> {
  List<UIKitMenuItem> get _actionItems => [
        for (final e in widget.items)
          if (e is UIKitMenuItem) e,
      ];

  String? get _nativeLabel {
    if (widget.label != null) return widget.label;
    final child = widget.child;
    if (child is Text) return child.data;
    return null;
  }

  String _itemId(UIKitMenuItem item, int index) => item.id ?? '$index';

  @override
  String get nativeViewType => UIKitNativeViewTypes.menu;

  @override
  bool get measuresSize => true;

  @override
  Map<String, dynamic> buildNativeParams() {
    final nativeItems = <Map<String, dynamic>>[];
    var actionIndex = 0;
    for (final entry in widget.items) {
      if (entry is UIKitMenuDivider) {
        nativeItems.add(<String, dynamic>{'type': 'divider'});
        continue;
      }
      if (entry is UIKitMenuItem) {
        nativeItems.add(<String, dynamic>{
          'type': 'item',
          'id': _itemId(entry, actionIndex),
          'title': entry.title,
          'sfSymbol': entry.sfSymbol ?? '',
          'destructive': entry.role == UIKitActionRole.destructive,
        });
        actionIndex++;
      }
    }
    return <String, dynamic>{
      'label': _nativeLabel ?? '',
      'sfSymbol': widget.sfSymbol ?? '',
      'items': nativeItems,
      'tint': uiKitColorToArgbOrNull(widget.tint),
      'iconColor': uiKitColorToArgbOrNull(widget.iconColor),
    };
  }

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    if (call.method != 'onSelected') return null;
    final id = call.arguments as String?;
    if (id == null) return null;
    for (var i = 0; i < _actionItems.length; i++) {
      final item = _actionItems[i];
      if (_itemId(item, i) == id) {
        item.onPressed();
        break;
      }
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final hasTrigger =
        (_nativeLabel?.isNotEmpty ?? false) ||
        (widget.sfSymbol?.isNotEmpty ?? false);

    final Widget menu;
    if (hasTrigger &&
        uiKitShouldUseNativeGlassControl(
          context,
          renderingMode: widget.renderingMode,
          useLiquidGlass: widget.useLiquidGlass,
        )) {
      menu = nativeGlassView(estimatedSize: const Size(100, 44));
    } else if (uiKitUseCustom(mode) || !uiKitIsCupertino(context)) {
      menu = PopupMenuButton<String>(
        tooltip: widget.semanticLabel,
        itemBuilder: (ctx) => _materialItems(ctx),
        onSelected: _onMaterialSelected,
        child: widget.child,
      );
    } else {
      menu = CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _showCupertinoMenu(context),
        child: widget.child,
      );
    }

    if (widget.semanticLabel == null) return menu;
    return Semantics(label: widget.semanticLabel, button: true, child: menu);
  }

  List<PopupMenuEntry<String>> _materialItems(BuildContext context) {
    final entries = <PopupMenuEntry<String>>[];
    var actionIndex = 0;
    for (final entry in widget.items) {
      if (entry is UIKitMenuDivider) {
        entries.add(const PopupMenuDivider());
        continue;
      }
      if (entry is! UIKitMenuItem) continue;
      final id = _itemId(entry, actionIndex);
      actionIndex++;
      final isDestructive = entry.role == UIKitActionRole.destructive;
      final color = isDestructive ? Theme.of(context).colorScheme.error : null;
      entries.add(
        PopupMenuItem<String>(
          value: id,
          child: Row(
            children: [
              if (entry.icon != null) ...[
                Icon(entry.icon, size: 20, color: color),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  entry.title,
                  style: color == null ? null : TextStyle(color: color),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return entries;
  }

  void _onMaterialSelected(String id) {
    for (var i = 0; i < _actionItems.length; i++) {
      final item = _actionItems[i];
      if (_itemId(item, i) == id) {
        item.onPressed();
        return;
      }
    }
  }

  Future<void> _showCupertinoMenu(BuildContext context) async {
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) {
        return CupertinoActionSheet(
          actions: [
            for (final item in _actionItems)
              CupertinoActionSheetAction(
                isDestructiveAction: item.role == UIKitActionRole.destructive,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  item.onPressed();
                },
                child: Text(item.title),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
        );
      },
    );
  }
}
