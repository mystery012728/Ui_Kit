# UI_KIT --- Complete Product & Technical Specification

**Tagline:** One API. Native by design. Unlimited creative freedom.\
**Product:** UI_KIT --- a free, open-source, cross-platform
native-adaptive UI framework for Flutter.\
**License proposal:** MIT (with third-party dependency licenses
audited).\
**Primary language:** Dart.\
**Native implementation languages:** Swift, Kotlin, Objective-C/C++
where required, C#/WinUI or Win32 where appropriate, C/GTK where
appropriate, and TypeScript/JavaScript for Web integrations.\
**Targets:** iOS, iPadOS, Android, macOS, Windows, Linux and Web.\
**Commercial model:** 100% free. No Pro edition, paid widgets,
subscriptions, feature locks or premium licenses.

------------------------------------------------------------------------

# 1. Product vision

UI_KIT is a comprehensive Flutter UI framework that gives developers
three choices for every supported component:

1.  **Native mode:** use the platform's standard native component and
    behaviour.
2.  **Automatic mode:** preserve the developer's content and component
    configuration while adapting the visual treatment and interactions
    to the current platform.
3.  **Custom mode:** render the developer's design as authored, without
    automatically replacing it with platform styling.

The framework must combine the strengths of Flutter and native
platforms:

-   Flutter's composability, custom layouts, animations and ecosystem.
-   Apple's UIKit, SwiftUI and AppKit visual conventions and system
    capabilities.
-   Android's native UI and Material design ecosystem.
-   Desktop conventions on macOS, Windows and Linux.
-   Responsive browser behaviour on Web.

**Core promise:** Write a Dart API once. Choose native appearance,
platform-adaptive appearance, or your own exact design. Do not force
developers to build two separate UIs just to support iOS and Android.

## 1.1 Important distinction: native appearance versus native implementation

These terms must be documented accurately.

-   **Native implementation:** a real platform control or system
    controller, such as a UIKit control, SwiftUI view, Android view,
    Photos picker or share sheet.
-   **Adaptive Flutter rendering:** a Flutter widget styled and behaved
    to match platform conventions.
-   **Custom Flutter rendering:** a Flutter widget rendered according to
    the developer's exact design.
-   **Native visual effect:** a platform-provided effect, such as system
    Liquid Glass on eligible Apple OS versions.
-   **Glass-inspired custom effect:** a Flutter-rendered approximation.
    It may look similar but is not the system Liquid Glass
    implementation.

Not every arbitrary Flutter widget can become a genuine UIKit, SwiftUI
or Android native view. UI_KIT must clearly report which rendering path
each component uses.

------------------------------------------------------------------------

# 2. The three rendering modes

These modes are foundational and should be consistent across the
framework.

  --------------------------------------------------------------------------
  Mode              Android            iOS / iPadOS      Other platforms
  ----------------- ------------------ ----------------- -------------------
  `native`          Native Android UI  UIKit / SwiftUI   Platform-native
                    and system         native UI         implementation
                    conventions                          where supported

  `automatic`       Android-adaptive   Apple-adaptive    Platform-adaptive
                    appearance and     appearance;       appearance
                    interactions       system Liquid     
                                       Glass where       
                                       supported and     
                                       appropriate       

  `custom`          Developer's        Same authored     Same authored
                    authored design    design            design, subject to
                                                         platform
                                                         capabilities
  --------------------------------------------------------------------------

Suggested enum:

``` dart
enum UIKitRenderingMode {
  native,
  automatic,
  custom,
}
```

Suggested app configuration:

``` dart
UIKitApp(
  config: UIKitConfig(
    renderingMode: UIKitRenderingMode.automatic,
    appearance: UIKitAppearance.system,
    enableAnimations: true,
    enableHaptics: true,
    respectAccessibilitySettings: true,
  ),
  home: const HomePage(),
);
```

## 2.1 Native mode

Use when the developer wants the platform's standard component.

Examples:

-   Native iOS alert or Android dialog.
-   Native iOS date picker or Android date picker.
-   Native platform share sheet.
-   Native navigation controls where the component supports them.

Native mode should expose sensible configuration options, but it must
not promise pixel-perfect cross-platform parity. The operating systems
intentionally differ.

## 2.2 Automatic mode --- the signature feature

Automatic mode is the recommended default.

The developer supplies semantic content and supported customization
values. UI_KIT resolves the renderer and appearance for the current
platform.

Example:

