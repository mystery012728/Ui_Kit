# Getting started

```bash
dart pub get
dart run melos bootstrap
cd examples/showcase
flutter run
```

```dart
import 'package:mystery_ui_kit/ui_kit.dart';

UIKitApp(
  config: const UIKitConfig(
    renderingMode: UIKitRenderingMode.automatic,
  ),
  home: const HomePage(),
);
```
