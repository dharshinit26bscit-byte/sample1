import '../models/poll.dart';
import '../providers/auth_store.dart';

class AchievementLevelInfo {
  const AchievementLevelInfo({
    required this.level,
    required this.title,
    required this.points,
    required this.streakDays,
    required this.nextLevelPoints,
    required this.progressToNext,
  });

  final int level;
  final String title;
  final int points;
  final int streakDays;
  final int nextLevelPoints;
  final double progressToNext;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.handle,
    required this.points,
    required this.level,
    required this.levelTitle,
    required this.streakDays,
    required this.badgesCount,
    this.isCurrentUser = false,
  });

  final String name;
  final String handle;
  final int points;
  final int level;
  final String levelTitle;
  final int streakDays;
  final int badgesCount;
  final bool isCurrentUser;
}

/// Computes points, achievement levels, daily voting streaks, and leaderboard rankings.
abstract final class GamificationService {
  static AchievementLevelInfo computeLevel({
    required PollivaUser? user,
    required List<Poll> allPolls,
  }) {
    final votedCount = allPolls.where((p) => p.hasVoted).length;
    final createdCount = allPolls.where((p) => p.createdByMe).length;
    final savedCount = allPolls.where((p) => p.isBookmarked).length;
    final streakDays = user?.votingStreakDays ?? 1;

    final points = 30 +
        (votedCount * 20) +
        (createdCount * 50) +
        (savedCount * 10) +
        (streakDays * 15);

    return _levelFromPoints(points, streakDays);
  }

  static AchievementLevelInfo _levelFromPoints(int points, int streakDays) {
    if (points < 100) {
      return AchievementLevelInfo(
        level: 1,
        title: 'Spark Starter',
        points: points,
        streakDays: streakDays,
        nextLevelPoints: 100,
        progressToNext: (points / 100).clamp(0.0, 1.0),
      );
    }
    if (points < 250) {
      return AchievementLevelInfo(
        level: 2,
        title: 'Voice Builder',
        points: points,
        streakDays: streakDays,
        nextLevelPoints: 250,
        progressToNext: ((points - 100) / 150).clamp(0.0, 1.0),
      );
    }
    if (points < 500) {
      return AchievementLevelInfo(
        level: 3,
        title: 'Pulse Shaper',
        points: points,
        streakDays: streakDays,
        nextLevelPoints: 500,
        progressToNext: ((points - 250) / 250).clamp(0.0, 1.0),
      );
    }
    if (points < 900) {
      return AchievementLevelInfo(
        level: 4,
        title: 'Civic Catalyst',
        points: points,
        streakDays: streakDays,
        nextLevelPoints: 900,
        progressToNext: ((points - 500) / 400).clamp(0.0, 1.0),
      );
    }
    return AchievementLevelInfo(
      level: 5,
      title: 'Polliva Legend',
      points: points,
      streakDays: streakDays,
      nextLevelPoints: 1200,
      progressToNext: 1.0,
    );
  }

  static List<LeaderboardEntry> buildLeaderboard({
    required PollivaUser? user,
    required List<Poll> allPolls,
  }) {
    final myInfo = computeLevel(user: user, allPolls: allPolls);
    final entries = <LeaderboardEntry>[
      LeaderboardEntry(
        name: user?.name ?? 'You',
        handle: user?.handle ?? '@you',
        points: myInfo.points,
        level: myInfo.level,
        levelTitle: myInfo.title,
        streakDays: myInfo.streakDays,
        badgesCount: 2 + allPolls.where((p) => p.hasVoted).length,
        isCurrentUser: true,
      ),
      const LeaderboardEntry(
        name: 'Aarav Mehta',
        handle: '@aarav_ux',
        points: 640,
        level: 4,
        levelTitle: 'Civic Catalyst',
        streakDays: 14,
        badgesCount: 6,
      ),
      const LeaderboardEntry(
        name: 'Priya Nair',
        handle: '@priya_dev',
        points: 520,
        level: 4,
        levelTitle: 'Civic Catalyst',
        streakDays: 9,
        badgesCount: 5,
      ),
      const LeaderboardEntry(
        name: 'Maya Lin',
        handle: '@maya_ui',
        points: 340,
        level: 3,
        levelTitle: 'Pulse Shaper',
        streakDays: 6,
        badgesCount: 4,
      ),
      const LeaderboardEntry(
        name: 'Karthik R',
        handle: '@karthik_civic',
        points: 195,
        level: 2,
        levelTitle: 'Voice Builder',
        streakDays: 4,
        badgesCount: 3,
      ),
    ];

    entries.sort((a, b) => b.points.compareTo(a.points));
    return entries;
  }
}
