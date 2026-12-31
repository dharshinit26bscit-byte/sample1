import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import 'consensus_meter.dart';
import 'poll_discussion_sheet.dart';
import 'poll_prediction_card.dart';

/// Vibrant colour palette for Polliva live charts and percentage bars.
const List<Color> pollChartPalette = [
  PollivaColors.royalPurple,
  PollivaColors.electricBlue,
  PollivaColors.vividViolet,
  Color(0xFF0EA5E9), // Sky Cyan
  Color(0xFFA855F7), // Orchid Violet
  Color(0xFF4F46E5), // Deep Indigo
];

Color optionChartColor(int index) =>
    pollChartPalette[index % pollChartPalette.length];

enum _ChartType { donut, bar }

/// Opens an interactive Live Poll Results modal sheet with real-time updates,
/// animated percentage bars, and colourful Donut / Bar charts.
Future<void> showLivePollResultsSheet(
  BuildContext context, {
  required PollStore store,
  required String pollId,
  bool isAnonymousMode = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PollivaColors.pureWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return _LivePollResultsSheet(
        store: store,
        pollId: pollId,
        isAnonymousMode: isAnonymousMode,
      );
    },
  );
}

class _LivePollResultsSheet extends StatefulWidget {
  const _LivePollResultsSheet({
    required this.store,
    required this.pollId,
    required this.isAnonymousMode,
  });

  final PollStore store;
  final String pollId;
  final bool isAnonymousMode;

  @override
  State<_LivePollResultsSheet> createState() => _LivePollResultsSheetState();
}

class _LivePollResultsSheetState extends State<_LivePollResultsSheet> {
  _ChartType _chartType = _ChartType.donut;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final poll = widget.store.allPolls.firstWhere(
          (p) => p.id == widget.pollId,
          orElse: () => widget.store.allPolls.first,
        );

        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.55,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PollivaColors.borderViolet,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _LivePulseBadge(active: widget.store.liveUpdatesEnabled),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Live Poll Results',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => widget.store.setLiveUpdates(
                        !widget.store.liveUpdatesEnabled,
                      ),
                      icon: Icon(
                        widget.store.liveUpdatesEnabled
                            ? Icons.pause_circle_outline_rounded
                            : Icons.play_circle_outline_rounded,
                        size: 18,
                      ),
                      label: Text(
                        widget.store.liveUpdatesEnabled ? 'Pause' : 'Live Feed',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  poll.question,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.inkIndigo,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                SegmentedButton<_ChartType>(
                  segments: const [
                    ButtonSegment(
                      value: _ChartType.donut,
                      label: Text('Donut Chart'),
                      icon: Icon(Icons.pie_chart_outline_rounded),
                    ),
                    ButtonSegment(
                      value: _ChartType.bar,
                      label: Text('Bar Chart'),
                      icon: Icon(Icons.bar_chart_rounded),
                    ),
                  ],
                  selected: {_chartType},
                  onSelectionChanged: (selection) {
                    setState(() => _chartType = selection.first);
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: PollivaColors.softSurfaceGradient,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: PollivaColors.borderViolet),
                  ),
                  child: _chartType == _ChartType.donut
                      ? AnimatedDonutPollChart(poll: poll)
                      : AnimatedBarPollChart(poll: poll),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Real-Time Breakdown',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${poll.totalVotes} total votes',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.royalPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < poll.options.length; i++) ...[
                  _LiveOptionProgressRow(
                    option: poll.options[i],
                    color: optionChartColor(i),
                    percentage: poll.percentageFor(poll.options[i]),
                    isSelected: poll.selectedOptionId == poll.options[i].id,
                    onTap: () => widget.store.vote(
                      poll.id,
                      poll.options[i].id,
                      anonymous: widget.isAnonymousMode,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                ConsensusMeterCard(poll: poll),
                const SizedBox(height: 14),
                PollPredictionCard(poll: poll),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    showPollDiscussionSheet(
                      context,
                      store: widget.store,
                      pollId: poll.id,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PollivaColors.royalPurple,
                    side: const BorderSide(color: PollivaColors.borderViolet),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.forum_outlined, size: 18),
                  label: Text(
                    'Discuss Results (${poll.totalCommentCount})',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _LivePulseBadge extends StatelessWidget {
  const _LivePulseBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFDCFCE7) : PollivaColors.softViolet,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? const Color(0xFF16A34A)
                  : PollivaColors.royalPurple,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            active ? 'LIVE' : 'RESULTS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: active
                  ? const Color(0xFF15803D)
                  : PollivaColors.royalPurple,
            ),
          ),
        ],
      ),
    );
  }
}

/// Colourful animated Donut Chart for [Poll] results.
class AnimatedDonutPollChart extends StatelessWidget {
  const AnimatedDonutPollChart({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 190,
          height: 190,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, animValue, _) {
              return CustomPaint(
                painter: _DonutChartPainter(
                  poll: poll,
                  progress: animValue,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${poll.totalVotes}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      const Text(
                        'votes',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < poll.options.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: optionChartColor(i),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${poll.options[i].label} (${(poll.percentageFor(poll.options[i]) * 100).round()}%)',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({required this.poll, required this.progress});

  final Poll poll;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;
    const strokeWidth = 24.0;

    final trackPaint = Paint()
      ..color = PollivaColors.softViolet
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final total = poll.totalVotes;
    if (total == 0) return;

    var startAngle = -math.pi / 2;
    for (var i = 0; i < poll.options.length; i++) {
      final fraction = poll.options[i].votes / total;
      final sweepAngle = fraction * 2 * math.pi * progress;
      if (sweepAngle <= 0) continue;

      final paint = Paint()
        ..color = optionChartColor(i)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.poll != poll || oldDelegate.progress != progress;
}

/// Colourful vertical bar chart for [Poll] results.
class AnimatedBarPollChart extends StatelessWidget {
  const AnimatedBarPollChart({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 195,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < poll.options.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${(poll.percentageFor(poll.options[i]) * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: optionChartColor(i),
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      height: 12 +
                          (poll.percentageFor(poll.options[i]).clamp(0.0, 1.0) *
                              115),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            optionChartColor(i),
                            optionChartColor(i).withValues(alpha: 0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      poll.options[i].label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LiveOptionProgressRow extends StatelessWidget {
  const _LiveOptionProgressRow({
    required this.option,
    required this.color,
    required this.percentage,
    required this.isSelected,
    required this.onTap,
  });

  final PollOption option;
  final Color color;
  final double percentage;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pct = (percentage * 100).round();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? PollivaColors.mistViolet : PollivaColors.iceWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : PollivaColors.borderViolet,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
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
                    option.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                ),
                Text(
                  '${option.votes} · $pct%',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: percentage.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: PollivaColors.softViolet,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
