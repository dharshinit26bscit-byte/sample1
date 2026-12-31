import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/decision_board_store.dart';
import 'package:rainwater_calculator/screens/decision_board_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva Community Decision Board supports filtering and voting on proposals',
      (tester) async {
    final boardStore = DecisionBoardStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DecisionBoardScreen(boardStore: boardStore),
      ),
    );

    expect(find.text('Community Decision Board'), findsOneWidget);
    expect(find.text('Local Problems'), findsWidgets);
    expect(find.text('Public Facilities'), findsWidgets);
    expect(find.text('Community Events'), findsWidgets);
    expect(find.text('Improvements'), findsWidgets);

    await tester.tap(find.text('Support (148)'));
    await tester.pumpAndSettle();
    expect(find.text('Support (149)'), findsOneWidget);

    await tester.tap(find.text('Propose'));
    await tester.pumpAndSettle();
    expect(find.text('Submit Community Proposal'), findsOneWidget);
  });
}
