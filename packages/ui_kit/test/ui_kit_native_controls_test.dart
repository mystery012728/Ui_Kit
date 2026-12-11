import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mystery_ui_kit/src/native/ui_kit_native_view_types.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

/// Records platform-view creation and per-view channel traffic so the iOS
/// native path can run under `flutter test`.
class _FakeNativeHost {
  _FakeNativeHost(this.tester);

  final WidgetTester tester;
  final Map<String, int> viewIds = <String, int>{};
  final List<MethodCall> calls = <MethodCall>[];

  TestDefaultBinaryMessenger get _messenger =>
      tester.binding.defaultBinaryMessenger;

  void install() {
    _messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      call,
    ) async {
      if (call.method == 'create') {
        final args = call.arguments as Map<Object?, Object?>;
        final type = args['viewType']! as String;
        final id = args['id']! as int;
        viewIds[type] = id;
        _messenger.setMockMethodCallHandler(MethodChannel('$type/$id'), (
          inner,
        ) async {
          calls.add(inner);
          if (inner.method == 'getIntrinsicSize' ||
              inner.method == 'updateConfig') {
            return <String, Object>{'width': 120.0, 'height': 44.0};
          }
          return null;
        });
      }
      return null;
    });
  }

  /// Simulates the native view invoking [method] on its Dart channel.
  Future<void> send(String viewType, String method, [Object? args]) async {
    final id = viewIds[viewType]!;
    await _messenger.handlePlatformMessage(
      '$viewType/$id',
      const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
      (_) {},
    );
  }

  Iterable<MethodCall> named(String method) =>
      calls.where((c) => c.method == method);
}

/// Runs [body] with the iOS target platform (native glass path enabled).
void iosTest(String description, WidgetTesterCallback body) => testWidgets(
  description,
  body,
  variant: TargetPlatformVariant.only(TargetPlatform.iOS),
);

