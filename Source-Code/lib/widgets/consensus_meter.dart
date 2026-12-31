import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../theme/app_theme.dart';

/// Unique semicircular Consensus Meter measuring how strongly
/// community members agree or disagree on a [Poll].
class ConsensusMeterCard extends StatelessWidget {
  const ConsensusMeterCard({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final score = poll.consensusScore;
    final label = poll.consensusLabel;
    final leading = poll.leadingOption;
    final leadingPct = leading != null && poll.totalVotes > 0
        ? (poll.percentageFor(leading) * 100).round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: PollivaColors.softSurfaceGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PollivaColors.borderViolet),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  gradient: PollivaColors.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.speed_rounded,
                  size: 16,
                  color: PollivaColors.pureWhite,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Consensus Meter',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _verdictColor(score).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _verdictColor(score),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            height: 124,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: score / 100.0),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CustomPaint(
                  painter: _ConsensusGaugePainter(progress: value),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(value * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: PollivaColors.inkIndigo,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Agreement Index',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: PollivaColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Divided',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: PollivaColors.electricBlue,
                ),
              ),
              Text(
                'Mixed',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: PollivaColors.vividViolet,
                ),
              ),
              Text(
                'Unified',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: PollivaColors.royalPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            poll.totalVotes == 0
                ? 'Cast the first vote to start measuring community consensus.'
                : 'Leading choice "${leading?.label ?? ''}" holds $leadingPct% of ${poll.totalVotes} votes.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: PollivaColors.mutedSlate,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  static Color _verdictColor(int score) {
    if (score >= 80) return PollivaColors.deepViolet;
    if (score >= 55) return PollivaColors.royalPurple;
    if (score >= 30) return PollivaColors.vividViolet;
    return PollivaColors.electricBlue;
  }
}

/// Compact inline Consensus pill for [PollCard].
class ConsensusMiniBadge extends StatelessWidget {
  const ConsensusMiniBadge({
    super.key,
    required this.poll,
    this.onTap,
  });

  final Poll poll;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final score = poll.consensusScore;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: PollivaColors.mistViolet,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.speed_rounded,
              size: 13.5,
              color: PollivaColors.royalPurple,
            ),
            const SizedBox(width: 5),
            Text(
              '$score% · ${poll.consensusLabel}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: PollivaColors.inkIndigo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsensusGaugePainter extends CustomPainter {
  _ConsensusGaugePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = math.min(size.width / 2 - 14, size.height - 20);
    const strokeWidth = 16.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    final trackPaint = Paint()
      ..color = PollivaColors.softViolet
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    // Active gradient sweep
    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0) {
      final sweepPaint = Paint()
        ..shader = const LinearGradient(
          colors: [
            PollivaColors.electricBlue,
            PollivaColors.vividViolet,
            PollivaColors.royalPurple,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, math.pi, math.pi * clamped, false, sweepPaint);
    }

    // Indicator dot on the arc
    final angle = math.pi + (math.pi * clamped);
    final dotCenter = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    final outerDot = Paint()..color = PollivaColors.pureWhite;
    final innerDot = Paint()..color = PollivaColors.royalPurple;
    canvas.drawCircle(dotCenter, 9.5, outerDot);
    canvas.drawCircle(dotCenter, 5.5, innerDot);
  }

  @override
  bool shouldRepaint(covariant _ConsensusGaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
