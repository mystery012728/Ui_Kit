/// Platform-view registration ids for full native Liquid Glass controls.
///
/// These embed real SwiftUI/UIKit controls (label + SF Symbol + glass + touch),
/// unlike the chrome-only [com.uikit.native/glass_*] backdrop views.
abstract final class UIKitNativeViewTypes {
  /// Capsule / rounded glass button with native label + optional SF Symbols.
  static const String button = 'com.uikit.native/button';

  /// Circular glass icon button (SF Symbol only).
  static const String iconButton = 'com.uikit.native/icon_button';

  /// System [UITabBarController] chrome (authentic Liquid Glass on iOS 26+).
  static const String tabBar = 'com.uikit.native/tab_bar';

  /// SwiftUI `Toggle` switch.
  static const String switchControl = 'com.uikit.native/switch';

  /// Glass checkbox (bool only — no tristate).
  static const String checkbox = 'com.uikit.native/checkbox';

  /// SwiftUI continuous `Slider`.
  static const String slider = 'com.uikit.native/slider';

  /// Integer stepper with glass +/- buttons.
  static const String stepper = 'com.uikit.native/stepper';

  /// Segmented `Picker` with string labels.
  static const String segmented = 'com.uikit.native/segmented';

  /// Single-line glass text field (optionally secure).
  static const String textField = 'com.uikit.native/text_field';

  /// Glass search bar.
  static const String searchBar = 'com.uikit.native/search_bar';

  /// Linear determinate `ProgressView`.
  static const String progress = 'com.uikit.native/progress';

  /// Circular indeterminate `ProgressView`.
  static const String activityIndicator = 'com.uikit.native/activity_indicator';

  /// Glass pull-down `Menu`.
  static const String menu = 'com.uikit.native/menu';

  /// Bottom glass toolbar of SF Symbol actions.
  static const String toolbar = 'com.uikit.native/toolbar';

  /// Row of glass buttons merged in a `GlassEffectContainer`.
  static const String buttonGroup = 'com.uikit.native/button_group';

  /// Compact SwiftUI `DatePicker`.
  static const String datePicker = 'com.uikit.native/date_picker';

  /// SwiftUI `ColorPicker` well.
  static const String colorPicker = 'com.uikit.native/color_picker';

  /// Glass surface (optionally interactive) behind Flutter content.
  static const String container = 'com.uikit.native/container';

  /// Method channel (not a platform view) for native sheet / alert / popover.
  static const String presenterChannel = 'com.uikit.native/presenter';
}
