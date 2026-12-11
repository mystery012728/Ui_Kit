import 'package:flutter/material.dart';

import '../screens/demos/collections_demos.dart';
import '../screens/demos/controls_demos.dart';
import '../screens/demos/effects_demos.dart';
import '../screens/demos/input_demos.dart';
import '../screens/demos/layout_demos.dart';
import '../screens/demos/native_demos.dart';
import '../screens/demos/navigation_demos.dart';
import '../screens/demos/presentation_demos.dart';
import '../screens/demos/theme_animation_demos.dart';

/// Gallery category.
enum CatalogCategory {
  /// Controls.
  controls('Controls', Icons.toggle_on_outlined),

  /// Text input.
  input('Input', Icons.keyboard_alt_outlined),

  /// Dialogs / sheets / menus.
  presentation('Presentation', Icons.layers_outlined),

  /// Navigation chrome.
  navigation('Navigation', Icons.navigation_outlined),

  /// Layout primitives.
  layout('Layout', Icons.dashboard_outlined),

  /// Lists / empty / avatar.
  collections('Collections', Icons.view_list_outlined),

  /// Blur / glass / material.
  effects('Effects', Icons.blur_on_outlined),

  /// Native Swift / Kotlin / AppKit.
  native('Native hosts', Icons.phone_iphone_outlined),

  /// Theme + motion.
  theme('Theme & motion', Icons.palette_outlined);

  const CatalogCategory(this.label, this.icon);

  /// Display label.
  final String label;

  /// Category icon.
  final IconData icon;
}

/// One testable component entry.
class CatalogEntry {
  /// Creates a catalog entry.
  const CatalogEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.builder,
    this.keywords = const <String>[],
    this.nativeHost = false,
  });

  /// Stable id.
  final String id;

  /// Title.
  final String title;

  /// Short description.
  final String subtitle;

  /// Category.
  final CatalogCategory category;

  /// Demo body builder.
  final WidgetBuilder builder;

  /// Search keywords.
  final List<String> keywords;

  /// Whether this demo exercises a native host API.
  final bool nativeHost;
}

