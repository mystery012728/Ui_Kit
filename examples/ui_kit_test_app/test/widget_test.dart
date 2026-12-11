import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit_test_app/catalog/component_catalog.dart';
import 'package:ui_kit_test_app/main.dart';

void main() {
  test('catalog covers major categories', () {
    final catalog = buildCatalog();
    expect(catalog, isNotEmpty);
    expect(
      catalog.map((e) => e.category).toSet(),
      containsAll(CatalogCategory.values),
    );
    expect(catalog.where((e) => e.nativeHost), isNotEmpty);
  });

  testWidgets('home renders searchable gallery', (tester) async {
    await tester.pumpWidget(const UIKitTestApp());
    await tester.pumpAndSettle();

    expect(find.text('UI_KIT Test App'), findsOneWidget);
    expect(find.text('Rendering mode'), findsOneWidget);
    expect(find.text('Controls'), findsOneWidget);
    expect(find.text('UIKitButton'), findsOneWidget);
  });
}
