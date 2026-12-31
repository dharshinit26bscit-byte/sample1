import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets(
      'Polliva AI Poll Assistant generates polls, suggests options, and improves clarity',
      (tester) async {
    await tester.pumpWidget(const PollivaApp());
    expect(find.text('Polliva'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'anyone@domain.com');
    await tester.enterText(fields.at(1), 'Secure123');
    await tester.tap(find.text('Continue & Verify OTP'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Auto-fill'));
    await tester.pump();
    await tester.tap(find.text('Verify & Enter Polliva'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('AI Poll Assistant'), findsOneWidget);
    await tester.tap(find.text('AI Poll Assistant'));
    await tester.pumpAndSettle();

    expect(find.text('Generate'), findsOneWidget);
    expect(find.text('Options'), findsOneWidget);
    expect(find.text('Improve'), findsOneWidget);

    await tester.tap(find.text('Improve'));
    await tester.pumpAndSettle();
    expect(find.text('Clarity Score'), findsOneWidget);
  });
}
