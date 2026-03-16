import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hris_smart_assistant/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('HRIS App Integration Test', () {
    testWidgets('login flow should navigate to home dashboard',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.text('เข้าสู่ระบบ'), findsOneWidget);

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(find.textContaining('สวัสดี,'), findsOneWidget);
      expect(find.text('เมนูหลัก'), findsOneWidget);
    });
  });
}