Widget _wrap(Widget child) => UIKitApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  test('every Dart native view type is registered by the iOS plugin', () {
    final swift = File(
      'ios/mystery_ui_kit/Sources/mystery_ui_kit/UiKitIosPlugin.swift',
    ).readAsStringSync();
    const types = <String>[
      UIKitNativeViewTypes.button,
      UIKitNativeViewTypes.iconButton,
      UIKitNativeViewTypes.tabBar,
      UIKitNativeViewTypes.switchControl,
      UIKitNativeViewTypes.checkbox,
      UIKitNativeViewTypes.slider,
      UIKitNativeViewTypes.stepper,
      UIKitNativeViewTypes.segmented,
      UIKitNativeViewTypes.textField,
      UIKitNativeViewTypes.searchBar,
      UIKitNativeViewTypes.progress,
      UIKitNativeViewTypes.activityIndicator,
      UIKitNativeViewTypes.menu,
      UIKitNativeViewTypes.toolbar,
      UIKitNativeViewTypes.buttonGroup,
      UIKitNativeViewTypes.datePicker,
      UIKitNativeViewTypes.colorPicker,
      UIKitNativeViewTypes.container,
    ];
    for (final type in types) {
      expect(swift, contains('"$type"'), reason: type);
    }
    final presenter = File(
      'ios/mystery_ui_kit/Sources/mystery_ui_kit/UIKitNativePresenter.swift',
    ).readAsStringSync();
    expect(presenter, contains('"${UIKitNativeViewTypes.presenterChannel}"'));
  });

  test('native presenter is a no-op off iOS', () async {
    expect(await UIKitNativePresenter.presentSheet(title: 'x'), isFalse);
    expect(await UIKitNativePresenter.presentPopover(title: 'x'), isFalse);
    expect(await UIKitNativePresenter.presentAlert(title: 'x'), isNull);
  });

  group('iOS native path', () {
    late _FakeNativeHost host;

    iosTest('UIKitSwitch embeds native view and reverts ignored changes', (
      tester,
    ) async {
      host = _FakeNativeHost(tester)..install();
      final changes = <bool>[];
      await tester.pumpWidget(
        _wrap(UIKitSwitch(value: false, onChanged: changes.add)),
      );
      await tester.pump();
      expect(find.byType(UiKitView), findsOneWidget);
      expect(host.viewIds, contains(UIKitNativeViewTypes.switchControl));

      await host.send(UIKitNativeViewTypes.switchControl, 'onChanged', true);
      await tester.pump();
      expect(changes, <bool>[true]);
      // Parent ignored the change → native is told to snap back to false.
      final updates = host.named('updateConfig').toList();
      expect(updates, isNotEmpty);
      expect((updates.last.arguments as Map<Object?, Object?>)['value'], false);
    });

    iosTest('UIKitSegmentedControl maps native index to key', (tester) async {
      host = _FakeNativeHost(tester)..install();
      String? selected = 'a';
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => UIKitSegmentedControl<String>(
              segments: const {'a': Text('A'), 'b': Text('B')},
              selected: selected,
              onSelectionChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      );
      await tester.pump();
      await host.send(UIKitNativeViewTypes.segmented, 'onIndexChanged', 1);
      await tester.pump();
      expect(selected, 'b');
    });

    iosTest('UIKitSegmentedControl falls back for non-Text segments', (
      tester,
    ) async {
      host = _FakeNativeHost(tester)..install();
      await tester.pumpWidget(
        _wrap(
          UIKitSegmentedControl<int>(
            segments: const {0: Icon(CupertinoIcons.house), 1: Text('B')},
            selected: 0,
            onSelectionChanged: (_) {},
          ),
        ),
      );
      expect(find.byType(UiKitView), findsNothing);
    });

    iosTest('UIKitTextField syncs controller with native text', (tester) async {
      host = _FakeNativeHost(tester)..install();
      final controller = TextEditingController(text: 'hi');
      addTearDown(controller.dispose);
      final changes = <String>[];
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 300,
            child: UIKitTextField(
              controller: controller,
              onChanged: changes.add,
            ),
          ),
        ),
      );
      await tester.pump();

      await host.send(UIKitNativeViewTypes.textField, 'onChanged', 'hello');
      expect(controller.text, 'hello');
      expect(changes, <String>['hello']);
      expect(host.named('setText'), isEmpty);

      controller.text = 'reset';
      await tester.pump();
      expect(host.named('setText').single.arguments, 'reset');
    });

    iosTest('UIKitMenu and UIKitToolbar route native ids', (tester) async {
      host = _FakeNativeHost(tester)..install();
      final hits = <String>[];
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UIKitMenu.text(
                label: 'Edit',
                items: [
                  UIKitMenuItem(
                    title: 'Copy',
                    onPressed: () => hits.add('copy'),
                  ),
                  UIKitMenuItem(
                    id: 'del',
                    title: 'Delete',
                    onPressed: () => hits.add('delete'),
                  ),
                ],
              ),
              SizedBox(
                width: 300,
                child: UIKitToolbar(
                  actions: [
                    UIKitBarAction(
                      id: 'share',
                      sfSymbol: 'square.and.arrow.up',
                      onPressed: () => hits.add('share'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await host.send(UIKitNativeViewTypes.menu, 'onSelected', 'del');
      await host.send(UIKitNativeViewTypes.menu, 'onSelected', '0');
      await host.send(UIKitNativeViewTypes.toolbar, 'onAction', 'share');
      expect(hits, <String>['delete', 'copy', 'share']);
    });

    iosTest('UIKitNavigationBar composes native icon buttons', (tester) async {
      host = _FakeNativeHost(tester)..install();
      await tester.pumpWidget(
        UIKitApp(
          home: UIKitScaffold(
            navigationBar: UIKitNavigationBar(
              title: const Text('Inbox'),
              trailingActions: [
                UIKitBarAction(
                  id: 'more',
                  sfSymbol: 'ellipsis',
                  onPressed: () {},
                ),
              ],
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.byType(UIKitIconButton), findsOneWidget);
      expect(host.viewIds, contains(UIKitNativeViewTypes.iconButton));
    });
  });

  group('Flutter fallbacks', () {
    testWidgets('UIKitButtonGroup and UIKitToolbar invoke callbacks', (
      tester,
    ) async {
      final hits = <String>[];
      await tester.pumpWidget(
        UIKitApp(
          home: Scaffold(
            body: Center(
              child: UIKitButtonGroup(
                buttons: [
                  UIKitGroupButton(
                    id: 'save',
                    label: 'Save',
                    onPressed: () => hits.add('save'),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: UIKitToolbar(
              actions: [
                UIKitBarAction(
                  id: 'add',
                  icon: CupertinoIcons.add,
                  onPressed: () => hits.add('add'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.tap(find.byIcon(CupertinoIcons.add));
      expect(hits, <String>['save', 'add']);
    });

    testWidgets('UIKitDatePicker and UIKitColorPicker build', (tester) async {
      Color? picked;
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UIKitDatePicker(
                value: DateTime(2026, 1, 2),
                onChanged: (_) {},
                semanticLabel: 'Date',
              ),
              UIKitColorPicker(
                value: const Color(0xFF000000),
                swatches: const [Color(0xFFFF0000)],
                onChanged: (c) => picked = c,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(UIKitDatePicker), findsOneWidget);
      await tester.tap(find.byType(UIKitColorPicker));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(GestureDetector).last);
      await tester.pumpAndSettle();
      expect(picked, const Color(0xFFFF0000));
    });

    testWidgets('UIKitGlassContainer is tappable', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          UIKitGlassContainer(
            onPressed: () => taps++,
            padding: const EdgeInsets.all(12),
            child: const Text('Card'),
          ),
        ),
      );
      await tester.tap(find.text('Card'));
      expect(taps, 1);
    });
  });
}
