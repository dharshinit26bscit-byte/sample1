import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Polliva splash transitions to login and verifies any email with OTP',
      (tester) async {
    await tester.pumpWidget(const PollivaApp());
    expect(find.text('Polliva'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Polliva'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'anyone@domain.com');
    await tester.enterText(fields.at(1), 'Secure123');
    await tester.tap(find.text('Continue & Verify OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Verify OTP'), findsOneWidget);
    await tester.tap(find.text('Auto-fill'));
    await tester.pump();
    await tester.tap(find.text('Verify & Enter Polliva'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
  });
}
