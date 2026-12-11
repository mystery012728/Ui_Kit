import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

/// Shared app state for mode, theme, and search.
class TestAppState extends ChangeNotifier {
  UIKitRenderingMode _mode = UIKitRenderingMode.automatic;
  UIKitAppearance _appearance = UIKitAppearance.system;
  String _query = '';
  bool _useCustomBrandTheme = false;

  /// Active rendering mode.
  UIKitRenderingMode get mode => _mode;

  /// Appearance.
  UIKitAppearance get appearance => _appearance;

  /// Search query.
  String get query => _query;

  /// Whether custom brand tokens are applied.
  bool get useCustomBrandTheme => _useCustomBrandTheme;

  /// Updates rendering mode.
  void setMode(UIKitRenderingMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }

  /// Updates appearance.
  void setAppearance(UIKitAppearance appearance) {
    if (_appearance == appearance) return;
    _appearance = appearance;
    notifyListeners();
  }

  /// Updates search.
  void setQuery(String query) {
    if (_query == query) return;
    _query = query;
    notifyListeners();
  }

  /// Toggles branded custom theme tokens.
  void toggleBrandTheme() {
    _useCustomBrandTheme = !_useCustomBrandTheme;
    notifyListeners();
  }

  /// Theme data for UIKitApp.
  UIKitThemeData themeData() {
    if (!_useCustomBrandTheme) return UIKitThemeData.fallback();
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE11D48),
      brightness: _appearance == UIKitAppearance.dark
          ? Brightness.dark
          : Brightness.light,
    );
    return UIKitThemeData(
      colorScheme: scheme,
      typography: Typography.material2021().black.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      radius: const UIKitRadiusTokens(sm: 10, md: 16, lg: 22, xl: 32),
      spacing: const UIKitSpacingTokens(xs: 6, sm: 10, md: 18, lg: 28, xl: 40),
      elevation: const UIKitElevationTokens(level1: 2, level2: 6, level3: 12),
      motion: const UIKitMotionTokens(
        fast: Duration(milliseconds: 120),
        normal: Duration(milliseconds: 280),
        slow: Duration(milliseconds: 520),
      ),
    );
  }
}
