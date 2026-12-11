# UI_KIT

**One API. Native by design. Unlimited creative freedom.**

Free, open-source, cross-platform native-adaptive UI framework for Flutter (MIT).

## Rendering modes

| Mode | Behaviour |
|------|-----------|
| `native` | Genuine UIKit / Android / AppKit hosts when implemented |
| `automatic` | Prefer native host; else Cupertino on Apple, Material elsewhere |
| `custom` | Exact developer Flutter UI — never force platform chrome |

## Native backends (real code)

| Platform | Language | Implemented |
|----------|----------|-------------|
| iOS | **Swift / UIKit** | Alert, action sheet, share, system-material glass view, capabilities |
| Android | **Kotlin** | AlertDialog, BottomSheet, share Intent, capabilities |
| macOS | **Swift / AppKit** | NSAlert, share picker, capabilities |
| Windows/Linux/Web | — | Adaptive Flutter; Windows channel stub reports `isAvailable: false` |

Liquid Glass is reported **only** when the OS supports it (iOS 26+). Flutter blur is never labeled as Liquid Glass.

See [docs/native_backends.md](docs/native_backends.md).

## Install (pub.dev)

```yaml
dependencies:
  mystery_ui_kit: ^0.2.0
```

```dart
import 'package:mystery_ui_kit/mystery_ui_kit.dart';
```

## Quick start

```bash
cd examples/showcase
flutter run
```

```dart
import 'package:mystery_ui_kit/mystery_ui_kit.dart';

UIKitApp(
  config: const UIKitConfig(renderingMode: UIKitRenderingMode.automatic),
  home: const HomePage(),
);
```

## Packages

Published on pub.dev as **one package**:

- `mystery_ui_kit` — Dart API + adaptive catalogue + iOS / Android / macOS native hosts

Optional (local / not published yet): media, maps, auth, store, notifications, devtools

## Agent handoff

See [AGENT_HANDOFF.md](AGENT_HANDOFF.md) for exact completion status.
