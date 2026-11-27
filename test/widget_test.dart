import 'package:flutter_test/flutter_test.dart';
import 'package:bebas/main.dart';

void main() {
  testWidgets('PraktikumCrudApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const PraktikumCrudApp());
    expect(find.text('Manajemen User & Admin'), findsOneWidget);
  });
}