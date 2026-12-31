import '../models/community_decision.dart';
import '../models/poll.dart';
import '../providers/auth_store.dart';

/// Breakdown of a member's Community Trust Score (0–100).
class TrustScoreReport {
  const TrustScoreReport({
    required this.totalScore,
    required this.trustTier,
    required this.participationScore,
    required this.discussionScore,
    required this.helpfulnessScore,
    required this.perks,
  });

  final int totalScore;
  final String trustTier;
  final int participationScore; // out of 40
  final int discussionScore; // out of 30
  final int helpfulnessScore; // out of 30
  final List<String> perks;
}

/// Computes a member's Community Trust Score from genuine participation,
/// respectful discussion, and helpful contributions.
abstract final class TrustScoreService {
  static TrustScoreReport evaluate({
    required PollivaUser? user,
    required List<Poll> allPolls,
    List<CommunityDecision> decisions = const [],
  }) {
    final votedCount = allPolls.where((p) => p.hasVoted).length;
    final createdCount = allPolls.where((p) => p.createdByMe).length;
    final userHandle = user?.handle ?? '@you';

    var userComments = 0;
    var helpfulReceived = 0;
    for (final poll in allPolls) {
      for (final comment in poll.comments) {
        if (comment.authorHandle == userHandle || comment.authorName == 'You') {
          userComments += 1;
          helpfulReceived += comment.likes;
        }
        for (final reply in comment.replies) {
          if (reply.authorHandle == userHandle || reply.authorName == 'You') {
            userComments += 1;
            helpfulReceived += reply.likes;
          }
        }
      }
    }

    final decisionVotes = decisions.where((d) => d.myVote != null).length;

    final verifiedBonus = (user?.isVerified ?? false) ? 16 : 6;
    final participation =
        (verifiedBonus + (votedCount * 6)).clamp(0, 40);

    final respectfulConductBonus = 12;
    final discussion =
        (respectfulConductBonus + (userComments * 6)).clamp(0, 30);

    final helpfulness = ((createdCount * 10) +
            (decisionVotes * 4) +
            (helpfulReceived * 2) +
            4)
        .clamp(0, 30);

    final total = (participation + discussion + helpfulness).clamp(0, 100);

    final String tier;
    final List<String> perks;
    if (total >= 85) {
      tier = 'Guardian of Trust';
      perks = const [
        'Verified Voter',
        'Top Discussion Highlight',
        'Civic Moderator Eligible',
      ];
    } else if (total >= 65) {
      tier = 'Community Pillar';
      perks = const [
        'Verified Voter',
        'Featured Poll Priority',
      ];
    } else if (total >= 40) {
      tier = 'Trusted Voice';
      perks = const [
        'Verified Voter',
        'Anonymous Vote Access',
      ];
    } else {
      tier = 'Rising Member';
      perks = const ['Starter Badge'];
    }

    return TrustScoreReport(
      totalScore: total,
      trustTier: tier,
      participationScore: participation,
      discussionScore: discussion,
      helpfulnessScore: helpfulness,
      perks: perks,
    );
  }
}
