import '../models/poll.dart';

enum TrendDirection { rising, steady, cooling }

class OptionPrediction {
  const OptionPrediction({
    required this.option,
    required this.actualPercent,
    required this.estimatedPercent,
    required this.trend,
  });

  final PollOption option;
  final int actualPercent;
  final int estimatedPercent;
  final TrendDirection trend;
}

class PollPredictionReport {
  const PollPredictionReport({
    required this.projectedTotalVotes,
    required this.confidenceLabel,
    required this.optionPredictions,
    required this.disclaimer,
  });

  final int projectedTotalVotes;
  final String confidenceLabel;
  final List<OptionPrediction> optionPredictions;
  final String disclaimer;
}

/// Estimates future voting trends from current participation and remaining time,
/// clearly separated from actual recorded results.
abstract final class PollPredictionService {
  static PollPredictionReport estimate(Poll poll) {
    final total = poll.totalVotes;
    if (poll.isClosed || total == 0) {
      return PollPredictionReport(
        projectedTotalVotes: total,
        confidenceLabel: poll.isClosed ? 'Final (Closed)' : 'No Data Yet',
        disclaimer: poll.isClosed
            ? 'Voting is closed. Showing final actual results.'
            : 'Cast votes to generate an estimated participation trend.',
        optionPredictions: poll.options
            .map(
              (o) => OptionPrediction(
                option: o,
                actualPercent:
                    total == 0 ? 0 : (poll.percentageFor(o) * 100).round(),
                estimatedPercent:
                    total == 0 ? 0 : (poll.percentageFor(o) * 100).round(),
                trend: TrendDirection.steady,
              ),
            )
            .toList(),
      );
    }

    final remainingHours = poll.remainingDuration.inHours.clamp(1, 168);
    final growthFactor = 1.0 + (remainingHours / 48.0).clamp(0.12, 0.85);
    final projectedTotal = (total * growthFactor).round();

    // Estimate slight momentum shift toward leading option & balanced catch-up
    final leadingId = poll.leadingOption?.id;
    final rawWeights = <double>[];
    for (final opt in poll.options) {
      final share = poll.percentageFor(opt);
      final momentum = opt.id == leadingId ? 1.06 : 0.96;
      rawWeights.add((share * momentum).clamp(0.01, 1.0));
    }
    final weightSum = rawWeights.fold<double>(0, (s, w) => s + w);

    final predictions = <OptionPrediction>[];
    var allocatedPct = 0;
    for (var i = 0; i < poll.options.length; i++) {
      final opt = poll.options[i];
      final actualPct = (poll.percentageFor(opt) * 100).round();
      final estPct = i == poll.options.length - 1
          ? (100 - allocatedPct).clamp(0, 100)
          : ((rawWeights[i] / weightSum) * 100).round();
      allocatedPct += estPct;

      final TrendDirection trend;
      if (estPct > actualPct) {
        trend = TrendDirection.rising;
      } else if (estPct < actualPct) {
        trend = TrendDirection.cooling;
      } else {
        trend = TrendDirection.steady;
      }

      predictions.add(
        OptionPrediction(
          option: opt,
          actualPercent: actualPct,
          estimatedPercent: estPct,
          trend: trend,
        ),
      );
    }

    final confidence = total >= 300
        ? 'High Confidence'
        : total >= 100
            ? 'Moderate Confidence'
            : 'Early Estimate';

    return PollPredictionReport(
      projectedTotalVotes: projectedTotal,
      confidenceLabel: confidence,
      optionPredictions: predictions,
      disclaimer:
          'Estimated projection based on current participation — distinct from actual votes.',
    );
  }
}
