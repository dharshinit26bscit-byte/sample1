import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../services/poll_prediction_service.dart';
import '../theme/app_theme.dart';

/// Displays estimated voting trends alongside actual results with clear visual
/// separation (solid bars = Actual, outlined/dashed-style amber-violet = Estimated).
class PollPredictionCard extends StatelessWidget {
  const PollPredictionCard({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final report = PollPredictionService.estimate(poll);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_graph_rounded,
                      size: 13,
                      color: PollivaColors.pureWhite,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'ESTIMATED PREDICTION',
                      style: TextStyle(
                        color: PollivaColors.pureWhite,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                report.confidenceLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF92400E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            report.disclaimer,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF78350F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Projected Final Turnout: ${report.projectedTotalVotes} votes (Actual now: ${poll.totalVotes})',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 14),
          for (final item in report.optionPredictions) ...[
            _PredictionComparisonRow(item: item),
            const SizedBox(height: 12),
          ],
          const Row(
            children: [
              _LegendDot(
                color: PollivaColors.royalPurple,
                label: 'Actual Result',
              ),
              SizedBox(width: 16),
              _LegendDot(
                color: Color(0xFFD97706),
                label: 'Estimated Final Trend',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PredictionComparisonRow extends StatelessWidget {
  const _PredictionComparisonRow({required this.item});

  final OptionPrediction item;

  @override
  Widget build(BuildContext context) {
    final (trendLabel, trendColor) = switch (item.trend) {
      TrendDirection.rising => ('Rising', const Color(0xFF15803D)),
      TrendDirection.cooling => ('Cooling', PollivaColors.electricBlue),
      TrendDirection.steady => ('Steady', PollivaColors.mutedSlate),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.option.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                ),
              ),
            ),
            Text(
              'Actual ${item.actualPercent}% · Est. ${item.estimatedPercent}%',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              trendLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: trendColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (item.actualPercent / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: PollivaColors.softViolet,
            valueColor: const AlwaysStoppedAnimation<Color>(
              PollivaColors.royalPurple,
            ),
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (item.estimatedPercent / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: const Color(0xFFFEF3C7),
            valueColor: const AlwaysStoppedAnimation<Color>(
              Color(0xFFD97706),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: PollivaColors.inkIndigo,
          ),
        ),
      ],
    );
  }
}
