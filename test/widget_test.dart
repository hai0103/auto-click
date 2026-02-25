import 'package:flutter_test/flutter_test.dart';
import 'package:auto_click/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const AutoClickApp());
    expect(find.text('Auto Clicker'), findsOneWidget);
  });
}