``` dart
UIKitDialog.show(
  context: context,
  title: 'Delete account?',
  message: 'This action cannot be undone.',
  style: UIKitDialogStyle.automatic,
  actions: [
    UIKitAction(
      title: 'Cancel',
      role: UIKitActionRole.cancel,
      onPressed: () {},
    ),
    UIKitAction(
      title: 'Delete',
      role: UIKitActionRole.destructive,
      onPressed: () {},
    ),
  ],
);
```

Expected behaviour:

-   Android uses the Android design language.
-   iOS uses the Apple design language and eligible system materials.
-   Supported iOS navigation and control surfaces may use system Liquid
    Glass on OS versions where Apple provides it.
-   Unsupported OS versions receive an appropriate fallback.
-   The same content, action semantics and application state are
    retained.

**Important:** Automatic mode should not blindly apply glass to every
card, dialog or background. Use system Liquid Glass only where the
platform provides an appropriate system component or supported effect.
For custom Flutter-rendered surfaces, offer an adaptive material/glass
treatment and label it as a Flutter-rendered effect.

## 2.3 Custom mode

Custom mode gives the developer visual control.

Support:

-   Exact colors, gradients and opacity.
-   Width, height, constraints, alignment and spacing.
-   Padding and margins.
-   Border, radius, shape and clipping.
-   Typography, font family, weight, size and line height.
-   Icons, images, custom painters and assets.
-   Shadows, blur, masks and overlays.
-   Custom animations and transitions.
-   Gestures, focus and keyboard interactions.
-   Arbitrary Flutter children and compositions.
-   Custom component builders and reusable design systems.

Custom mode must not unexpectedly replace the developer's design with
Material or Cupertino styling.

## 2.4 Per-component and per-app overrides

Support an app-level default and component-level overrides:

``` dart
UIKitApp(
  config: const UIKitConfig(
    renderingMode: UIKitRenderingMode.automatic,
  ),
  home: const HomePage(),
);
```

``` dart
UIKitButton(
  renderingMode: UIKitRenderingMode.custom,
  // custom style...
);
```

Also support a scoped theme or subtree override so a developer can use
native appearance for a form and custom appearance for a branded
section.

------------------------------------------------------------------------

# 3. Developer freedom and Flutter compatibility

This is a non-negotiable product requirement.

## 3.1 Accept arbitrary Flutter children

Components that represent containers or custom surfaces must accept
ordinary Flutter widgets:

``` dart
UIKitSurface(
  renderingMode: UIKitRenderingMode.custom,
  decoration: const BoxDecoration(
    color: Color(0xFF151515),
    borderRadius: BorderRadius.all(Radius.circular(24)),
  ),
  padding: const EdgeInsets.all(20),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: const [
      Text('Custom content'),
      SizedBox(height: 12),
      FlutterLogo(),
    ],
  ),
);
```

The child must remain a Flutter subtree. Do not claim that an arbitrary
Flutter `Widget` can be passed directly into a native SwiftUI or Android
view hierarchy without a defined embedding/compositing strategy.

## 3.2 State-management compatibility

UI_KIT must not require a particular state-management package.

It should work with:

-   `setState`
-   ValueNotifier / ChangeNotifier
-   Provider
-   BLoC / Cubit
-   GetX
-   Riverpod
-   Signals and other Dart state systems
-   Plain callbacks and immutable state

The framework owns component rendering and interaction plumbing, not the
application's business state.

## 3.3 Escape hatches

Offer documented ways to:

-   Use an ordinary Flutter widget instead of a UI_KIT component.
-   Select a specific rendering mode.
-   Override supported component tokens.
-   Supply a custom builder.
-   Access a native feature through a dedicated integration API.
-   Use a platform-specific implementation when the unified API is
    insufficient.

Do not make developers fork UI_KIT to customize ordinary component
appearance.

------------------------------------------------------------------------

# 4. Product architecture

Use a hybrid rendering architecture. Do not convert every Flutter widget
into a native platform view.

``` text
                  Flutter Application
                          |
                       Dart API
                          |
                  UI_KIT Core Engine
                          |
                 Component Description
                          |
                  Renderer Resolver
                          |
             Platform + OS + Capabilities
                          |
       +------------------+------------------+
       |                  |                  |
    Native path       Adaptive path      Custom path
       |                  |                  |
  UIKit / SwiftUI    Flutter widgets     Flutter widgets
  Android UI         platform styling    developer styling
  AppKit / etc.      and behaviour
       |
  System controllers / platform services
```

