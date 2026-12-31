import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import '../widgets/consensus_meter.dart';
import '../widgets/live_poll_chart.dart';

/// Allows users to compare two or more polls using colourful charts,
/// percentages, and community opinions.
class ComparePollsScreen extends StatefulWidget {
  const ComparePollsScreen({super.key, required this.store});

  final PollStore store;

  @override
  State<ComparePollsScreen> createState() => _ComparePollsScreenState();
}

class _ComparePollsScreenState extends State<ComparePollsScreen> {
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.store.allPolls.take(2).map((p) => p.id).toSet();
  }

  void _togglePoll(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        if (_selectedIds.length > 2) {
          _selectedIds.remove(id);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Select at least 2 polls to compare.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final allPolls = widget.store.allPolls;
        final selected = allPolls
            .where((p) => _selectedIds.contains(p.id))
            .toList();

        final highestVotesPoll = selected.isEmpty
            ? null
            : selected.reduce(
                (a, b) => a.totalVotes >= b.totalVotes ? a : b,
              );
        final highestConsensusPoll = selected.isEmpty
            ? null
            : selected.reduce(
                (a, b) => a.consensusScore >= b.consensusScore ? a : b,
              );

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Compare Polls',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const Text(
                'Select 2 or more polls to compare',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: allPolls.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final poll = allPolls[index];
                    final isSelected = _selectedIds.contains(poll.id);
                    return FilterChip(
                      selected: isSelected,
                      onSelected: (_) => _togglePoll(poll.id),
                      label: Text(
                        poll.question,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      selectedColor: PollivaColors.royalPurple,
                      backgroundColor: PollivaColors.pureWhite,
                      checkmarkColor: PollivaColors.pureWhite,
                      side: BorderSide(
                        color: isSelected
                            ? PollivaColors.royalPurple
                            : PollivaColors.borderViolet,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? PollivaColors.pureWhite
                            : PollivaColors.inkIndigo,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              if (highestVotesPoll != null && highestConsensusPoll != null)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: PollivaColors.brandGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'COMPARISON HIGHLIGHTS',
                        style: TextStyle(
                          color: PollivaColors.pureWhite,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Most Participated: "${highestVotesPoll.question}" (${highestVotesPoll.totalVotes} votes)',
                        style: const TextStyle(
                          color: PollivaColors.pureWhite,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Strongest Agreement: "${highestConsensusPoll.question}" (${highestConsensusPoll.consensusScore}% Consensus)',
                        style: TextStyle(
                          color: PollivaColors.pureWhite.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              const Text(
                'Consensus & Participation Chart',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (var i = 0; i < selected.length; i++) ...[
                        _ComparisonMetricBar(
                          index: i,
                          poll: selected[i],
                        ),
                        if (i < selected.length - 1) const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Detailed Charts & Community Opinions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < selected.length; i++) ...[
                _PollComparisonCard(
                  index: i,
                  poll: selected[i],
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ComparisonMetricBar extends StatelessWidget {
  const _ComparisonMetricBar({required this.index, required this.poll});

  final int index;
  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final leading = poll.leadingOption;
    final leadingPct = leading != null && poll.totalVotes > 0
        ? (poll.percentageFor(leading) * 100).round()
        : 0;
    final color = optionChartColor(index);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                poll.question,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                  fontSize: 13.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Lead: $leadingPct%',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: color,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (leadingPct / 100).clamp(0.0, 1.0),
            minHeight: 9,
            backgroundColor: PollivaColors.softViolet,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${poll.totalVotes} votes · ${poll.consensusScore}% consensus (${poll.consensusLabel}) · ${poll.totalCommentCount} comments',
          style: const TextStyle(
            fontSize: 11.5,
            color: PollivaColors.mutedSlate,
          ),
        ),
      ],
    );
  }
}

class _PollComparisonCard extends StatelessWidget {
  const _PollComparisonCard({required this.index, required this.poll});

  final int index;
  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final topComment = poll.comments.isNotEmpty ? poll.comments.first : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: optionChartColor(index).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Poll #${index + 1} · ${poll.categoryLabel}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: optionChartColor(index),
                    ),
                  ),
                ),
                const Spacer(),
                ConsensusMiniBadge(poll: poll),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              poll.question,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const SizedBox(height: 14),
            AnimatedDonutPollChart(poll: poll),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PollivaColors.mistViolet,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.forum_outlined,
                    size: 16,
                    color: PollivaColors.royalPurple,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      topComment != null
                          ? 'Top opinion (${topComment.authorHandle}): "${topComment.text}"'
                          : 'Community sentiment: ${poll.consensusLabel} across ${poll.totalVotes} votes.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PollivaColors.inkIndigo,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
