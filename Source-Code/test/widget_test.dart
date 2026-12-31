import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/services/poll_prediction_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/widgets/poll_prediction_card.dart';

void main() {
  testWidgets(
      'Polliva prediction feature estimates trends and distinguishes them from actuals',
      (tester) async {
    final store = PollStore();
    final poll = store.allPolls.first;

    final report = PollPredictionService.estimate(poll);
    expect(report.projectedTotalVotes, greaterThan(poll.totalVotes));
    expect(report.confidenceLabel, 'High Confidence');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PollPredictionCard(poll: poll),
          ),
        ),
      ),
    );

    expect(find.text('ESTIMATED PREDICTION'), findsOneWidget);
    expect(find.text('Actual Result'), findsOneWidget);
    expect(find.text('Estimated Final Trend'), findsOneWidget);
    expect(find.textContaining('Projected Final Turnout:'), findsOneWidget);
  });
}