/// Full catalogue of UI_KIT test screens.
List<CatalogEntry> buildCatalog() {
  return [
    // Controls
    CatalogEntry(
      id: 'button',
      title: 'UIKitButton',
      subtitle: 'Filled / destructive / disabled',
      category: CatalogCategory.controls,
      keywords: const ['button', 'cta'],
      builder: (_) => const ButtonDemo(),
    ),
    CatalogEntry(
      id: 'icon_button',
      title: 'UIKitIconButton',
      subtitle: 'Icon actions with a11y labels',
      category: CatalogCategory.controls,
      builder: (_) => const IconButtonDemo(),
    ),
    CatalogEntry(
      id: 'switch',
      title: 'UIKitSwitch',
      subtitle: 'Toggle with live state',
      category: CatalogCategory.controls,
      builder: (_) => const SwitchDemo(),
    ),
    CatalogEntry(
      id: 'checkbox',
      title: 'UIKitCheckbox',
      subtitle: 'Checked / unchecked / tristate',
      category: CatalogCategory.controls,
      builder: (_) => const CheckboxDemo(),
    ),
    CatalogEntry(
      id: 'radio',
      title: 'UIKitRadio',
      subtitle: 'Grouped selection',
      category: CatalogCategory.controls,
      builder: (_) => const RadioDemo(),
    ),
    CatalogEntry(
      id: 'slider',
      title: 'UIKitSlider',
      subtitle: 'Continuous value',
      category: CatalogCategory.controls,
      builder: (_) => const SliderDemo(),
    ),
    CatalogEntry(
      id: 'range_slider',
      title: 'UIKitRangeSlider',
      subtitle: 'Dual-thumb range',
      category: CatalogCategory.controls,
      builder: (_) => const RangeSliderDemo(),
    ),
    CatalogEntry(
      id: 'stepper',
      title: 'UIKitStepper',
      subtitle: 'Increment / decrement',
      category: CatalogCategory.controls,
      builder: (_) => const StepperDemo(),
    ),
    CatalogEntry(
      id: 'segmented',
      title: 'UIKitSegmentedControl',
      subtitle: 'Segment selection',
      category: CatalogCategory.controls,
      builder: (_) => const SegmentedDemo(),
    ),
    CatalogEntry(
      id: 'progress',
      title: 'UIKitProgress',
      subtitle: 'Determinate bar',
      category: CatalogCategory.controls,
      builder: (_) => const ProgressDemo(),
    ),
    CatalogEntry(
      id: 'activity',
      title: 'UIKitActivityIndicator',
      subtitle: 'Indeterminate spinner',
      category: CatalogCategory.controls,
      builder: (_) => const ActivityDemo(),
    ),
    CatalogEntry(
      id: 'badge_chip',
      title: 'UIKitBadge / UIKitChip',
      subtitle: 'Counts and filter chips',
      category: CatalogCategory.controls,
      builder: (_) => const BadgeChipDemo(),
    ),
    CatalogEntry(
      id: 'fab',
      title: 'UIKitFloatingActionButton',
      subtitle: 'Material FAB',
      category: CatalogCategory.controls,
      builder: (_) => const FabDemo(),
    ),

    // Input
    CatalogEntry(
      id: 'text_field',
      title: 'UIKitTextField',
      subtitle: 'Single-line + custom style',
      category: CatalogCategory.input,
      builder: (_) => const TextFieldDemo(),
    ),
    CatalogEntry(
      id: 'secure_field',
      title: 'UIKitSecureField',
      subtitle: 'Password with visibility toggle',
      category: CatalogCategory.input,
      builder: (_) => const SecureFieldDemo(),
    ),
    CatalogEntry(
      id: 'search_field',
      title: 'UIKitSearchField',
      subtitle: 'Search bar',
      category: CatalogCategory.input,
      builder: (_) => const SearchFieldDemo(),
    ),

    // Presentation
    CatalogEntry(
      id: 'dialog',
      title: 'UIKitDialog',
      subtitle: 'Native / adaptive / custom dialogs',
      category: CatalogCategory.presentation,
      nativeHost: true,
      builder: (_) => const DialogDemo(),
    ),
    CatalogEntry(
      id: 'alert',
      title: 'UIKitAlert',
      subtitle: 'Convenience alert API',
      category: CatalogCategory.presentation,
      nativeHost: true,
      builder: (_) => const AlertDemo(),
    ),
    CatalogEntry(
      id: 'action_sheet',
      title: 'UIKitActionSheet',
      subtitle: 'Native sheet when available',
      category: CatalogCategory.presentation,
      nativeHost: true,
      builder: (_) => const ActionSheetDemo(),
    ),
    CatalogEntry(
      id: 'sheet',
      title: 'UIKitSheet',
      subtitle: 'Arbitrary Flutter children',
      category: CatalogCategory.presentation,
      builder: (_) => const SheetDemo(),
    ),
    CatalogEntry(
      id: 'toast_snackbar',
      title: 'Toast / Snackbar',
      subtitle: 'Ephemeral messages',
      category: CatalogCategory.presentation,
      builder: (_) => const ToastSnackbarDemo(),
    ),
    CatalogEntry(
      id: 'menu_popover',
      title: 'Menu / Popover',
      subtitle: 'Anchored menus and tooltips',
      category: CatalogCategory.presentation,
      builder: (_) => const MenuPopoverDemo(),
    ),
    CatalogEntry(
      id: 'share',
      title: 'UIKitShareSheet',
      subtitle: 'System share (Swift / Kotlin / AppKit)',
      category: CatalogCategory.presentation,
      nativeHost: true,
      builder: (_) => const ShareDemo(),
    ),
    CatalogEntry(
      id: 'custom_popup',
      title: 'Custom popup & dialog',
      subtitle: 'Arbitrary Flutter children in custom mode',
      category: CatalogCategory.presentation,
      builder: (_) => const CustomPopupDemo(),
    ),

    // Navigation
    CatalogEntry(
      id: 'scaffold_nav',
      title: 'Scaffold / NavBar / Back',
      subtitle: 'Page chrome',
      category: CatalogCategory.navigation,
      builder: (_) => const ScaffoldNavDemo(),
    ),
    CatalogEntry(
      id: 'drawer',
      title: 'UIKitDrawer',
      subtitle: 'Side drawer content',
      category: CatalogCategory.navigation,
      builder: (_) => const DrawerDemo(),
    ),
    CatalogEntry(
      id: 'tab_view',
      title: 'UIKitTabView',
      subtitle: 'Bottom tabs',
      category: CatalogCategory.navigation,
      builder: (_) => const TabViewDemo(),
    ),

    // Layout
    CatalogEntry(
      id: 'stacks',
      title: 'VStack / HStack / ZStack',
      subtitle: 'Stack layout helpers',
      category: CatalogCategory.layout,
      builder: (_) => const StacksDemo(),
    ),
    CatalogEntry(
      id: 'container_surface',
      title: 'Container / Surface / SafeArea',
      subtitle: 'Foundation wrappers',
      category: CatalogCategory.layout,
      builder: (_) => const ContainerSurfaceDemo(),
    ),
    CatalogEntry(
      id: 'scroll_list',
      title: 'ScrollView / List / Divider / Spacer',
      subtitle: 'Scrolling lists',
      category: CatalogCategory.layout,
      builder: (_) => const ScrollListDemo(),
    ),

    // Collections
    CatalogEntry(
      id: 'list_tile',
      title: 'UIKitListTile',
      subtitle: 'Adaptive list rows',
      category: CatalogCategory.collections,
      builder: (_) => const ListTileDemo(),
    ),
    CatalogEntry(
      id: 'empty_skeleton_avatar',
      title: 'Empty / Skeleton / Avatar',
      subtitle: 'Placeholders and identity',
      category: CatalogCategory.collections,
      builder: (_) => const EmptySkeletonAvatarDemo(),
    ),

    // Effects
    CatalogEntry(
      id: 'blur_glass_material',
      title: 'Blur / Glass / Material',
      subtitle: 'Honest glass labeling',
      category: CatalogCategory.effects,
      nativeHost: true,
      builder: (_) => const EffectsDemo(),
    ),

    // Native
    CatalogEntry(
      id: 'native_hosts',
      title: 'Native host matrix',
      subtitle: 'Swift · Kotlin · AppKit capabilities',
      category: CatalogCategory.native,
      nativeHost: true,
      keywords: const ['swift', 'kotlin', 'appkit', 'ios', 'android'],
      builder: (_) => const NativeHostDemo(),
    ),
    CatalogEntry(
      id: 'native_alert_share',
      title: 'Native alert + share',
      subtitle: 'Force native presentation path',
      category: CatalogCategory.native,
      nativeHost: true,
      builder: (_) => const NativeAlertShareDemo(),
    ),

    // Theme
    CatalogEntry(
      id: 'theme_tokens',
      title: 'Theme tokens',
      subtitle: 'Radius, spacing, elevation, motion',
      category: CatalogCategory.theme,
      builder: (_) => const ThemeTokensDemo(),
    ),
    CatalogEntry(
      id: 'animations',
      title: 'Animations',
      subtitle: 'AnimatedSwitcher + reduced-motion aware',
      category: CatalogCategory.theme,
      builder: (_) => const AnimationDemo(),
    ),
  ];
}
