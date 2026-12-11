# mystery_ui_kit

Free open-source native-adaptive Flutter UI framework (**UI_KIT**).

**One API. Native by design. Unlimited creative freedom.**

Three rendering modes — `native`, `automatic`, `custom` — with genuine iOS / Android / macOS hosts and Liquid Glass controls on iOS 26+.

## Install

```yaml
dependencies:
  mystery_ui_kit: ^0.2.2
```

```dart
import 'package:mystery_ui_kit/mystery_ui_kit.dart';
```

That is the **only** dependency you need. Native iOS, Android, and macOS hosts ship inside this package.

## Quick start

```dart
void main() {
  runApp(
    UIKitApp(
      config: const UIKitConfig(
        renderingMode: UIKitRenderingMode.automatic,
      ),
      home: const MyHomePage(),
    ),
  );
}
```

## Links

- Repository: https://github.com/mystery012728/Ui_Kit
- Issues: https://github.com/mystery012728/Ui_Kit/issues
