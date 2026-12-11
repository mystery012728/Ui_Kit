import 'package:material_ui/material_ui.dart';

/// Design tokens for UI_KIT.
class UIKitThemeData {
  /// Creates theme data from token groups.
  const UIKitThemeData({
    required this.colorScheme,
    required this.typography,
    required this.radius,
    required this.spacing,
    this.elevation = const UIKitElevationTokens(),
    this.motion = const UIKitMotionTokens(),
  });

  /// Semantic color roles.
  final ColorScheme colorScheme;

  /// Text theme.
  final TextTheme typography;

  /// Corner radius tokens.
  final UIKitRadiusTokens radius;

  /// Spacing tokens.
  final UIKitSpacingTokens spacing;

  /// Elevation tokens.
  final UIKitElevationTokens elevation;

  /// Motion / duration tokens.
  final UIKitMotionTokens motion;

  /// Sensible Material-based defaults.
  factory UIKitThemeData.fallback() {
    final colorScheme = ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB));
    return UIKitThemeData(
      colorScheme: colorScheme,
      typography: Typography.material2021().black.apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      radius: const UIKitRadiusTokens(),
      spacing: const UIKitSpacingTokens(),
    );
  }

  /// Light [ThemeData] for MaterialApp.
  ThemeData toLightThemeData() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: typography,
      brightness: Brightness.light,
    );
  }

  /// Dark [ThemeData] for MaterialApp.
  ThemeData toDarkThemeData() {
    final dark = ColorScheme.fromSeed(
      seedColor: colorScheme.primary,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: dark,
      textTheme: Typography.material2021().white,
      brightness: Brightness.dark,
    );
  }
}

/// Corner radius design tokens.
class UIKitRadiusTokens {
  /// Creates radius tokens.
  const UIKitRadiusTokens({
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
  });

  /// Small radius.
  final double sm;

  /// Medium radius.
  final double md;

  /// Large radius.
  final double lg;

  /// Extra-large radius.
  final double xl;
}

/// Spacing design tokens.
class UIKitSpacingTokens {
  /// Creates spacing tokens.
  const UIKitSpacingTokens({
    this.xs = 4,
    this.sm = 8,
    this.md = 16,
    this.lg = 24,
    this.xl = 32,
  });

  /// Extra-small spacing.
  final double xs;

  /// Small spacing.
  final double sm;

  /// Medium spacing.
  final double md;

  /// Large spacing.
  final double lg;

  /// Extra-large spacing.
  final double xl;
}

/// Elevation design tokens.
class UIKitElevationTokens {
  /// Creates elevation tokens.
  const UIKitElevationTokens({
    this.level0 = 0,
    this.level1 = 1,
    this.level2 = 3,
    this.level3 = 6,
  });

  /// Flat.
  final double level0;

  /// Raised slightly.
  final double level1;

  /// Cards / sheets.
  final double level2;

  /// Modals / menus.
  final double level3;
}

/// Motion design tokens.
class UIKitMotionTokens {
  /// Creates motion tokens.
  const UIKitMotionTokens({
    this.fast = const Duration(milliseconds: 150),
    this.normal = const Duration(milliseconds: 300),
    this.slow = const Duration(milliseconds: 450),
  });

  /// Fast transitions.
  final Duration fast;

  /// Default transitions.
  final Duration normal;

  /// Slow / emphasis transitions.
  final Duration slow;
}

/// Inherited theme for UI_KIT widgets.
class UIKitTheme extends InheritedWidget {
  /// Creates a theme scope.
  const UIKitTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// Active theme tokens.
  final UIKitThemeData data;

  /// Returns the nearest [UIKitThemeData].
  static UIKitThemeData of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<UIKitTheme>();
    return theme?.data ?? UIKitThemeData.fallback();
  }

  @override
  bool updateShouldNotify(UIKitTheme oldWidget) => data != oldWidget.data;
}
