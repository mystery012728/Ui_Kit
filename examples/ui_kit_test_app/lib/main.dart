import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import 'catalog/component_catalog.dart';
import 'screens/home_screen.dart';
import 'state/test_app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UIKitTestApp());
}

/// Comprehensive UI_KIT validation application.
class UIKitTestApp extends StatefulWidget {
  /// Creates the test app.
  const UIKitTestApp({super.key});

  @override
  State<UIKitTestApp> createState() => _UIKitTestAppState();
}

class _UIKitTestAppState extends State<UIKitTestApp> {
  final TestAppState _state = TestAppState();
  late final List<CatalogEntry> _catalog = buildCatalog();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return UIKitApp(
          title: 'UI_KIT Test App',
          theme: _state.themeData(),
          config: UIKitConfig(
            renderingMode: _state.mode,
            appearance: _state.appearance,
            enableAnimations: true,
            enableHaptics: true,
            respectAccessibilitySettings: true,
          ),
          home: HomeScreen(state: _state, catalog: _catalog),
        );
      },
    );
  }
}
