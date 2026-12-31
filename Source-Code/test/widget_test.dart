import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/compare_polls_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva ComparePollsScreen compares two or more polls with charts and opinions',
      (tester) async {
    final store = PollStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ComparePollsScreen(store: store),
      ),
    );

    expect(find.text('Compare Polls'), findsOneWidget);
    expect(find.text('COMPARISON HIGHLIGHTS'), findsOneWidget);
    expect(find.text('Consensus & Participation Chart'), findsOneWidget);
    expect(find.text('Detailed Charts & Community Opinions'), findsOneWidget);
    expect(find.textContaining('Poll #1'), findsOneWidget);
    expect(find.textContaining('Poll #2'), findsOneWidget);
  });
}
