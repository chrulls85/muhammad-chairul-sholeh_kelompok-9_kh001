import 'package:flutter_test/flutter_test.dart';
import 'package:pertemuan4/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Universitas Esa Unggul'), findsOneWidget);
  });
}