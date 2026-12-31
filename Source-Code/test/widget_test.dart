import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/poll.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/widgets/poll_card.dart';

void main() {
  testWidgets(
      'Polliva displays live countdown timer and closes voting when expired',
      (tester) async {
    final store = PollStore();
    await store.createPoll(
      question: 'Short-lived poll countdown test?',
      category: PollCategory.tech,
      optionDrafts: const [
        PollOptionDraft(label: 'Option A'),
        PollOptionDraft(label: 'Option B'),
      ],
      deadline: DateTime.now().add(const Duration(seconds: 2)),
    );

    final createdPoll = store.allPolls.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: PollCard(
            poll: createdPoll,
            onVote: (optId) => store.vote(createdPoll.id, optId),
            onToggleBookmark: () {},
          ),
        ),
      ),
    );

    expect(find.text('Voting Closed'), findsNothing);
    expect(find.text('Tap an option to vote'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(find.text('Voting Closed'), findsOneWidget);
    expect(find.text('Final results · Voting closed'), findsOneWidget);

    store.vote(createdPoll.id, createdPoll.options.first.id);
    expect(store.allPolls.first.totalVotes, 0);
  });
}
