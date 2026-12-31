import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import '../widgets/consensus_meter.dart';
import '../widgets/live_poll_chart.dart';
import '../widgets/poll_card.dart';
import '../widgets/poll_discussion_sheet.dart';
import 'compare_polls_screen.dart';

enum _TrendingFilter {
  all('All Trending'),
  mostVoted('Most Voted'),
  mostDiscussed('Most Discussed'),
  highDebate('High Debate');

  const _TrendingFilter(this.label);

  final String label;
}

/// Explore & Trending Polls screen showcasing popular, interesting,
/// and highly participated polls.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  final PollStore store;
  final AuthStore? authStore;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  _TrendingFilter _filter = _TrendingFilter.all;

  List<Poll> _rankedPolls() {
    final polls = [...widget.store.trendingPolls];
    switch (_filter) {
      case _TrendingFilter.all:
        return polls;
      case _TrendingFilter.mostVoted:
        polls.sort((a, b) => b.totalVotes.compareTo(a.totalVotes));
        return polls;
      case _TrendingFilter.mostDiscussed:
        polls.sort(
          (a, b) => b.totalCommentCount.compareTo(a.totalCommentCount),
        );
        return polls;
      case _TrendingFilter.highDebate:
        polls.sort((a, b) => a.consensusScore.compareTo(b.consensusScore));
        return polls;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trendingPolls = _rankedPolls();

    final categories = PollCategory.values
        .where((category) => category != PollCategory.all)
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: PollivaColors.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: PollivaColors.pureWhite,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trending Polls',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    Text(
                      'Popular, interesting, and highly participated polls',
                      style: textTheme.bodySmall?.copyWith(
                        color: PollivaColors.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ComparePollsScreen(store: widget.store),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.compare_arrows_rounded, size: 17),
                label: const Text(
                  'Compare',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _TrendingFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _TrendingFilter.values[index];
                final isSelected = _filter == filter;
                return ChoiceChip(
                  selected: isSelected,
                  onSelected: (_) => setState(() => _filter = filter),
                  label: Text(filter.label),
                  showCheckmark: false,
                  selectedColor: PollivaColors.royalPurple,
                  backgroundColor: PollivaColors.pureWhite,
                  side: BorderSide(
                    color: isSelected
                        ? PollivaColors.royalPurple
                        : PollivaColors.borderViolet,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? PollivaColors.pureWhite
                        : PollivaColors.inkIndigo,
                  ),
                );
              },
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
              mainAxisExtent: 76,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];
              final count = widget.store.allPolls
                  .where((poll) => poll.category == category)
                  .length;
              final isEven = index.isEven;

              return InkWell(
                onTap: () => widget.store.setCategory(category),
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PollivaColors.inkIndigo,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '$count ${count == 1 ? 'poll' : 'polls'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: PollivaColors.mutedSlate,
                                fontSize: 11.5,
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
          if (trendingPolls.isNotEmpty) ...[
            Text(
              'Community Consensus Pulse',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const SizedBox(height: 10),
            ConsensusMeterCard(poll: trendingPolls.first),
            const SizedBox(height: 22),
          ],
          Text(
            'Top Participated Polls',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < trendingPolls.length; i++) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: i < 3
                          ? PollivaColors.brandGradient
                          : const LinearGradient(
                              colors: [
                                PollivaColors.softViolet,
                                PollivaColors.mistViolet,
                              ],
                            ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '#${i + 1} Trending',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: i < 3
                            ? PollivaColors.pureWhite
                            : PollivaColors.royalPurple,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${trendingPolls[i].totalVotes} votes · ${trendingPolls[i].totalCommentCount} comments',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PollivaColors.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            PollCard(
              poll: trendingPolls[i],
              isAnonymousMode: widget.authStore?.anonymousMode ?? false,
              onVote: (optionId) => widget.store.vote(
                trendingPolls[i].id,
                optionId,
                anonymous: widget.authStore?.anonymousMode ?? false,
              ),
              onToggleBookmark: () =>
                  widget.store.toggleBookmark(trendingPolls[i].id),
              onOpenLiveCharts: () => showLivePollResultsSheet(
                context,
                store: widget.store,
                pollId: trendingPolls[i].id,
                isAnonymousMode: widget.authStore?.anonymousMode ?? false,
              ),
              onOpenDiscussion: () => showPollDiscussionSheet(
                context,
                store: widget.store,
                pollId: trendingPolls[i].id,
                authStore: widget.authStore,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}