## 4.1 Core responsibilities

-   Public Dart widget and service APIs.
-   Rendering mode resolution.
-   Platform and OS detection.
-   Feature capability detection.
-   Theme and appearance synchronization.
-   Component configuration and tokens.
-   Accessibility semantics.
-   State and callback bridge.
-   Lifecycle and disposal.
-   Diagnostics and fallback reporting.

## 4.2 Native backend responsibilities

-   Create and manage native controls.
-   Present native system controllers.
-   Translate Dart configuration into native properties.
-   Send native user interactions to Dart.
-   Handle native lifecycle and disposal.
-   Report unsupported features and errors.
-   Respect OS availability, permissions and entitlements.

## 4.3 Communication

Use Pigeon-generated typed platform interfaces where appropriate. Keep
interfaces versioned and typed. Avoid unstructured string-based channel
protocols for the main public component bridge.

Native calls should be asynchronous where needed. Define event streams
and disposal rules for long-lived native components. Avoid sending
high-frequency animation frames or layout updates across platform
channels.

## 4.4 Platform view strategy

Use native platform views only where they provide a meaningful
advantage, such as embedded native controls or views that must genuinely
be native.

Use Flutter rendering for:

-   Arbitrary custom layouts.
-   Large groups of custom cards.
-   Complex Flutter animations.
-   General-purpose composition.
-   Components where platform-view composition would add unnecessary
    overhead.

System presentation APIs such as share sheets, photo pickers and
document pickers may be presented through native controllers rather than
embedded as ordinary widgets.

------------------------------------------------------------------------

# 5. Renderer resolver and capability engine

Do not rely only on `Platform.isIOS` or `Platform.isAndroid`.

The resolver should consider:

-   Operating system.
-   OS version.
-   Device family and screen class.
-   Component capability.
-   Native API availability.
-   Entitlements and permissions when relevant.
-   Rendering mode.
-   Accessibility preferences.
-   Reduced motion and transparency settings.
-   App lifecycle and window context.

Suggested API:

``` dart
final report = await UIKit.inspect();

print(report.platform);
print(report.osVersion);
print(report.capabilities);
print(report.nativeRenderers);
print(report.fallbackRenderers);
```

Suggested component support model:

``` dart
class UIKitFeatureSupport {
  final bool isSupported;
  final UIKitRenderer renderer;
  final String? fallbackReason;
}
```

Every component must document:

-   Supported platforms.
-   Minimum OS versions.
-   Actual rendering implementation.
-   Fallback implementation.
-   Known limitations.
-   Required permissions, entitlements or extensions.
-   Accessibility support.

------------------------------------------------------------------------

# 6. Complete component catalogue

This is the intended long-term catalogue. It is a product target, not a
claim that every item exists in the first release.

## 6.1 App foundation and layout

-   `UIKitApp`
-   `UIKitTheme`
-   `UIKitScaffold`
-   `UIKitSafeArea`
-   `UIKitContainer`
-   `UIKitSurface`
-   `UIKitVStack`
-   `UIKitHStack`
-   `UIKitZStack`
-   `UIKitWrap`
-   `UIKitStack`
-   `UIKitExpanded`
-   `UIKitFlexible`
-   `UIKitSpacer`
-   `UIKitDivider`
-   `UIKitScrollView`
-   `UIKitList`
-   `UIKitGrid`
-   `UIKitLazyList`
-   `UIKitLazyGrid`
-   `UIKitSection`
-   `UIKitGroup`
-   `UIKitForm`
-   `UIKitTable`
-   `UIKitSplitView`
-   `UIKitSidebar`
-   `UIKitPageView`
-   `UIKitDisclosureGroup`
-   `UIKitGroupBox`

Flutter layout widgets should remain available. These UI_KIT layout
names should be used only where they add adaptive behaviour or a
coherent API.

## 6.2 Navigation

-   `UIKitNavigation`
-   `UIKitNavigationStack`
-   `UIKitNavigationBar`
-   `UIKitAppBar`
-   `UIKitTabBar`
-   `UIKitTabView`
-   `UIKitToolbar`
-   `UIKitSidebarNavigation`
-   `UIKitNavigationRail`
-   `UIKitDrawer`
-   `UIKitSearch`
-   `UIKitSearchBar`
-   `UIKitBreadcrumb`
-   `UIKitBackButton`
-   `UIKitPageIndicator`
-   `UIKitCommand`
-   `UIKitKeyboardShortcut`

