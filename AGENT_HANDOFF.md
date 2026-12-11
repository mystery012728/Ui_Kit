# UI_KIT — Agent Handoff

**Tagline:** One API. Native by design. Unlimited creative freedom.  
**License:** MIT  
**Spec:** [`docs/UI_KIT_SPEC.md`](docs/UI_KIT_SPEC.md) · Native: [`docs/native_backends.md`](docs/native_backends.md)

---

## Status (2026-03-11)

### Done

- Full Dart adaptive + custom component catalogue (controls, input, presentation, navigation, layout, collections, effects).
- **Genuine native hosts:**
  - **iOS Swift/UIKit** — alert, action sheet, share, glass platform view, capabilities (`liquidGlass` only on iOS 26+).
  - **Android Kotlin** — AlertDialog, BottomSheetDialog, share Intent, capabilities.
  - **macOS AppKit** — NSAlert, NSSharingServicePicker, capabilities.
- Typed channel `com.uikit.native` via `ui_kit_platform_interface` (+ Pigeon contract in `pigeons/`).
- Dialog / ActionSheet / ShareSheet / Glass wired to prefer native when host available; **logged Flutter fallback** when not.
- `UIKit.inspect()` merges host capabilities; never claims Flutter blur as Liquid Glass.
- Showcase mode switcher (native / automatic / custom).
- Devtools capability explorer package; media package stub.
- Dart tests: **22 passing**. `flutter analyze` clean on `ui_kit` + showcase.

### Not done / partial (honest)

| Area | Status |
|------|--------|
| PhotosUI / MapKit / VisionKit / StoreKit / WidgetKit / Auth / PassKit | API stubs / docs only |
| Android Photo Picker, predictive back, foldables | Not wired |
| Windows / Linux native alerts | Capability stub only (`isAvailable: false` on Windows) |
| Web native | Adaptive Flutter only |
| Full golden / XCTest / instrumented Android CI | Not run on device in this session |
| pub.dev publish | Still `publish_to: none` |

---

## Run showcase

```bash
cd /Users/Shreeyash/Desktop/RajSantoshGhag/UI_KIT
cd examples/showcase
flutter run -d ios      # or android / macos
```

Native alerts/share require a real device/simulator with the federated plugins linked (showcase depends on `ui_kit` → ios/android/macos).

---

## Next priorities

1. Device-verify iOS/Android native alert + share.
2. Expand native hosts (date pickers, photo picker).
3. pub.dev dry-run after real repo URLs.
4. Windows/Linux MessageBox / GTK dialogs on `com.uikit.native`.

---

*Last updated: after native Swift/Kotlin/AppKit host landing.*
