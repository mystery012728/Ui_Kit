# UI_KIT Test App

Comprehensive validation application for the local UI_KIT monorepo.

**Not published.** Use this before the first pub.dev release.

## What it covers

- Every exported UI_KIT component with a functional demo screen
- Native / Automatic / Custom mode switcher
- Light / Dark / System appearance + brand theme toggle
- Searchable category gallery
- Renderer inspector (native vs Flutter + fallback reasons)
- Native host demos for Swift (iOS), Kotlin (Android), AppKit (macOS)
- Custom dialogs/sheets with arbitrary Flutter children

## Run

```bash
cd examples/ui_kit_test_app
flutter pub get
flutter run -d ios
# or
flutter run -d android
# or
flutter run -d macos
```

## Verify

```bash
flutter analyze
flutter test
```
