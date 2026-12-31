import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/widgets/poll_card.dart';
import 'package:rainwater_calculator/widgets/poll_integrity_sheet.dart';

void main() {
  testWidgets(
      'Polliva verification system prevents duplicate votes and reports poll reliability',
      (tester) async {
    final store = PollStore();
    final poll = store.allPolls.first;

    expect(
      store.recordVerifiedVoteOrBlockDuplicate(poll.id, voterKey: 'user_1'),
      isTrue,
    );
    expect(
      store.recordVerifiedVoteOrBlockDuplicate(poll.id, voterKey: 'user_1'),
      isFalse,
    );

    final report = store.reliabilityFor(poll);
    expect(report.duplicateAttemptsBlocked, 1);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => PollCard(
              poll: poll,
              onVote: (optId) => store.vote(poll.id, optId),
              onToggleBookmark: () {},
              onOpenIntegrity: () => showPollIntegritySheet(
                context,
                store: store,
                pollId: poll.id,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Verify Integrity'), findsOneWidget);
    await tester.tap(find.text('Verify Integrity'));
    await tester.pumpAndSettle();

    expect(find.text('Poll Integrity & Verification'), findsOneWidget);
    expect(find.text('Duplicate Votes Blocked'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });
}
