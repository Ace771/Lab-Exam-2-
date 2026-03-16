import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hris_smart_assistant/features/auth/presentation/pages/login_page.dart';

void main() {
  Widget createWidgetUnderTest() {
    return const MaterialApp(
      home: LoginPage(),
    );
  }

  group('LoginPage Widget Test', () {
    testWidgets('should display login form fields and buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('เข้าสู่ระบบ'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('ใช้บัญชีตัวอย่าง'), findsOneWidget);
    });

    testWidgets('should show validation errors when fields are empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.enterText(find.byType(TextFormField).at(1), '');
      await tester.tap(find.text('Login'));
      await tester.pump();

      expect(find.text('กรุณากรอกอีเมล'), findsOneWidget);
      expect(find.text('กรุณากรอกรหัสผ่าน'), findsOneWidget);
    });

    testWidgets('should fill demo account when tapping demo button',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.enterText(find.byType(TextFormField).at(1), '');
      await tester.pump();

      await tester.tap(find.text('ใช้บัญชีตัวอย่าง'));
      await tester.pump();

      final editableTexts = tester.widgetList<EditableText>(
        find.byType(EditableText),
      );

      expect(editableTexts.length, 2);
      expect(editableTexts.elementAt(0).controller.text, 'user@hris.com');
      expect(editableTexts.elementAt(1).controller.text, '123456');
    });
  });
}