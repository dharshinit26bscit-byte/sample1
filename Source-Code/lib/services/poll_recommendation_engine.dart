import '../models/poll.dart';
import '../providers/auth_store.dart';

/// A poll paired with its personalized match percentage and reasons.
class RecommendedPoll {
  const RecommendedPoll({
    required this.poll,
    required this.matchPercent,
    required this.reasons,
  });

  final Poll poll;
  final int matchPercent;
  final List<String> reasons;
}

/// Recommends polls based on user interests, previous voting activity,
/// location preference, and favourite categories.
abstract final class PollRecommendationEngine {
  static List<RecommendedPoll> recommend({
    required List<Poll> allPolls,
    required PollivaUser? user,
  }) {
    final interests = (user?.interests ?? const ['Tech', 'Design', 'Product'])
        .map((e) => e.toLowerCase())
        .toSet();
    final favorites = (user?.favoriteCategories ?? const ['Design', 'Tech'])
        .map((e) => e.toLowerCase())
        .toSet();
    final preferredRegion = (user?.preferredRegion ?? 'India').toLowerCase();

    final votedCategories = allPolls
        .where((p) => p.hasVoted)
        .map((p) => p.categoryLabel.toLowerCase())
        .toSet();

    final scored = <RecommendedPoll>[];

    for (final poll in allPolls) {
      var score = 15;
      final reasons = <String>[];
      final catLower = poll.categoryLabel.toLowerCase();

      if (interests.contains(catLower)) {
        score += 30;
        reasons.add('Matches interest: ${poll.categoryLabel}');
      }
      if (favorites.contains(catLower)) {
        score += 25;
        reasons.add('Favourite category');
      }
      if (votedCategories.contains(catLower) && !poll.hasVoted) {
        score += 20;
        reasons.add('Based on past votes');
      }

      final regionLower = poll.location?.region.toLowerCase() ?? '';
      if (preferredRegion == 'global' && poll.location != null) {
        score += 10;
        reasons.add('Global opinion');
      } else if (regionLower.isNotEmpty && regionLower == preferredRegion) {
        score += 25;
        reasons.add('Near ${poll.location!.region}');
      }

      if (poll.hasVoted) {
        score -= 20;
      }
      if (reasons.isEmpty) {
        reasons.add('Popular in community');
      }

      scored.add(
        RecommendedPoll(
          poll: poll,
          matchPercent: score.clamp(25, 99),
          reasons: reasons,
        ),
      );
    }

    scored.sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
    return scored;
  }
}
