import 'package:material_ui/material_ui.dart';

import '../config/ui_kit_appearance.dart';
import '../config/ui_kit_config.dart';
import '../theme/ui_kit_theme.dart';
import 'ui_kit_scope.dart';

/// Root application widget for UI_KIT.
///
/// Wraps a [MaterialApp] with [UIKitScope] and optional [UIKitTheme].
class UIKitApp extends StatelessWidget {
  /// Creates a UI_KIT application.
  const UIKitApp({
    super.key,
    this.config = const UIKitConfig(),
    this.theme,
    this.title = 'UI_KIT',
    this.home,
    this.routes,
    this.onGenerateRoute,
    this.navigatorKey,
    this.debugShowCheckedModeBanner = false,
  });

  /// Global UI_KIT configuration.
  final UIKitConfig config;

  /// Optional design tokens / theme.
  final UIKitThemeData? theme;

  /// Window title.
  final String title;

  /// Home widget.
  final Widget? home;

  /// Named routes.
  final Map<String, WidgetBuilder>? routes;

  /// Route generator.
  final RouteFactory? onGenerateRoute;

  /// Optional navigator key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Whether to show the debug banner.
  final bool debugShowCheckedModeBanner;

  ThemeMode get _themeMode {
    switch (config.appearance) {
      case UIKitAppearance.light:
        return ThemeMode.light;
      case UIKitAppearance.dark:
        return ThemeMode.dark;
      case UIKitAppearance.system:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = theme ?? UIKitThemeData.fallback();

    return UIKitScope(
      config: config,
      child: UIKitTheme(
        data: resolvedTheme,
        child: MaterialApp(
          title: title,
          theme: resolvedTheme.toLightThemeData(),
          darkTheme: resolvedTheme.toDarkThemeData(),
          themeMode: _themeMode,
          home: home,
          routes: routes ?? const <String, WidgetBuilder>{},
          onGenerateRoute: onGenerateRoute,
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        ),
      ),
    );
  }
}
