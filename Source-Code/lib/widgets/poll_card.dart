import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../theme/app_theme.dart';
import 'consensus_meter.dart';
import 'live_poll_chart.dart';
import 'poll_countdown_badge.dart';

/// Renders an option's image thumbnail (supports curated `preset:` cards and network URLs).
class OptionImageThumbnail extends StatelessWidget {
  const OptionImageThumbnail({
    super.key,
    required this.imageUrl,
    this.size = 42,
  });

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.startsWith('preset:')) {
      final preset = _presetFor(imageUrl.substring('preset:'.length));
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: preset.colors,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          preset.icon,
          color: PollivaColors.pureWhite,
          size: size * 0.52,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: PollivaColors.softViolet,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.image_outlined,
            color: PollivaColors.royalPurple,
            size: 20,
          ),
        ),
      ),
    );
  }

  static _VisualPreset _presetFor(String key) {
    return switch (key) {
      'violet' => const _VisualPreset(
          icon: Icons.palette_rounded,
          colors: [PollivaColors.royalPurple, PollivaColors.vividViolet],
        ),
      'blue' => const _VisualPreset(
          icon: Icons.water_drop_rounded,
          colors: [PollivaColors.electricBlue, PollivaColors.skyBlue],
        ),
      'qr' => const _VisualPreset(
          icon: Icons.qr_code_2_rounded,
          colors: [PollivaColors.deepViolet, PollivaColors.electricBlue],
        ),
      'rocket' => const _VisualPreset(
          icon: Icons.rocket_launch_rounded,
          colors: [PollivaColors.vividViolet, PollivaColors.electricBlue],
        ),
      'code' => const _VisualPreset(
          icon: Icons.code_rounded,
          colors: [Color(0xFF4F46E5), PollivaColors.royalPurple],
        ),
      _ => const _VisualPreset(
          icon: Icons.auto_awesome_rounded,
          colors: [PollivaColors.royalPurple, PollivaColors.electricBlue],
        ),
    };
  }
}

class _VisualPreset {
  const _VisualPreset({required this.icon, required this.colors});

  final IconData icon;
  final List<Color> colors;
}

/// Interactive card displaying a single [Poll] with description, deadline,
/// option images, and animated vote bars.
class PollCard extends StatelessWidget {
  const PollCard({
    super.key,
    required this.poll,
    required this.onVote,
    required this.onToggleBookmark,
    this.onOpenLiveCharts,
    this.onOpenDiscussion,
    this.onOpenIntegrity,
    this.onToggleAnonymous,
    this.isAnonymousMode = false,
  });

  final Poll poll;
  final ValueChanged<String> onVote;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onOpenLiveCharts;
  final VoidCallback? onOpenDiscussion;
  final VoidCallback? onOpenIntegrity;
  final VoidCallback? onToggleAnonymous;
  final bool isAnonymousMode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return StatefulBuilder(
      builder: (context, setLocalState) {
        final isClosed = poll.isClosed;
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
                          const SizedBox(height: 2),
                          PollCountdownBadge(
                            poll: poll,
                            onExpired: () => setLocalState(() {}),
                          ),
                        ],
                      ),
                    ),
                    _CategoryBadge(
                      label: poll.categoryLabel,
                      icon: poll.customCategory != null
                          ? Icons.label_outline_rounded
                          : poll.category.icon,
                    ),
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
            if (poll.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                poll.description,
                style: textTheme.bodySmall?.copyWith(
                  color: PollivaColors.mutedSlate,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 14),
            for (var i = 0; i < poll.options.length; i++) ...[
              _PollOptionTile(
                option: poll.options[i],
                accentColor: optionChartColor(i),
                percentage: poll.percentageFor(poll.options[i]),
                isSelected: poll.selectedOptionId == poll.options[i].id,
                showResults: poll.hasVoted || isClosed,
                onTap: isClosed ? null : () => onVote(poll.options[i].id),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ConsensusMiniBadge(
                  poll: poll,
                  onTap: onOpenLiveCharts,
                ),
                if (onOpenIntegrity != null)
                  InkWell(
                    onTap: onOpenIntegrity,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFBFDBFE),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 13.5,
                            color: PollivaColors.electricBlue,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Verify Integrity',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: PollivaColors.electricBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                if (isClosed)
                  const Text(
                    'Final results · Voting closed',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFB91C1C),
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else if (poll.allowAnonymous)
                  InkWell(
                    onTap: onToggleAnonymous,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (poll.votedAnonymously || isAnonymousMode)
                            ? const Color(0xFFEFF6FF)
                            : PollivaColors.pureWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (poll.votedAnonymously || isAnonymousMode)
                              ? const Color(0xFFBFDBFE)
                              : PollivaColors.borderViolet,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            (poll.votedAnonymously || isAnonymousMode)
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_outlined,
                            size: 13,
                            color: (poll.votedAnonymously || isAnonymousMode)
                                ? PollivaColors.electricBlue
                                : PollivaColors.mutedSlate,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            poll.votedAnonymously
                                ? 'Identity hidden'
                                : (isAnonymousMode
                                    ? 'Anonymous ON'
                                    : 'Anonymous'),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: (poll.votedAnonymously || isAnonymousMode)
                                  ? PollivaColors.electricBlue
                                  : PollivaColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (poll.hasVoted)
                  Text(
                    'Tap option to switch',
                    style: textTheme.bodySmall?.copyWith(
                      color: PollivaColors.mutedSlate,
                    ),
                  )
                else
                  Text(
                    'Tap option to vote',
                    style: textTheme.bodySmall?.copyWith(
                      color: PollivaColors.electricBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                if (onOpenDiscussion != null)
                  TextButton.icon(
                    onPressed: onOpenDiscussion,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: PollivaColors.electricBlue,
                    ),
                    icon: const Icon(Icons.forum_outlined, size: 16),
                    label: Text(
                      'Discuss (${poll.totalCommentCount})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (onOpenLiveCharts != null)
                  TextButton.icon(
                    onPressed: onOpenLiveCharts,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: PollivaColors.royalPurple,
                    ),
                    icon: const Icon(Icons.pie_chart_outline_rounded, size: 16),
                    label: const Text(
                      'Charts',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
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
      },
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
  const _CategoryBadge({required this.label, required this.icon});

  final String label;
  final IconData icon;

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
          Icon(icon, size: 13, color: PollivaColors.royalPurple),
          const SizedBox(width: 4),
          Text(
            label,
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
    required this.accentColor,
    required this.percentage,
    required this.isSelected,
    required this.showResults,
    required this.onTap,
  });

  final PollOption option;
  final Color accentColor;
  final double percentage;
  final bool isSelected;
  final bool showResults;
  final VoidCallback? onTap;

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
            color:
                isSelected ? PollivaColors.mistViolet : PollivaColors.iceWhite,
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
                            gradient: LinearGradient(
                              colors: [
                                accentColor.withValues(
                                  alpha: isSelected ? 0.25 : 0.14,
                                ),
                                accentColor.withValues(
                                  alpha: isSelected ? 0.14 : 0.06,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      if (option.imageUrl != null &&
                          option.imageUrl!.trim().isNotEmpty) ...[
                        const SizedBox(width: 10),
                        OptionImageThumbnail(
                          imageUrl: option.imageUrl!,
                          size: 36,
                        ),
                      ],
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