Support deep links, restoration, nested navigation, modal routes and
platform back behaviour. Do not force identical navigation conventions
on every OS.

## 6.3 Buttons and controls

-   `UIKitButton`
-   `UIKitIconButton`
-   `UIKitFloatingActionButton`
-   `UIKitMenuButton`
-   `UIKitSplitButton`
-   `UIKitToggle`
-   `UIKitSwitch`
-   `UIKitCheckbox`
-   `UIKitRadio`
-   `UIKitSlider`
-   `UIKitRangeSlider`
-   `UIKitStepper`
-   `UIKitSegmentedControl`
-   `UIKitChip`
-   `UIKitBadge`
-   `UIKitRating`
-   `UIKitProgress`
-   `UIKitProgressIndicator`
-   `UIKitActivityIndicator`
-   `UIKitRefreshControl`
-   `UIKitPageControl`
-   `UIKitColorPicker`

Support enabled/disabled/loading/selected/focused/pressed states,
semantic roles, keyboard control and accessibility.

## 6.4 Text and input

-   `UIKitText`
-   `UIKitRichText`
-   `UIKitTextField`
-   `UIKitSecureField`
-   `UIKitTextArea`
-   `UIKitSearchField`
-   `UIKitNumberField`
-   `UIKitEmailField`
-   `UIKitPhoneField`
-   `UIKitPasswordField`
-   `UIKitOTPField`
-   `UIKitDateField`
-   `UIKitAutocomplete`
-   `UIKitAutocompleteField`
-   `UIKitFormattedInput`
-   `UIKitTextSelection`
-   `UIKitTextToolbar`

Support validation, input formatters, autofill, focus management,
keyboard types, selection, accessibility labels and platform-specific
editing behaviour.

## 6.5 Dialogs, popups and presentation

-   `UIKitDialog`
-   `UIKitAlert`
-   `UIKitConfirmationDialog`
-   `UIKitActionSheet`
-   `UIKitBottomSheet`
-   `UIKitSheet`
-   `UIKitFullScreenCover`
-   `UIKitPopover`
-   `UIKitTooltip`
-   `UIKitContextMenu`
-   `UIKitDropdown`
-   `UIKitMenu`
-   `UIKitToast`
-   `UIKitSnackbar`
-   `UIKitBanner`
-   `UIKitModal`
-   `UIKitLoadingDialog`
-   `UIKitShareSheet`
-   `UIKitDocumentPicker`

Every presentation component should support native, automatic and custom
modes where technically appropriate. Custom mode should accept arbitrary
Flutter child widgets.

## 6.6 Collections and data display

-   `UIKitListTile`
-   `UIKitListSection`
-   `UIKitCollection`
-   `UIKitCollectionCell`
-   `UIKitTable`
-   `UIKitTableRow`
-   `UIKitDataGrid`
-   `UIKitCarousel`
-   `UIKitAccordion`
-   `UIKitTimeline`
-   `UIKitTreeView`
-   `UIKitEmptyState`
-   `UIKitSkeleton`
-   `UIKitAvatar`
-   `UIKitImage`
-   `UIKitImageGallery`
-   `UIKitVideoPlayer` (integration or adapter, not necessarily core)

## 6.7 Visual effects and materials

-   `UIKitMaterial`
-   `UIKitBlur`
-   `UIKitVisualEffect`
-   `UIKitGlass`
-   `UIKitGlassContainer`
-   `UIKitGlassButton`
-   `UIKitGlassToolbar`
-   `UIKitGlassNavigationBar`
-   `UIKitGlassTabBar`
-   `UIKitGradient`
-   `UIKitShadow`
-   `UIKitBorder`
-   `UIKitShape`
-   `UIKitClip`
-   `UIKitMask`
-   `UIKitBackdrop`
-   `UIKitOverlay`

Glass API must distinguish: - `system`: use an actual supported
OS-provided effect where available. - `adaptive`: use a
platform-appropriate material. - `custom`: use developer-specified
Flutter decoration/effects.

Do not label a simulated blur or translucent Flutter decoration as
genuine system Liquid Glass.

## 6.8 Animation and interaction

-   `UIKitAnimation`
-   `UIKitAnimatedContainer`
-   `UIKitTransition`
-   `UIKitSpring`
-   `UIKitHero`
-   `UIKitSharedElement`
-   `UIKitSymbolEffect`
-   `UIKitHaptics`
-   `UIKitGestureDetector`
-   `UIKitTapGesture`
-   `UIKitLongPressGesture`
-   `UIKitPanGesture`
-   `UIKitSwipeGesture`
-   `UIKitPinchGesture`
-   `UIKitRotationGesture`
-   `UIKitDrag`
-   `UIKitDrop`
-   `UIKitHover`
-   `UIKitFocus`
-   `UIKitPointer`
-   `UIKitKeyboard`

