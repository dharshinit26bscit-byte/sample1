import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import '../widgets/consensus_meter.dart';
import '../widgets/live_poll_chart.dart';
import '../widgets/poll_card.dart';
import '../widgets/poll_discussion_sheet.dart';

/// Explore screen showcasing trending polls and topic insights.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  final PollStore store;
  final AuthStore? authStore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sortedByVotes = [...store.allPolls]
      ..sort((a, b) => b.totalVotes.compareTo(a.totalVotes));

    final categories = PollCategory.values
        .where((category) => category != PollCategory.all)
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'Explore Trends',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Most active polls across the Polliva community',
            style: textTheme.bodyMedium?.copyWith(
              color: PollivaColors.mutedSlate,
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.9,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];
              final count = store.allPolls
                  .where((poll) => poll.category == category)
                  .length;
              final isEven = index.isEven;

              return InkWell(
                onTap: () => store.setCategory(category),
                borderRadius: BorderRadius.circular(18),
                child: Ink(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: isEven
                        ? PollivaColors.softSurfaceGradient
                        : const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [PollivaColors.pureWhite, Color(0xFFEFF6FF)],
                          ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PollivaColors.borderViolet),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isEven
                              ? PollivaColors.softViolet
                              : const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          category.icon,
                          color: isEven
                              ? PollivaColors.royalPurple
                              : PollivaColors.electricBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PollivaColors.inkIndigo,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '$count ${count == 1 ? 'poll' : 'polls'}',
                              style: const TextStyle(
                                color: PollivaColors.mutedSlate,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          if (sortedByVotes.isNotEmpty) ...[
            Text(
              'Community Consensus Pulse',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const SizedBox(height: 10),
            ConsensusMeterCard(poll: sortedByVotes.first),
            const SizedBox(height: 22),
          ],
          Text(
            'Top Voted Right Now',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 12),
          for (final poll in sortedByVotes) ...[
            PollCard(
              poll: poll,
              isAnonymousMode: authStore?.anonymousMode ?? false,
              onVote: (optionId) => store.vote(
                poll.id,
                optionId,
                anonymous: authStore?.anonymousMode ?? false,
              ),
              onToggleBookmark: () => store.toggleBookmark(poll.id),
              onOpenLiveCharts: () => showLivePollResultsSheet(
                context,
                store: store,
                pollId: poll.id,
                isAnonymousMode: authStore?.anonymousMode ?? false,
              ),
              onOpenDiscussion: () => showPollDiscussionSheet(
                context,
                store: store,
                pollId: poll.id,
                authStore: authStore,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
