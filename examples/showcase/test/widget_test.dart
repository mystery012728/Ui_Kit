import 'package:flutter_test/flutter_test.dart';
import 'package:showcase/main.dart';

void main() {
  testWidgets('showcase loads UI_KIT home', (tester) async {
    await tester.pumpWidget(const ShowcaseApp());
    expect(find.textContaining('One API'), findsOneWidget);
    expect(find.text('Automatic button'), findsOneWidget);
  });
}