Use Flutter animation facilities for Flutter-rendered content. Use
native animation facilities when a component is genuinely native.
Provide reduced-motion support.

## 6.9 Accessibility

-   Semantic labels, values, hints and roles.
-   VoiceOver and TalkBack support.
-   Keyboard and switch access.
-   Focus order and focus restoration.
-   Dynamic text scaling.
-   Contrast and color independence.
-   Reduced motion.
-   Reduced transparency.
-   Screen reader announcements.
-   Accessible modal focus management.
-   Accessibility inspection and diagnostics.

Accessibility is a core requirement, not a later optional package.

------------------------------------------------------------------------

# 7. Native system integration packages

Keep advanced system integrations modular so the core UI package stays
lightweight.

## 7.1 Media and files

-   Photo and video picker.
-   Camera capture.
-   File picker and save panel.
-   Document preview.
-   PDF preview.
-   Share sheet.
-   Drag and drop.
-   Media metadata where permission and platform rules allow.

Apple implementation may use PhotosUI, PhotoKit, QuickLook and
UniformTypeIdentifiers. Android should use supported Android photo
picker, document and sharing APIs. Web should use browser file and share
APIs where supported.

## 7.2 Maps and location

-   Native map view.
-   Markers and annotations.
-   Routes and overlays.
-   Search and place selection.
-   Location permission and current location.
-   Geocoding integration where available.

Use MapKit on Apple platforms and an appropriate Android map provider.
Do not assume every provider has identical licensing, availability or
API behaviour.

## 7.3 Scanning and recognition

-   Document scanner.
-   QR and barcode scanner.
-   Text recognition.
-   Image capture and cropping.
-   Camera permission workflow.

Use native platform frameworks when available. Clearly document device
and OS limitations.

## 7.4 Authentication and security

-   Sign in with Apple integration.
-   Android credential integrations where available.
-   Biometric authentication.
-   Secure credential UI.
-   Permission prompts.
-   Secure storage adapter (separate from visual UI).

Authentication services must not pretend to replace backend identity
verification or secure token handling.

## 7.5 Commerce and wallet

-   StoreKit purchase interfaces.
-   Android billing integration.
-   Apple Pay / PassKit where eligible.
-   Wallet passes where supported.
-   Purchase status and restore flows.

These require separate platform configuration, developer account
eligibility and store policy compliance. Do not promise that UI_KIT
bypasses platform requirements.

## 7.6 Notifications and system lifecycle

-   Notification permission UI.
-   Local notification integration.
-   Push notification integration adapters.
-   App lifecycle events.
-   Deep links and universal/app links.
-   Home screen widgets and Live Activities integration.

WidgetKit and Live Activities require extension targets and
lifecycle/configuration beyond a normal Flutter widget. UI_KIT can
provide templates and integration helpers, but must document the
additional native project setup.

## 7.7 Other system integrations

-   Contacts picker.
-   Calendar and reminders.
-   Browser / authentication session.
-   Clipboard.
-   Haptics.
-   Keyboard management.
-   Orientation.
-   System appearance.
-   Native file and print panels.
-   Window controls and menus.

------------------------------------------------------------------------

# 8. Platform backend strategy

## 8.1 iOS and iPadOS

Native foundations: - UIKit. - SwiftUI. - System presentation
controllers. - Apple system materials and Liquid Glass where
supported. - PhotosUI, MapKit, VisionKit, QuickLook and other optional
system frameworks.

Requirements: - Support older OS versions through documented
fallbacks. - Use public APIs only. - Respect privacy usage descriptions,
permissions and entitlements. - Use native controllers for system-owned
flows where required. - Do not promise that arbitrary Flutter layouts
become SwiftUI views.

## 8.2 Android

Native foundations: - Kotlin. - Android UI framework. - Material
components and platform APIs. - Android system photo picker, document
picker and sharesheet. - Edge-to-edge and system bar integration. -
Predictive back where supported. - Dynamic color where supported. -
Large-screen and foldable layouts.

Android must be a first-class implementation, not an iOS design
imitation.

## 8.3 macOS

Native foundations: - AppKit. - SwiftUI. - Native windows, titlebars,
toolbars, menus, panels, tables and sidebars. - Keyboard shortcuts and
desktop focus behaviour.

