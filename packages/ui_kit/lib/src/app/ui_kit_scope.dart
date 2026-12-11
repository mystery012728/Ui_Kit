import 'package:flutter/widgets.dart';

import '../config/ui_kit_config.dart';

/// Inherited configuration scope for UI_KIT components.
class UIKitScope extends InheritedWidget {
  /// Creates a scope that exposes [config] to descendants.
  const UIKitScope({
    super.key,
    required this.config,
    required super.child,
  });

  /// Active configuration for this subtree.
  final UIKitConfig config;

  /// Returns the nearest [UIKitConfig], or defaults if none is found.
  static UIKitConfig of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<UIKitScope>();
    return scope?.config ?? const UIKitConfig();
  }

  /// Returns the nearest [UIKitConfig] without registering a dependency.
  static UIKitConfig? maybeOf(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<UIKitScope>();
    return scope?.config;
  }

  @override
  bool updateShouldNotify(UIKitScope oldWidget) => config != oldWidget.config;
}
