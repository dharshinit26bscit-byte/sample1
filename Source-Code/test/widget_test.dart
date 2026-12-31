import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/auth_store.dart';
import 'package:rainwater_calculator/providers/decision_board_store.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';
import 'package:rainwater_calculator/services/trust_score_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva Community Trust Score rewards genuine participation, discussion, and help',
      (tester) async {
    final pollStore = PollStore();
    final boardStore = DecisionBoardStore();
    final authStore = AuthStore();

    await authStore.signInWithGoogle(
      name: 'Dharshini',
      email: 'dharshini@polliva.app',
    );

    final initialReport = TrustScoreService.evaluate(
      user: authStore.currentUser,
      allPolls: pollStore.allPolls,
      decisions: boardStore.filteredDecisions,
    );

    pollStore.vote('p1', 'p1_o1');
    pollStore.addComment(
      pollId: 'p1',
      text: 'Respectful and constructive analysis of the options.',
      authorName: 'Dharshini',
      authorHandle: '@dharshini',
    );

    final boostedReport = TrustScoreService.evaluate(
      user: authStore.currentUser,
      allPolls: pollStore.allPolls,
      decisions: boardStore.filteredDecisions,
    );
    expect(boostedReport.totalScore, greaterThan(initialReport.totalScore));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProfileScreen(
            store: pollStore,
            authStore: authStore,
            boardStore: boardStore,
          ),
        ),
      ),
    );

    expect(find.text('Community Trust Score'), findsOneWidget);
    expect(find.text('Genuine Participation'), findsOneWidget);
    expect(find.text('Respectful Discussion'), findsOneWidget);
    expect(find.text('Helpful Contributions'), findsOneWidget);
  });
}