## 8.4 Windows

Use appropriate WinUI/Windows APIs for components where maintainable.
For unsupported or expensive integrations, provide a Flutter adaptive
fallback. Document which parts are genuinely native.

## 8.5 Linux

Use GTK or other supported desktop APIs only where maintainable across
target distributions. Provide Flutter adaptive fallbacks where native
integration is not reliable.

## 8.6 Web

Use Flutter Web rendering and browser APIs. Support responsive layouts,
browser file pickers, share APIs when available, keyboard accessibility
and browser-safe fallbacks. Do not promise native mobile OS UI on a
browser.

------------------------------------------------------------------------

# 9. Theme and design token system

Provide a unified theme that can be customized without forcing a
specific visual language.

Suggested concepts:

``` dart
UIKitTheme(
  platform: UIKitPlatformTheme.automatic,
  colorScheme: myColorScheme,
  typography: myTypography,
  radius: myRadiusTokens,
  spacing: mySpacingTokens,
  elevation: myElevationTokens,
);
```

Token categories: - Colors and semantic roles. - Typography. -
Spacing. - Shape and corner radius. - Borders. - Elevation and
shadows. - Materials and blur. - Motion and durations. - Density and
control sizes. - Icon sizing. - Focus and interaction states.

Support: - Light, dark and system appearance. - Dynamic color. - High
contrast. - Per-component overrides. - Theme extensions. - Design-token
export/import. - Optional platform defaults.

------------------------------------------------------------------------

# 10. Public API principles

Use one consistent prefix and naming convention. Proposed package
import:

``` dart
import 'package:mystery_ui_kit/ui_kit.dart';
```

Potential API:

``` dart
UIKitApp(...)
UIKitScaffold(...)
UIKitButton(...)
UIKitTextField(...)
UIKitDialog(...)
UIKitSheet(...)
UIKitTabBar(...)
UIKitGlass(...)
UIKitPhotoPicker(...)
UIKitMap(...)
```

API design rules:

1.  Prefer semantic properties over platform-specific raw values.
2.  Expose platform-specific escape hatches when needed.
3.  Accept Flutter children wherever composition makes sense.
4.  Keep callbacks and Dart state predictable.
5.  Support all three rendering modes where appropriate.
6.  Make fallback behaviour observable.
7.  Avoid enormous constructors; use typed style/configuration objects.
8.  Keep breaking changes controlled with semantic versioning.
9.  Do not promise identical behaviour where operating systems differ.
10. Do not require a state-management dependency.

------------------------------------------------------------------------

# 11. Developer tools and showcase

These tools can differentiate UI_KIT from a basic widget wrapper.

## 11.1 Component Showcase

A gallery app showing each component in all modes and on all supported
platforms.

## 11.2 Renderer Inspector

Show: - Current platform and OS. - Component renderer. -
Native/adaptive/custom mode. - Fallback reason. - Feature
availability. - Native view count where measurable. - Accessibility
information.

## 11.3 Theme Explorer

Live editing of: - Colors. - Typography. - Radius. - Spacing. -
Materials. - Dark/light appearance. - Platform defaults.

## 11.4 Component Builder

A developer tool to prototype component properties and export Dart
configuration. It should generate code, not trap users in a proprietary
editor.

## 11.5 Performance Monitor

Measure: - Flutter rebuilds. - Native view count. - Platform-channel
traffic. - Component creation/disposal. - Frame performance where
measurable.

## 11.6 Capability Explorer

Report component and system feature support by platform and OS version.

------------------------------------------------------------------------

# 12. Proposed monorepo and package structure

Start with a monorepo, but publish packages independently where useful.

