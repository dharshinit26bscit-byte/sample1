import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets(
      'Polliva live poll results display animated charts and percentage bars',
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

    expect(find.text('Live OFF'), findsOneWidget);
    await tester.tap(find.text('Live Charts').first);
    await tester.pumpAndSettle();

    expect(find.text('Live Poll Results'), findsOneWidget);
    expect(find.text('Donut Chart'), findsOneWidget);
    expect(find.text('Bar Chart'), findsOneWidget);

    await tester.tap(find.text('Bar Chart'));
    await tester.pumpAndSettle();
    expect(find.text('Real-Time Breakdown'), findsOneWidget);
  });
}
