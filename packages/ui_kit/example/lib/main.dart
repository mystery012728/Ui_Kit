import 'package:material_ui/material_ui.dart';
import 'package:mystery_ui_kit/mystery_ui_kit.dart';

void main() {
  runApp(
    const UIKitApp(
      config: UIKitConfig(
        renderingMode: UIKitRenderingMode.automatic,
      ),
      home: _Home(),
    ),
  );
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    return UIKitScaffold(
      navigationBar: const UIKitNavigationBar(
        title: Text('mystery_ui_kit'),
      ),
      body: Center(
        child: UIKitButton(
          label: 'Hello UI_KIT',
          onPressed: () {},
        ),
      ),
    );
  }
}
