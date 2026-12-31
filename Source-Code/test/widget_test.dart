import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Polliva auth flow and user profile screen render properly',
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
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('COMMUNITY PARTICIPATION SCORE'), findsOneWidget);
    expect(find.text('Interests'), findsOneWidget);
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('Voting History'), findsOneWidget);
  });
}
