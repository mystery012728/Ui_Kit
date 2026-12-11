import 'ui_kit_appearance.dart';
import 'ui_kit_rendering_mode.dart';

/// Global configuration for [UIKitApp] and descendant components.
class UIKitConfig {
  /// Creates a UI_KIT configuration.
  const UIKitConfig({
    this.renderingMode = UIKitRenderingMode.automatic,
    this.appearance = UIKitAppearance.system,
    this.enableAnimations = true,
    this.enableHaptics = true,
    this.respectAccessibilitySettings = true,
    this.enableLiquidGlass = true,
  });

  /// Default rendering mode for components that do not override it.
  final UIKitRenderingMode renderingMode;

  /// Light / dark / system appearance.
  final UIKitAppearance appearance;

  /// Whether framework-driven animations are enabled.
  final bool enableAnimations;

  /// Whether haptic feedback helpers are enabled.
  final bool enableHaptics;

  /// Whether reduced motion, transparency, and related a11y settings are honored.
  final bool respectAccessibilitySettings;

  /// When true (default), iOS automatic/native controls inherit system
  /// Liquid Glass where the OS supports it (buttons, sliders, bars, etc.).
  /// Custom mode never forces glass.
  final bool enableLiquidGlass;

  /// Returns a copy with selected fields replaced.
  UIKitConfig copyWith({
    UIKitRenderingMode? renderingMode,
    UIKitAppearance? appearance,
    bool? enableAnimations,
    bool? enableHaptics,
    bool? respectAccessibilitySettings,
    bool? enableLiquidGlass,
  }) {
    return UIKitConfig(
      renderingMode: renderingMode ?? this.renderingMode,
      appearance: appearance ?? this.appearance,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      respectAccessibilitySettings:
          respectAccessibilitySettings ?? this.respectAccessibilitySettings,
      enableLiquidGlass: enableLiquidGlass ?? this.enableLiquidGlass,
    );
  }
}
