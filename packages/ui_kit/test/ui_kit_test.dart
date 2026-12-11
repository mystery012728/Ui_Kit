import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

void main() {
  test('default config uses automatic mode', () {
    const config = UIKitConfig();
    expect(config.renderingMode, UIKitRenderingMode.automatic);
  });

  test('engine resolves custom renderer', () {
    final renderer = UIKitEngine.resolveRenderer(
      mode: UIKitRenderingMode.custom,
      nativeAvailable: true,
    );
    expect(renderer, UIKitRenderer.customFlutter);
  });

  test('engine falls back when native unavailable', () {
    final renderer = UIKitEngine.resolveRenderer(
      mode: UIKitRenderingMode.native,
      nativeAvailable: false,
    );
    expect(renderer, UIKitRenderer.fallback);
  });

  test('UIKitGlass does not claim system Liquid Glass', () {
    expect(UIKitGlass.isSystemLiquidGlass, isFalse);
  });

  group('widgets', () {
    Widget wrap(
      Widget child, {
      UIKitRenderingMode mode = UIKitRenderingMode.automatic,
    }) {
      return UIKitApp(
        config: UIKitConfig(renderingMode: mode),
        home: Scaffold(body: Center(child: child)),
      );
    }

    testWidgets('UIKitIconButton builds and invokes onPressed', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        wrap(
          UIKitIconButton(
            icon: Icons.add,
            semanticLabel: 'Add',
            onPressed: () => pressed = true,
          ),
        ),
      );
      await tester.tap(find.byType(UIKitIconButton));
      expect(pressed, isTrue);
    });

    testWidgets('UIKitSwitch toggles value', (tester) async {
      var value = false;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return UIKitSwitch(
                value: value,
                semanticLabel: 'Notifications',
                onChanged: (next) => setState(() => value = next),
              );
            },
          ),
        ),
      );
      await tester.tap(find.byType(UIKitSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
    });

    testWidgets('UIKitCheckbox toggles value', (tester) async {
      var value = false;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return UIKitCheckbox(
                value: value,
                semanticLabel: 'Accept terms',
                onChanged: (next) => setState(() => value = next ?? false),
              );
            },
          ),
        ),
      );
      await tester.tap(find.byType(UIKitCheckbox));
      await tester.pumpAndSettle();
      expect(value, isTrue);
    });

    testWidgets('UIKitSlider updates value', (tester) async {
      var value = 0.2;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: 200,
                child: UIKitSlider(
                  value: value,
                  semanticLabel: 'Volume',
                  onChanged: (next) => setState(() => value = next),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.byType(UIKitSlider));
      await tester.pumpAndSettle();
      expect(value, isNot(0.2));
    });

    testWidgets('UIKitTextField accepts input in custom mode', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrap(
          UIKitTextField(
            controller: controller,
            placeholder: 'Email',
            semanticLabel: 'Email',
            renderingMode: UIKitRenderingMode.custom,
          ),
          mode: UIKitRenderingMode.custom,
        ),
      );
      await tester.enterText(find.byType(TextField), 'hello@uikit.dev');
      expect(controller.text, 'hello@uikit.dev');
    });

    testWidgets('UIKitSecureField obscures text', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrap(
          UIKitSecureField(
            controller: controller,
            placeholder: 'Password',
            renderingMode: UIKitRenderingMode.custom,
          ),
          mode: UIKitRenderingMode.custom,
        ),
      );
      await tester.enterText(find.byType(TextField), 'secret');
      expect(controller.text, 'secret');
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('UIKitRadio selects value', (tester) async {
      String? selected = 'a';
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return UIKitRadioGroup<String>(
                groupValue: selected,
                onChanged: (v) => setState(() => selected = v),
                child: const Row(
                  children: [
                    UIKitRadio<String>(value: 'a'),
                    UIKitRadio<String>(value: 'b'),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.byType(UIKitRadio<String>).last);
      await tester.pumpAndSettle();
      expect(selected, 'b');
    });

    testWidgets('UIKitSegmentedControl changes selection', (tester) async {
      String? selected = 'day';
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return UIKitSegmentedControl<String>(
                selected: selected,
                segments: const {
                  'day': Text('Day'),
                  'night': Text('Night'),
                },
                onSelectionChanged: (v) => setState(() => selected = v),
                renderingMode: UIKitRenderingMode.custom,
              );
            },
          ),
          mode: UIKitRenderingMode.custom,
        ),
      );
      await tester.tap(find.text('Night'));
      await tester.pumpAndSettle();
      expect(selected, 'night');
    });

    testWidgets('UIKitProgress and ActivityIndicator build', (tester) async {
      await tester.pumpWidget(
        wrap(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 120, child: UIKitProgress(value: 0.5)),
              UIKitActivityIndicator(semanticLabel: 'Loading'),
            ],
          ),
        ),
      );
      expect(find.byType(UIKitProgress), findsOneWidget);
      expect(find.byType(UIKitActivityIndicator), findsOneWidget);
    });

    testWidgets('UIKitButton still builds', (tester) async {
      await tester.pumpWidget(
        wrap(UIKitButton(label: 'Continue', onPressed: () {})),
      );
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('layout primitives build', (tester) async {
      await tester.pumpWidget(
        wrap(
          const UIKitSafeArea(
            child: UIKitVStack(
              spacing: 8,
              children: [
                UIKitContainer(height: 10, color: Colors.red),
                UIKitDivider(),
                UIKitHStack(
                  children: [
                    UIKitSpacer(width: 8),
                    Text('ok'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('ok'), findsOneWidget);
    });

    testWidgets('UIKitScaffold + NavigationBar build', (tester) async {
      await tester.pumpWidget(
        UIKitApp(
          home: UIKitScaffold(
            navigationBar: const UIKitNavigationBar(title: Text('Home')),
            body: const Center(child: Text('Body')),
          ),
        ),
      );
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('UIKitListTile builds', (tester) async {
      await tester.pumpWidget(
        wrap(
          UIKitListTile(
            title: const Text('Item'),
            subtitle: const Text('Detail'),
            onTap: () {},
          ),
        ),
      );
      expect(find.text('Item'), findsOneWidget);
    });

    testWidgets('effects build without claiming system glass', (tester) async {
      await tester.pumpWidget(
        wrap(
          const UIKitGlass(
            padding: EdgeInsets.all(12),
            child: Text('Frosted'),
          ),
        ),
      );
      expect(find.text('Frosted'), findsOneWidget);
      expect(UIKitGlass.isSystemLiquidGlass, isFalse);
    });

    testWidgets('UIKitBadge and Chip build', (tester) async {
      await tester.pumpWidget(
        wrap(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              UIKitBadge(label: '3'),
              UIKitChip(label: 'Tag'),
            ],
          ),
        ),
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Tag'), findsOneWidget);
    });
  });
}