``` text
ui_kit/
├── packages/
│   ├── ui_kit/
│   │   ├── lib/
│   │   │   ├── ui_kit.dart
│   │   │   └── src/
│   │   │       ├── app/
│   │   │       ├── config/
│   │   │       ├── engine/
│   │   │       ├── renderer/
│   │   │       ├── capabilities/
│   │   │       ├── theme/
│   │   │       ├── tokens/
│   │   │       ├── widgets/
│   │   │       ├── presentation/
│   │   │       ├── accessibility/
│   │   │       └── diagnostics/
│   │   └── test/
│   ├── ui_kit_platform_interface/
│   ├── ui_kit_ios/
│   │   └── ios/Classes/
│   │       ├── UIKit/
│   │       ├── SwiftUI/
│   │       ├── Materials/
│   │       └── SystemUI/
│   ├── ui_kit_android/
│   │   └── android/src/main/kotlin/
│   │       ├── controls/
│   │       ├── material/
│   │       ├── presentation/
│   │       └── system/
│   ├── ui_kit_macos/
│   ├── ui_kit_windows/
│   ├── ui_kit_linux/
│   ├── ui_kit_web/
│   ├── ui_kit_media/
│   ├── ui_kit_maps/
│   ├── ui_kit_scanner/
│   ├── ui_kit_auth/
│   ├── ui_kit_store/
│   ├── ui_kit_notifications/
│   ├── ui_kit_widgets/
│   └── ui_kit_devtools/
├── examples/
│   ├── showcase/
│   ├── mode_comparison/
│   ├── custom_design/
│   ├── native_system_ui/
│   └── integrations/
├── docs/
│   ├── getting_started/
│   ├── architecture/
│   ├── rendering_modes/
│   ├── component_catalogue/
│   ├── platform_support/
│   ├── native_integrations/
│   ├── accessibility/
│   └── contributing/
├── integration_test/
├── scripts/
├── melos.yaml
├── analysis_options.yaml
├── CONTRIBUTING.md
├── CODE_OF_CONDUCT.md
├── LICENSE
└── README.md
```

The exact published package names must be checked for availability on
pub.dev and in relevant source-code hosting namespaces before release.
`UI_KIT` is the product identity; Dart package names are conventionally
lowercase with underscores, so `ui_kit` is the proposed import/package
identifier.

------------------------------------------------------------------------

# 13. Build plan and milestones

Do not attempt to implement every component before publishing anything.
Build a small, high-quality cross-platform foundation and expand
systematically.

## Phase 0 --- Product and API design

-   Confirm package name and repository namespace.
-   Check pub.dev name availability.
-   Finalize rendering mode semantics.
-   Define component capability schema.
-   Define native/adaptive/custom boundaries.
-   Create API guidelines and design tokens.
-   Create architecture decision records.

## Phase 1 --- Core engine

-   Monorepo and package setup.
-   Public Dart API.
-   App configuration.
-   Platform and OS detection.
-   Renderer resolver.
-   Capability reporting.
-   Theme engine.
-   Accessibility foundation.
-   Pigeon interface and versioning.
-   Example app and tests.

## Phase 2 --- First iOS and Android components

Start with: - Button. - Icon button. - Text field. - Switch. -
Checkbox. - Slider. - Alert/dialog. - Sheet/bottom sheet. - Navigation
bar. - Tab bar. - Menu. - Progress indicator.

For every component implement: - Native path where justified. -
Automatic platform-adaptive path. - Custom Flutter path. - State and
callback handling. - Accessibility. - Fallback. - Tests and example.

## Phase 3 --- Layout, themes and glass

-   Core surfaces and layout helpers.
-   Theme and design tokens.
-   Blur and material APIs.
-   iOS system glass integration where available.
-   Flutter-rendered glass-inspired fallback.
-   Reduced transparency and reduced motion behaviour.
-   Theme showcase.

## Phase 4 --- Advanced system integrations

-   Media picker.
-   File picker.
-   Share sheet.
-   Map integration.
-   Scanner.
-   Authentication.
-   Haptics.
-   Clipboard and permissions.
-   Notifications and deep links.

Publish these as optional modules.

## Phase 5 --- Desktop and Web

-   macOS AppKit and SwiftUI integrations.
-   Windows native integrations where maintainable.
-   Linux GTK integrations where maintainable.
-   Responsive Web support.
-   Keyboard, pointer and window management.

## Phase 6 --- Developer tools and production readiness

-   Renderer Inspector.
-   Capability Explorer.
-   Theme Explorer.
-   Performance Monitor.
-   Complete documentation.
-   Compatibility matrix.
-   Release automation.
-   Stable pub.dev releases.

A focused iOS and Android MVP should come before promising complete
desktop and system-integration coverage. The roadmap duration depends on
contributors, scope and platform expertise.

------------------------------------------------------------------------

# 14. Quality and testing requirements

Every public component must pass a component release checklist:

-   API documentation.
-   Native implementation or explicit reason it is not native.
-   Automatic/adaptive implementation.
-   Custom rendering support where composition makes sense.
-   State and callback correctness.
-   Lifecycle and disposal.
-   Accessibility.
-   OS capability detection.
-   Fallback behaviour.
-   Unit tests.
-   Widget tests.
-   Native tests.
-   Integration tests.
-   Example in showcase app.
-   Performance review.
-   Platform support documentation.

