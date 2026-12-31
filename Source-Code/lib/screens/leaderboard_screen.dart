import 'package:flutter/material.dart';

import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../services/gamification_service.dart';
import '../theme/app_theme.dart';

/// Community Leaderboard, Daily Voting Streaks, Points, and Achievement Levels.
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({
    super.key,
    required this.store,
    required this.authStore,
  });

  final PollStore store;
  final AuthStore authStore;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([store, authStore]),
      builder: (context, _) {
        final levelInfo = GamificationService.computeLevel(
          user: authStore.currentUser,
          allPolls: store.allPolls,
        );
        final entries = GamificationService.buildLeaderboard(
          user: authStore.currentUser,
          allPolls: store.allPolls,
        );
        final myRank = entries.indexWhere((e) => e.isCurrentUser) + 1;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Community Leaderboard',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: PollivaColors.brandGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: PollivaColors.pureWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'LEVEL ${levelInfo.level} · ${levelInfo.title.toUpperCase()}',
                            style: const TextStyle(
                              color: PollivaColors.pureWhite,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Rank #$myRank',
                          style: const TextStyle(
                            color: PollivaColors.pureWhite,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '${levelInfo.points} pts',
                          style: const TextStyle(
                            color: PollivaColors.pureWhite,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: PollivaColors.pureWhite,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 17,
                                color: PollivaColors.royalPurple,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${levelInfo.streakDays}-Day Streak',
                                style: const TextStyle(
                                  color: PollivaColors.royalPurple,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: levelInfo.progressToNext,
                        minHeight: 7,
                        backgroundColor:
                            PollivaColors.pureWhite.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          PollivaColors.pureWhite,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Next level at ${levelInfo.nextLevelPoints} pts',
                            style: TextStyle(
                              color: PollivaColors.pureWhite
                                  .withValues(alpha: 0.85),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: authStore.incrementDailyStreak,
                          style: TextButton.styleFrom(
                            foregroundColor: PollivaColors.pureWhite,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text(
                            '+ Check-in Streak',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Top Contributors',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < entries.length; i++) ...[
                _LeaderboardRowCard(
                  rank: i + 1,
                  entry: entries[i],
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LeaderboardRowCard extends StatelessWidget {
  const _LeaderboardRowCard({
    required this.rank,
    required this.entry,
  });

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final isTop3 = rank <= 3;

    return Card(
      color: entry.isCurrentUser
          ? PollivaColors.mistViolet
          : PollivaColors.pureWhite,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: isTop3 ? PollivaColors.brandGradient : null,
                color: isTop3 ? null : PollivaColors.softViolet,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '#$rank',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: isTop3
                      ? PollivaColors.pureWhite
                      : PollivaColors.royalPurple,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.isCurrentUser ? '${entry.name} (You)' : entry.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.inkIndigo,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    'Lvl ${entry.level} ${entry.levelTitle} · ${entry.badgesCount} badges',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: PollivaColors.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${entry.points} pts',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.royalPurple,
                    fontSize: 14,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 13,
                      color: PollivaColors.electricBlue,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${entry.streakDays}d',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.electricBlue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
