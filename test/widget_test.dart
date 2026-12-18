import 'package:flutter_test/flutter_test.dart';
import 'package:passport_snap/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PassportSnapApp());
    expect(find.byType(PassportSnapApp), findsOneWidget);
  });
}
