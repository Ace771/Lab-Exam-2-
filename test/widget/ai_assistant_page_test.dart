import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hris_smart_assistant/features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import 'package:hris_smart_assistant/features/auth/domain/entities/app_user.dart';

void main() {
  const mockUser = AppUser(
    id: 'U001',
    fullName: 'Sek Chat',
    email: 'user@hris.com',
    role: 'User',
    department: 'IT',
    position: 'Developer',
  );

  Widget createWidgetUnderTest() {
    return const ProviderScope(
      child: MaterialApp(
        home: AIAssistantPage(
          currentUser: mockUser,
        ),
      ),
    );
  }

  group('AIAssistantPage Widget Test', () {
    testWidgets('should render main AI assistant UI',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('AI Assistant'), findsOneWidget);
      expect(find.text('เลือกงานที่ต้องการ'), findsOneWidget);
      expect(find.text('ใส่ข้อความตัวอย่าง'), findsOneWidget);
      expect(find.text('ส่งให้ AI'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('should fill example text when tapping example button',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.tap(find.text('ใส่ข้อความตัวอย่าง'));
      await tester.pump();

      final textFormField = tester.widget<TextFormField>(
        find.byType(TextFormField),
      );

      expect(textFormField.controller?.text.isNotEmpty, true);
    });

    testWidgets('should show validation error when input is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byType(TextFormField), '');
      await tester.tap(find.text('ส่งให้ AI'));
      await tester.pump();

      expect(find.text('กรุณากรอกข้อความ'), findsOneWidget);
    });
  });
}