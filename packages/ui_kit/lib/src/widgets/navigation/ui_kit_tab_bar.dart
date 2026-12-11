import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../native/ui_kit_native_view_types.dart';
import '../../native/ui_kit_platform_view.dart';
import '../../native/ui_kit_sf_symbol.dart';
import '../_internal/platform_utils.dart';

/// A single tab descriptor for [UIKitTabView].
class UIKitTabItem {
  /// Creates a tab item.
  const UIKitTabItem({
    required this.label,
    required this.icon,
    required this.builder,
    this.sfSymbol,
    this.badge,
  });

  /// Tab label.
  final String label;

  /// Tab icon (Flutter fallback + SF Symbol mapping).
  final IconData icon;

  /// Content builder for this tab.
  final WidgetBuilder builder;

  /// Explicit SF Symbol for the iOS native tab bar (preferred over [icon]).
  final String? sfSymbol;

  /// Optional badge text on the native tab bar.
  final String? badge;
}

/// Adaptive tab bar + body.
///
/// On iOS automatic/native with Liquid Glass enabled, the bottom chrome is a
/// real `UITabBarController` platform view (authentic Liquid Glass on iOS 26+).
/// Tab *content* stays Flutter.
class UIKitTabView extends StatefulWidget {
  /// Creates a tab view.
  const UIKitTabView({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.renderingMode,
    this.onIndexChanged,
    this.useLiquidGlass,
    this.tint,
    this.accessorySymbol,
    this.onAccessoryTap,
    this.scrollController,
  });

  /// Tab definitions.
  final List<UIKitTabItem> tabs;

  /// Initial selected index.
  final int initialIndex;

  /// Optional per-component mode override.
  final UIKitRenderingMode? renderingMode;

  /// Called when the selected index changes.
  final ValueChanged<int>? onIndexChanged;

  /// Override Liquid Glass / native tab bar.
  final bool? useLiquidGlass;

  /// Selected-tab tint for the native bar.
  final Color? tint;

  /// Optional trailing SF Symbol accessory (e.g. `magnifyingglass`).
  final String? accessorySymbol;

  /// Called when the accessory is tapped (native path).
  final VoidCallback? onAccessoryTap;

  /// Optional scroll controller mirrored into the native minimize-on-scroll.
  final ScrollController? scrollController;

  @override
  State<UIKitTabView> createState() => _UIKitTabViewState();
}

class _UIKitTabViewState extends State<UIKitTabView>
    with UIKitPlatformViewMixin<UIKitTabView> {
  late int _index;

  @override
  String get nativeViewType => UIKitNativeViewTypes.tabBar;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final c = widget.scrollController;
    if (c == null || !c.hasClients) return;
    channel?.invokeMethod<void>('setScrollOffset', c.position.pixels);
  }

  void _select(int index) {
    setState(() => _index = index);
    widget.onIndexChanged?.call(index);
  }

  @override
  Map<String, dynamic> buildNativeParams() {
    final config = UIKitScope.of(context);
    final brightness = Theme.of(context).brightness;
    return <String, dynamic>{
      'items': [
        for (final tab in widget.tabs)
          <String, dynamic>{
            'label': tab.label,
            'sfSymbol': uiKitResolveSfSymbol(tab.icon, sfSymbol: tab.sfSymbol),
            'badge': tab.badge,
          },
      ],
      'currentIndex': _index,
      'accessorySymbol': widget.accessorySymbol,
      'tint': widget.tint == null ? null : uiKitColorToArgb(widget.tint!),
      'brightness': brightness.name,
      'respectAccessibility': config.respectAccessibilitySettings,
    };
  }

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onIndexChanged':
        _select(call.arguments as int);
      case 'onAccessoryTap':
        widget.onAccessoryTap?.call();
    }
    return null;
  }

  @override
  void didUpdateWidget(UIKitTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
    syncNativeConfig();
  }

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, widget.renderingMode);
    final useNative = uiKitShouldUseNativeGlassControl(
      context,
      renderingMode: widget.renderingMode,
      useLiquidGlass: widget.useLiquidGlass,
    );

    if (useNative) {
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      const barHeight = 100.0;
      return Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: MediaQuery.paddingOf(context).copyWith(
              bottom: bottomInset + 49,
            ),
          ),
          child: widget.tabs[_index].builder(context),
        ),
        bottomNavigationBar: nativeGlassView(
          width: double.infinity,
          height: barHeight,
          gesture: UIKitNativeGesture.eager,
        ),
      );
    }

    if (!uiKitUseCustom(mode) && uiKitIsCupertino(context)) {
      return CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          currentIndex: _index,
          onTap: _select,
          items: [
            for (final tab in widget.tabs)
              BottomNavigationBarItem(
                icon: Icon(tab.icon),
                label: tab.label,
              ),
          ],
        ),
        tabBuilder: (context, index) {
          return CupertinoTabView(
            builder: widget.tabs[index].builder,
          );
        },
      );
    }

    return Scaffold(
      body: widget.tabs[_index].builder(context),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final tab in widget.tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}

/// Alias matching the spec name [UIKitTabBar] for the tab chrome pattern.
typedef UIKitTabBar = UIKitTabView;
