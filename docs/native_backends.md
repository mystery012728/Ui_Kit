# Native backends

## Channel

All hosts speak `com.uikit.native` (API version 1):

| Method | Purpose |
|--------|---------|
| `isAvailable` | Host heartbeat |
| `getCapabilities` | Platform, OS, features, native component ids |
| `showAlert` | Genuine system alert |
| `showActionSheet` | Genuine action sheet / bottom sheet |
| `share` | System share sheet |

Pigeon contract source: [`pigeons/ui_kit_native_api.dart`](../pigeons/ui_kit_native_api.dart).

## iOS (`ui_kit_ios`) — Swift / UIKit

Implemented:

- `UIAlertController` alerts and action sheets
- `UIActivityViewController` share
- Capability reporting including `liquidGlass` (**true only on iOS 26+**)
- **Liquid Glass chrome backdrops** (`UIGlassEffect` behind Flutter children):
  - `com.uikit.native/glass`
  - `com.uikit.native/glass_button`
  - `com.uikit.native/glass_control`
  - `com.uikit.native/glass_bar`
  - `com.uikit.native/glass_slider`
- **Full native controls** (SwiftUI / `UITabBarController` — label + SF Symbol + glass + touch in one platform view, like testAPP / liquid_glass_native). Each view talks over a per-view channel `"<viewType>/<id>"` (`updateConfig`, `getIntrinsicSize`, `setValue` / `setText` → native; `onPressed`, `onChanged`, … → Dart):

  | View type | Widget | Falls back to Flutter when |
  |-----------|--------|----------------------------|
  | `com.uikit.native/button` | `UIKitButton` | — |
  | `com.uikit.native/icon_button` | `UIKitIconButton`, `UIKitFloatingActionButton`, `UIKitNavigationBar` actions | — |
  | `com.uikit.native/tab_bar` | `UIKitTabBar` / `UIKitTabView` | — |
  | `com.uikit.native/switch` | `UIKitSwitch` | — |
  | `com.uikit.native/checkbox` | `UIKitCheckbox` | `tristate` or `value == null` |
  | `com.uikit.native/slider` | `UIKitSlider` | `divisions != null` |
  | `com.uikit.native/stepper` | `UIKitStepper` | fractional value / min / max / step |
  | `com.uikit.native/segmented` | `UIKitSegmentedControl` | any segment isn't a plain `Text` |
  | `com.uikit.native/text_field` | `UIKitTextField`, `UIKitSecureField` | multi-line, `maxLength`, `inputFormatters`, `readOnly` |
  | `com.uikit.native/search_bar` | `UIKitSearchField` | — |
  | `com.uikit.native/progress` | `UIKitProgress` | — |
  | `com.uikit.native/activity_indicator` | `UIKitActivityIndicator` | `animating == false` |
  | `com.uikit.native/menu` | `UIKitMenu` | no `label` / `sfSymbol` and `child` isn't a `Text` |
  | `com.uikit.native/toolbar` | `UIKitToolbar` | — |
  | `com.uikit.native/button_group` | `UIKitButtonGroup` | — |
  | `com.uikit.native/date_picker` | `UIKitDatePicker` | — |
  | `com.uikit.native/color_picker` | `UIKitColorPicker` | — |
  | `com.uikit.native/container` | `UIKitGlassContainer` | — |

- **Native presenter** (method channel `com.uikit.native/presenter`, Dart `UIKitNativePresenter`): `presentSheet`, `presentPopover` (complete on dismiss, including swipe / tap-outside) and `presentAlert` (returns the tapped button id). High-level entry points: `UIKitSheet.showNative`, `UIKitPopover.showNative`. Native sheets/popovers show native content only; `UIKitSheet.show` / `UIKitPopover` keep arbitrary Flutter children.
- Native paths are used on iOS in automatic/native mode when `UIKitConfig(enableLiquidGlass: true)` (default) or per-widget `useLiquidGlass: true`. Custom mode never uses them. Off iOS (or when ineligible, per the table) widgets render their adaptive Flutter fallback; chrome glass still wraps `UIKitRangeSlider`, `UIKitGlass`, and the Flutter fallbacks of switch / slider / stepper / segmented / FAB / navigation bar.
- Controlled values: switch, checkbox, stepper and segmented controls snap back to the widget's value after a frame if the parent ignores `onChanged`.
- Pre-iOS 26 fallback: `UIBlurEffect.systemMaterial` (not claimed as Liquid Glass)

Not yet: PhotosUI, MapKit, VisionKit, StoreKit, WidgetKit, PassKit, etc.

## Android (`ui_kit_android`) — Kotlin

Implemented:

- `AlertDialog` (AppCompat)
- Material `BottomSheetDialog` action sheet
- `Intent.ACTION_SEND` share chooser
- Capability flags (`materialYou`, `edgeToEdge`, `liquidGlass: false`)

Not yet: Photo Picker, document picker, predictive back helpers, foldables APIs.

## macOS (`ui_kit_macos`) — AppKit

Implemented:

- `NSAlert` (+ sheet presentation)
- `NSSharingServicePicker`

## Windows / Linux / Web

Adaptive Flutter catalogue works. Dedicated native hosts for alerts/share are **not** complete yet.

## Honesty rules

- Flutter blur is never reported as Liquid Glass.
- Missing native hosts log a fallback and use adaptive Flutter UI.
- `UIKit.inspect()` lists real `nativeRenderers` vs `fallbackRenderers`.
