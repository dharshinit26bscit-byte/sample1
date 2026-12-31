import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../theme/app_theme.dart';

/// Interactive card displaying a single [Poll] with animated vote bars.
class PollCard extends StatelessWidget {
  const PollCard({
    super.key,
    required this.poll,
    required this.onVote,
    required this.onToggleBookmark,
  });

  final Poll poll;
  final ValueChanged<String> onVote;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _AuthorAvatar(name: poll.authorName),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        poll.authorName,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      Text(
                        '${poll.authorHandle} · ${poll.timeRemaining}',
                        style: textTheme.bodySmall?.copyWith(
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                _CategoryBadge(category: poll.category),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              poll.question,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: PollivaColors.inkIndigo,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            for (final option in poll.options) ...[
              _PollOptionTile(
                option: option,
                percentage: poll.percentageFor(option),
                isSelected: poll.selectedOptionId == option.id,
                showResults: poll.hasVoted,
                onTap: () => onVote(option.id),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: PollivaColors.mistViolet,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.how_to_vote_rounded,
                        size: 15,
                        color: PollivaColors.royalPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${poll.totalVotes} votes',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.royalPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (poll.hasVoted)
                  Text(
                    'Tap another option to switch',
                    style: textTheme.bodySmall?.copyWith(
                      color: PollivaColors.mutedSlate,
                    ),
                  )
                else
                  Text(
                    'Tap an option to vote',
                    style: textTheme.bodySmall?.copyWith(
                      color: PollivaColors.electricBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const Spacer(),
                IconButton(
                  onPressed: onToggleBookmark,
                  tooltip: poll.isBookmarked ? 'Remove bookmark' : 'Save poll',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    poll.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: poll.isBookmarked
                        ? PollivaColors.electricBlue
                        : PollivaColors.mutedSlate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        gradient: PollivaColors.brandGradient,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: PollivaColors.pureWhite,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

  final PollCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: PollivaColors.softViolet,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 13, color: PollivaColors.royalPurple),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: PollivaColors.royalPurple,
            ),
          ),
        ],
      ),
    );
  }
}

class _PollOptionTile extends StatelessWidget {
  const _PollOptionTile({
    required this.option,
    required this.percentage,
    required this.isSelected,
    required this.showResults,
    required this.onTap,
  });

  final PollOption option;
  final double percentage;
  final bool isSelected;
  final bool showResults;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final percentText = '${(percentage * 100).round()}%';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected
                ? PollivaColors.mistViolet
                : PollivaColors.iceWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? PollivaColors.royalPurple
                  : PollivaColors.borderViolet,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              children: [
                if (showResults)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: percentage.clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      PollivaColors.royalPurple.withValues(alpha: 0.22),
                                      PollivaColors.electricBlue.withValues(alpha: 0.18),
                                    ],
                                  )
                                : LinearGradient(
                                    colors: [
                                      PollivaColors.softViolet.withValues(alpha: 0.9),
                                      PollivaColors.mistViolet,
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: isSelected
                            ? PollivaColors.royalPurple
                            : PollivaColors.mutedSlate,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          option.label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: PollivaColors.inkIndigo,
                          ),
                        ),
                      ),
                      if (showResults) ...[
                        const SizedBox(width: 8),
                        Text(
                          percentText,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? PollivaColors.royalPurple
                                : PollivaColors.electricBlue,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
