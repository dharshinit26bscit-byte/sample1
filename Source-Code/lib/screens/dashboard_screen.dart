import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/notification_store.dart';
import '../providers/poll_store.dart';
import '../providers/settings_store.dart';
import '../services/gamification_service.dart';
import '../services/poll_recommendation_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/live_poll_chart.dart';
import '../widgets/poll_card.dart';
import '../widgets/poll_countdown_badge.dart';
import '../widgets/poll_discussion_sheet.dart';
import '../widgets/poll_integrity_sheet.dart';
import 'compare_polls_screen.dart';
import 'leaderboard_screen.dart';
import 'local_discovery_screen.dart';

/// Main Home feed screen for Polliva.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    this.authStore,
    this.notificationStore,
    this.settingsStore,
    required this.onCreatePoll,
    this.onOpenDecisionBoard,
    this.onOpenNotifications,
    this.onOpenVoiceAssistant,
  });

  final PollStore store;
  final AuthStore? authStore;
  final NotificationStore? notificationStore;
  final SettingsStore? settingsStore;
  final VoidCallback onCreatePoll;
  final VoidCallback? onOpenDecisionBoard;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenVoiceAssistant;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polls = store.filteredPolls;
    final featured = store.featuredPoll;
    final trendingTop = store.trendingPolls.take(3).toList();
    final recommended = PollRecommendationEngine.recommend(
      allPolls: store.allPolls,
      user: authStore?.currentUser,
    ).take(3).toList();
    final isAnon = authStore?.anonymousMode ?? false;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PollivaHeader(
                    onCreatePoll: onCreatePoll,
                    unreadNotifications: notificationStore?.unreadCount ?? 0,
                    onOpenNotifications: onOpenNotifications,
                    onOpenVoiceAssistant: onOpenVoiceAssistant,
                    tagline: settingsStore?.strings.tagline ??
                        'Live community decisions',
                    newPollLabel: settingsStore?.strings.newPoll ?? 'New Poll',
                  ),
                  const SizedBox(height: 18),
                  _SearchField(
                    value: store.searchQuery,
                    onChanged: store.setSearchQuery,
                  ),
                  const SizedBox(height: 12),
                  if (authStore != null) ...[
                    _AnonymousModeBanner(
                      enabled: isAnon,
                      onChanged: authStore!.setAnonymousMode,
                    ),
                    const SizedBox(height: 12),
                  ] else
                    const SizedBox(height: 6),
                  if (onOpenDecisionBoard != null) ...[
                    _DecisionBoardBanner(onTap: onOpenDecisionBoard!),
                    const SizedBox(height: 12),
                  ],
                  _LocalDiscoveryBanner(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LocalDiscoveryScreen(
                            store: store,
                            authStore: authStore,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  if (authStore != null) ...[
                    _StreakLeaderboardPill(
                      levelInfo: GamificationService.computeLevel(
                        user: authStore!.currentUser,
                        allPolls: store.allPolls,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LeaderboardScreen(
                              store: store,
                              authStore: authStore!,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                  _FeaturedHeroCard(
                    poll: featured,
                    onQuickVote: () => store.vote(
                      featured.id,
                      featured.options.first.id,
                      anonymous: isAnon,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 20,
                        color: PollivaColors.royalPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Trending Now',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 132,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: trendingTop.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = trendingTop[index];
                        return _TrendingMiniCard(
                          rank: index + 1,
                          poll: item,
                          onTap: () => showLivePollResultsSheet(
                            context,
                            store: store,
                            pollId: item.id,
                            isAnonymousMode: isAnon,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 20,
                        color: PollivaColors.electricBlue,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Recommended For You',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 146,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recommended.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final rec = recommended[index];
                        return _RecommendedMiniCard(
                          recommended: rec,
                          onTap: () => showLivePollResultsSheet(
                            context,
                            store: store,
                            pollId: rec.poll.id,
                            isAnonymousMode: isAnon,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        'Discover Polls',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ActionChip(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ComparePollsScreen(store: store),
                                ),
                              );
                            },
                            avatar: const Icon(
                              Icons.compare_arrows_rounded,
                              size: 16,
                              color: PollivaColors.electricBlue,
                            ),
                            label: const Text(
                              'Compare',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: PollivaColors.electricBlue,
                              ),
                            ),
                            backgroundColor: PollivaColors.pureWhite,
                            side: const BorderSide(
                              color: PollivaColors.borderViolet,
                            ),
                          ),
                          const SizedBox(width: 6),
                          ActionChip(
                            onPressed: () =>
                                store.setLiveUpdates(!store.liveUpdatesEnabled),
                            avatar: Icon(
                              store.liveUpdatesEnabled
                                  ? Icons.sensors_rounded
                                  : Icons.sensors_off_rounded,
                              size: 16,
                              color: store.liveUpdatesEnabled
                                  ? const Color(0xFF16A34A)
                                  : PollivaColors.mutedSlate,
                            ),
                            label: Text(
                              store.liveUpdatesEnabled ? 'Live ON' : 'Live OFF',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: store.liveUpdatesEnabled
                                    ? const Color(0xFF15803D)
                                    : PollivaColors.mutedSlate,
                              ),
                            ),
                            backgroundColor: store.liveUpdatesEnabled
                                ? const Color(0xFFDCFCE7)
                                : PollivaColors.pureWhite,
                            side: BorderSide(
                              color: store.liveUpdatesEnabled
                                  ? const Color(0xFF86EFAC)
                                  : PollivaColors.borderViolet,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _CategoryFilterRow(
                    selected: store.selectedCategory,
                    selectedCustom: store.selectedCustomCategory,
                    customCategories: store.customCategories,
                    onSelect: store.setCategory,
                    onSelectCustom: store.setCustomCategoryFilter,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          if (polls.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: PollivaColors.softViolet,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.poll_outlined,
                          size: 36,
                          color: PollivaColors.royalPurple,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No matching polls',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Try another category or create your own poll.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: polls.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final poll = polls[index];
                  return PollCard(
                    poll: poll,
                    isAnonymousMode: isAnon,
                    onVote: (optionId) => store.vote(
                      poll.id,
                      optionId,
                      anonymous: isAnon,
                    ),
                    onToggleBookmark: () => store.toggleBookmark(poll.id),
                    onOpenLiveCharts: () => showLivePollResultsSheet(
                      context,
                      store: store,
                      pollId: poll.id,
                      isAnonymousMode: isAnon,
                    ),
                    onOpenDiscussion: () => showPollDiscussionSheet(
                      context,
                      store: store,
                      pollId: poll.id,
                      authStore: authStore,
                    ),
                    onOpenIntegrity: () => showPollIntegritySheet(
                      context,
                      store: store,
                      pollId: poll.id,
                    ),
                    onToggleAnonymous: () =>
                        store.togglePollAnonymous(poll.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PollivaHeader extends StatelessWidget {
  const _PollivaHeader({
    required this.onCreatePoll,
    this.unreadNotifications = 0,
    this.onOpenNotifications,
    this.onOpenVoiceAssistant,
    this.tagline = 'Live community decisions',
    this.newPollLabel = 'New Poll',
  });

  final VoidCallback onCreatePoll;
  final int unreadNotifications;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenVoiceAssistant;
  final String tagline;
  final String newPollLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: PollivaColors.brandGradient,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: PollivaColors.royalPurple.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.equalizer_rounded,
            color: PollivaColors.pureWhite,
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Polliva',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: PollivaColors.mutedSlate,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (onOpenVoiceAssistant != null)
          IconButton(
            onPressed: onOpenVoiceAssistant,
            tooltip: 'Voice Assistant',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(
              Icons.assistant_rounded,
              color: PollivaColors.royalPurple,
              size: 22,
            ),
          ),
        if (onOpenNotifications != null)
          IconButton(
            onPressed: onOpenNotifications,
            tooltip: 'Notifications',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: Badge.count(
              count: unreadNotifications,
              isLabelVisible: unreadNotifications > 0,
              backgroundColor: PollivaColors.electricBlue,
              child: const Icon(
                Icons.notifications_none_rounded,
                color: PollivaColors.inkIndigo,
                size: 22,
              ),
            ),
          ),
        const SizedBox(width: 4),
        FilledButton.icon(
          onPressed: onCreatePoll,
          style: FilledButton.styleFrom(
            backgroundColor: PollivaColors.royalPurple,
            foregroundColor: PollivaColors.pureWhite,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            minimumSize: const Size(0, 36),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 17),
          label: Text(
            newPollLabel == 'New Poll' ? 'New' : newPollLabel,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _LocalDiscoveryBanner extends StatelessWidget {
  const _LocalDiscoveryBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: PollivaColors.pureWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.home_work_outlined,
                color: PollivaColors.electricBlue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Neighbourhood, City & College Polls',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                  Text(
                    'Discover polls in your local community circle',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: PollivaColors.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: PollivaColors.electricBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakLeaderboardPill extends StatelessWidget {
  const _StreakLeaderboardPill({
    required this.levelInfo,
    required this.onTap,
  });

  final AchievementLevelInfo levelInfo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: PollivaColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.local_fire_department_rounded,
              size: 18,
              color: PollivaColors.royalPurple,
            ),
            const SizedBox(width: 6),
            Text(
              '${levelInfo.streakDays}d Streak',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: PollivaColors.royalPurple,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Lvl ${levelInfo.level} ${levelInfo.title} · ${levelInfo.points} pts',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: PollivaColors.inkIndigo,
                ),
              ),
            ),
            const Icon(
              Icons.emoji_events_outlined,
              size: 18,
              color: PollivaColors.electricBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _DecisionBoardBanner extends StatelessWidget {
  const _DecisionBoardBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: PollivaColors.softSurfaceGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: PollivaColors.brandGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.account_balance_outlined,
                color: PollivaColors.pureWhite,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Community Decision Board',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                  Text(
                    'Vote on local problems, facilities, events & ideas',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: PollivaColors.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: PollivaColors.royalPurple,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedMiniCard extends StatelessWidget {
  const _RecommendedMiniCard({
    required this.recommended,
    required this.onTap,
  });

  final RecommendedPoll recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final poll = recommended.poll;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        width: 245,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PollivaColors.pureWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${recommended.matchPercent}% Match',
                    style: const TextStyle(
                      color: PollivaColors.electricBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  poll.categoryLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.royalPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                poll.question,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              recommended.reasons.take(2).join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: PollivaColors.mutedSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingMiniCard extends StatelessWidget {
  const _TrendingMiniCard({
    required this.rank,
    required this.poll,
    required this.onTap,
  });

  final int rank;
  final Poll poll;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        width: 225,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: PollivaColors.softSurfaceGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PollivaColors.borderViolet),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: PollivaColors.brandGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#$rank Trending',
                    style: const TextStyle(
                      color: PollivaColors.pureWhite,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  poll.categoryLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.electricBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                poll.question,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                  height: 1.3,
                ),
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.how_to_vote_rounded,
                  size: 13,
                  color: PollivaColors.royalPurple,
                ),
                const SizedBox(width: 4),
                Text(
                  '${poll.totalVotes} votes',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.royalPurple,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.forum_outlined,
                  size: 13,
                  color: PollivaColors.mutedSlate,
                ),
                const SizedBox(width: 4),
                Text(
                  '${poll.totalCommentCount}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: PollivaColors.mutedSlate,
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

class _AnonymousModeBanner extends StatelessWidget {
  const _AnonymousModeBanner({
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: enabled ? PollivaColors.softViolet : PollivaColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled
              ? PollivaColors.royalPurple
              : PollivaColors.borderViolet,
        ),
      ),
      child: Row(
        children: [
          Icon(
            enabled
                ? Icons.visibility_off_rounded
                : Icons.visibility_outlined,
            size: 20,
            color: enabled
                ? PollivaColors.royalPurple
                : PollivaColors.mutedSlate,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enabled ? 'Anonymous Voting Active' : 'Anonymous Voting',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
                Text(
                  enabled
                      ? 'Your identity is hidden from other users'
                      : 'Vote privately without revealing your profile',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: PollivaColors.mutedSlate,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: enabled,
            activeTrackColor: PollivaColors.royalPurple,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search polls, topics, or creators...',
        hintStyle: const TextStyle(color: PollivaColors.mutedSlate, fontSize: 14),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: PollivaColors.royalPurple,
        ),
        suffixIcon: value.isNotEmpty
            ? IconButton(
                onPressed: () => onChanged(''),
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            : null,
      ),
    );
  }
}

class _FeaturedHeroCard extends StatelessWidget {
  const _FeaturedHeroCard({
    required this.poll,
    required this.onQuickVote,
  });

  final Poll poll;
  final VoidCallback onQuickVote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: PollivaColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: PollivaColors.electricBlue.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: PollivaColors.pureWhite.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 14,
                      color: PollivaColors.pureWhite,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'FEATURED POLL',
                      style: TextStyle(
                        color: PollivaColors.pureWhite,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${poll.totalVotes} votes',
                style: TextStyle(
                  color: PollivaColors.pureWhite.withValues(alpha: 0.88),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            poll.question,
            style: const TextStyle(
              color: PollivaColors.pureWhite,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton(
                onPressed: poll.isClosed ? null : onQuickVote,
                style: FilledButton.styleFrom(
                  backgroundColor: PollivaColors.pureWhite,
                  foregroundColor: PollivaColors.royalPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  poll.isClosed
                      ? 'Voting Closed'
                      : (poll.hasVoted ? 'Voted ✓' : 'Vote Top Choice'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              PollCountdownBadge(
                poll: poll,
                onLightBackground: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterRow extends StatelessWidget {
  const _CategoryFilterRow({
    required this.selected,
    required this.selectedCustom,
    required this.customCategories,
    required this.onSelect,
    required this.onSelectCustom,
  });

  final PollCategory selected;
  final String? selectedCustom;
  final List<String> customCategories;
  final ValueChanged<PollCategory> onSelect;
  final ValueChanged<String> onSelectCustom;

  @override
  Widget build(BuildContext context) {
    final totalCount = PollCategory.values.length + customCategories.length;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: totalCount,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index < PollCategory.values.length) {
            final category = PollCategory.values[index];
            final isSelected = selectedCustom == null && category == selected;
            return ChoiceChip(
              selected: isSelected,
              onSelected: (_) => onSelect(category),
              avatar: Icon(
                category.icon,
                size: 16,
                color: isSelected
                    ? PollivaColors.pureWhite
                    : PollivaColors.royalPurple,
              ),
              label: Text(category.label),
              showCheckmark: false,
              selectedColor: PollivaColors.royalPurple,
              backgroundColor: PollivaColors.pureWhite,
              side: BorderSide(
                color: isSelected
                    ? PollivaColors.royalPurple
                    : PollivaColors.borderViolet,
              ),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? PollivaColors.pureWhite
                    : PollivaColors.inkIndigo,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }

          final customName =
              customCategories[index - PollCategory.values.length];
          final isSelected = selectedCustom == customName;
          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onSelectCustom(customName),
            avatar: Icon(
              Icons.label_outline_rounded,
              size: 16,
              color: isSelected
                  ? PollivaColors.pureWhite
                  : PollivaColors.electricBlue,
            ),
            label: Text(customName),
            showCheckmark: false,
            selectedColor: PollivaColors.electricBlue,
            backgroundColor: PollivaColors.pureWhite,
            side: BorderSide(
              color: isSelected
                  ? PollivaColors.electricBlue
                  : PollivaColors.borderViolet,
            ),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? PollivaColors.pureWhite
                  : PollivaColors.inkIndigo,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }
}