Test matrix: - Supported iOS versions and device families. - Supported
Android API levels and screen sizes. - macOS versions. - Windows
versions. - Linux distributions selected for support. - Web browsers
selected for support. - Light and dark themes. - Dynamic text sizes. -
Screen readers. - Reduced motion/transparency. - Keyboard and pointer
navigation. - App background/foreground and route disposal.

Use golden tests for Flutter-rendered components, but do not use Flutter
goldens as proof of native rendering correctness. Native UI needs
platform integration tests and visual review on real or representative
platform environments.

------------------------------------------------------------------------

# 15. Security, privacy and platform policy

-   Use public and documented platform APIs only.
-   Never bypass OS permissions.
-   Do not access private user data without user authorization.
-   Explain required permission declarations and entitlements.
-   Avoid collecting analytics or telemetry by default.
-   If optional telemetry is ever introduced, make it opt-in and
    document it.
-   Securely handle native callbacks and data.
-   Do not store authentication secrets in ordinary preferences.
-   Respect Apple App Store, Google Play and platform policies.
-   Audit third-party dependencies and licenses.
-   Document system extension requirements.
-   Do not claim that UI_KIT can remove platform approval or account
    requirements.

------------------------------------------------------------------------

# 16. Risks and engineering decisions

  -----------------------------------------------------------------------
  Risk                                Required mitigation
  ----------------------------------- -----------------------------------
  Native APIs differ by OS            Capability-based resolution and
                                      documented fallbacks

  Arbitrary Flutter child cannot be   Keep custom composition
  hosted natively                     Flutter-rendered

  Platform-view                       Use native views selectively
  performance/compositing             

  Native and Dart state drift         Typed state/event protocol and
                                      lifecycle tests

  Liquid Glass availability differs   OS checks and clear
                                      system-versus-simulated distinction

  Desktop APIs vary                   Native integrations only where
                                      maintainable

  Too many components delay release   Release a focused MVP and grow
                                      modularly

  API becomes too complex             Consistent tokens, typed configs
                                      and API review

  System integrations require         Separate integration packages and
  extensions                          setup guides
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 17. Definition of done for the first public MVP

The first stable MVP should demonstrate the product promise on both iOS
and Android.

A developer must be able to:

1.  Add the package to a Flutter project.
2.  Use one Dart API for supported controls.
3.  Select native, automatic or custom rendering.
4.  Display platform-appropriate buttons, fields, dialogs and navigation
    in automatic mode.
5.  Create a fully custom popup with arbitrary Flutter children.
6.  Keep the custom popup design consistent across Android and iOS in
    custom mode.
7.  Use BLoC, GetX, Provider or ordinary Flutter state without framework
    restrictions.
8.  Inspect which renderer is active.
9.  Receive a documented fallback on unsupported OS versions.
10. Build and run without requiring a paid license or service.

------------------------------------------------------------------------

# 18. Non-negotiable principles

1.  100% free and open source.
2.  No Pro version or paid component tier.
3.  One consistent Dart API.
4.  Three rendering modes: native, automatic and custom.
5.  Custom mode preserves developer-authored design.
6.  Automatic mode adapts to platform visual language.
7.  iOS uses system Liquid Glass only where genuinely supported and
    appropriate.
8.  Android is first-class and does not imitate Apple's design.
9.  Flutter children and state-management packages remain compatible.
10. No unnecessary native platform views.
11. Every component documents its real renderer and fallback.
12. Accessibility, privacy and lifecycle are built in.
13. Never claim complete platform parity where it does not exist.
14. Prefer modular optional integrations over bloating the core package.
15. Developers should not need to fork the framework for normal
    customization.

------------------------------------------------------------------------

# 19. Final product definition

**UI_KIT** is a free, open-source, cross-platform Flutter UI framework
with native, automatic and custom rendering modes.

Its differentiator is not simply wrapping UIKit or Material widgets. It
is allowing developers to choose how each component should render:

-   Native when they want the operating system's actual control.
-   Automatic when they want their content and configuration to adapt to
    the current platform.
-   Custom when they want complete control over the visual design.

**One API. Native by design. Unlimited creative freedom.**

The most important first deliverable is a working iOS + Android showcase
proving the three rendering modes with the same Dart component API,
especially a custom dialog that preserves the developer's design in
custom mode and adapts appropriately in automatic mode.
