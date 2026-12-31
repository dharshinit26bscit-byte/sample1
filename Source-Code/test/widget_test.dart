import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets(
      'Polliva trending polls section displays popular and participated polls',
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

    expect(find.text('Trending Now'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.text('Trending Polls'), findsOneWidget);
    expect(find.text('All Trending'), findsOneWidget);
    expect(find.text('Most Voted'), findsOneWidget);
    expect(find.text('Most Discussed'), findsOneWidget);
    expect(find.text('High Debate'), findsOneWidget);

    await tester.tap(find.text('Most Voted'));
    await tester.pumpAndSettle();
    expect(find.text('#1 Trending'), findsOneWidget);
  });
}
