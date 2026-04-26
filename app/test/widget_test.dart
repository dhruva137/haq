import 'package:flutter_test/flutter_test.dart';
import 'package:rakshak/main.dart';

void main() {
  testWidgets('Rakshak app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RakshakApp());
    expect(find.text('Rakshak'), findsOneWidget);
  });
}
