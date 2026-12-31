import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/admin_store.dart';
import '../providers/auth_store.dart';
import '../providers/decision_board_store.dart';
import '../providers/poll_store.dart';
import '../providers/settings_store.dart';
import '../services/gamification_service.dart';
import '../services/trust_score_service.dart';
import '../theme/app_theme.dart';
import '../widgets/poll_card.dart';
import '../widgets/poll_discussion_sheet.dart';
import 'admin_dashboard_screen.dart';
import 'leaderboard_screen.dart';

enum _HistoryFilter { voted, created, saved }

/// Full user profile screen with avatar, username, interests,
/// community participation score, achievements, and voting history.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    required this.authStore,
    this.boardStore,
    this.settingsStore,
    this.adminStore,
    this.onOpenVoiceAssistant,
  });

  final PollStore store;
  final AuthStore authStore;
  final DecisionBoardStore? boardStore;
  final SettingsStore? settingsStore;
  final AdminStore? adminStore;
  final VoidCallback? onOpenVoiceAssistant;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  _HistoryFilter _historyFilter = _HistoryFilter.voted;

  static const List<String> _availableInterests = [
    'Tech',
    'Design',
    'Campus',
    'Product',
    'Lifestyle',
    'AI & Data',
    'Sustainability',
    'Gaming',
  ];

  static const List<String> _favoriteCategoryOptions = [
    'Tech',
    'Design',
    'Campus',
    'Product',
    'Lifestyle',
  ];

  static const List<String> _regionOptions = [
    'India',
    'USA',
    'UK',
    'Japan',
    'Global',
  ];

  static const List<_AvatarPreset> _avatarPresets = [
    _AvatarPreset(
      icon: null,
      colors: [PollivaColors.royalPurple, PollivaColors.electricBlue],
    ),
    _AvatarPreset(
      icon: Icons.auto_awesome_rounded,
      colors: [PollivaColors.vividViolet, PollivaColors.skyBlue],
    ),
    _AvatarPreset(
      icon: Icons.bolt_rounded,
      colors: [PollivaColors.deepViolet, PollivaColors.royalPurple],
    ),
    _AvatarPreset(
      icon: Icons.rocket_launch_rounded,
      colors: [PollivaColors.electricBlue, PollivaColors.vividViolet],
    ),
    _AvatarPreset(
      icon: Icons.palette_rounded,
      colors: [PollivaColors.royalPurple, Color(0xFF9333EA)],
    ),
    _AvatarPreset(
      icon: Icons.psychology_rounded,
      colors: [Color(0xFF4F46E5), PollivaColors.electricBlue],
    ),
  ];

  Future<void> _openEditProfile(PollivaUser user) async {
    final nameController = TextEditingController(text: user.name);
    final usernameController =
        TextEditingController(text: user.handle.replaceFirst('@', ''));
    final bioController = TextEditingController(text: user.bio);
    var selectedAvatar = user.avatarIndex.clamp(0, _avatarPresets.length - 1);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Choose Profile Picture',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_avatarPresets.length, (index) {
                        final isSelected = selectedAvatar == index;
                        return GestureDetector(
                          onTap: () =>
                              setSheetState(() => selectedAvatar = index),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? PollivaColors.royalPurple
                                    : Colors.transparent,
                                width: 2.2,
                              ),
                            ),
                            child: _ProfileAvatar(
                              name: nameController.text,
                              avatarIndex: index,
                              radius: 22,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Display Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixText: '@',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bioController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Bio',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 18),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: PollivaColors.brandGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: PollivaColors.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Save Profile',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true) {
      await widget.authStore.updateProfile(
        name: nameController.text,
        username: usernameController.text,
        bio: bioController.text,
        avatarIndex: selectedAvatar,
      );
    }

    nameController.dispose();
    usernameController.dispose();
    bioController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = widget.authStore.currentUser;
    if (user == null) return const SizedBox.shrink();

    final voted = widget.store.votedPolls;
    final created = widget.store.createdPolls;
    final saved = widget.store.bookmarkedPolls;

    // Live community participation score calculation
    final score =
        25 + (voted.length * 15) + (created.length * 40) + (saved.length * 10);
    final tierInfo = _tierForScore(score);
    final trustReport = TrustScoreService.evaluate(
      user: user,
      allPolls: widget.store.allPolls,
      decisions: widget.boardStore?.filteredDecisions ?? const [],
    );
    final levelInfo = GamificationService.computeLevel(
      user: user,
      allPolls: widget.store.allPolls,
    );

    final achievements = <_Achievement>[
      _Achievement(
        title: 'Verified Member',
        subtitle: 'Authenticated via ${user.provider.toUpperCase()}',
        icon: Icons.verified_rounded,
        unlocked: user.isVerified,
      ),
      _Achievement(
        title: 'First Voice',
        subtitle: 'Cast your first poll vote',
        icon: Icons.how_to_vote_rounded,
        unlocked: voted.isNotEmpty,
      ),
      _Achievement(
        title: 'Active Voter',
        subtitle: 'Vote in 3 or more polls',
        icon: Icons.trending_up_rounded,
        unlocked: voted.length >= 3,
      ),
      _Achievement(
        title: 'Poll Creator',
        subtitle: 'Publish a community poll',
        icon: Icons.campaign_rounded,
        unlocked: created.isNotEmpty,
      ),
      _Achievement(
        title: 'Curator',
        subtitle: 'Bookmark 2+ polls',
        icon: Icons.bookmark_added_rounded,
        unlocked: saved.length >= 2,
      ),
      _Achievement(
        title: 'Community Catalyst',
        subtitle: 'Reach 100 participation pts',
        icon: Icons.workspace_premium_rounded,
        unlocked: score >= 100,
      ),
    ];

    final List<Poll> historyPolls = switch (_historyFilter) {
      _HistoryFilter.voted => voted,
      _HistoryFilter.created => created,
      _HistoryFilter.saved => saved,
    };

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        children: [
          Row(
            children: [
              Text(
                'Profile',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _openEditProfile(user),
                tooltip: 'Edit Profile',
                icon: const Icon(
                  Icons.edit_outlined,
                  color: PollivaColors.royalPurple,
                ),
              ),
              TextButton.icon(
                onPressed: widget.authStore.signOut,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Sign out'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _openEditProfile(user),
                    child: Stack(
                      children: [
                        _ProfileAvatar(
                          name: user.name,
                          avatarIndex: user.avatarIndex,
                          radius: 34,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: PollivaColors.pureWhite,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: PollivaColors.borderViolet,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 13,
                              color: PollivaColors.royalPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                user.name,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: PollivaColors.inkIndigo,
                                ),
                              ),
                            ),
                            if (user.isVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified_rounded,
                                size: 18,
                                color: PollivaColors.electricBlue,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          user.handle,
                          style: textTheme.bodyMedium?.copyWith(
                            color: PollivaColors.royalPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.bio,
                          style: textTheme.bodySmall?.copyWith(
                            color: PollivaColors.mutedSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: PollivaColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: PollivaColors.royalPurple.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_graph_rounded,
                      color: PollivaColors.pureWhite,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'COMMUNITY PARTICIPATION SCORE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: PollivaColors.pureWhite,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: PollivaColors.pureWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tierInfo.tierName,
                        style: const TextStyle(
                          color: PollivaColors.pureWhite,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$score',
                      style: const TextStyle(
                        color: PollivaColors.pureWhite,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'pts',
                        style: TextStyle(
                          color: PollivaColors.pureWhite.withValues(alpha: 0.85),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${voted.length} votes · ${created.length} created · ${saved.length} saved',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: PollivaColors.pureWhite.withValues(alpha: 0.88),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: tierInfo.progress,
                    minHeight: 7,
                    backgroundColor:
                        PollivaColors.pureWhite.withValues(alpha: 0.22),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      PollivaColors.pureWhite,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tierInfo.nextTierHint,
                  style: TextStyle(
                    color: PollivaColors.pureWhite.withValues(alpha: 0.82),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _CommunityTrustCard(report: trustReport),
          const SizedBox(height: 16),
          if (widget.settingsStore != null) ...[
            _SettingsAccessibilityCard(
              settingsStore: widget.settingsStore!,
              onOpenVoiceAssistant: widget.onOpenVoiceAssistant,
            ),
            const SizedBox(height: 16),
          ],
          if (widget.adminStore != null) ...[
            Card(
              child: ListTile(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdminDashboardScreen(
                        adminStore: widget.adminStore!,
                        pollStore: widget.store,
                      ),
                    ),
                  );
                },
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: PollivaColors.softViolet,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: PollivaColors.royalPurple,
                  ),
                ),
                title: const Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
                subtitle: Text(
                  '${widget.adminStore!.pendingReportCount} pending reports · Manage users & categories',
                  style: const TextStyle(
                    fontSize: 12,
                    color: PollivaColors.mutedSlate,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: PollivaColors.royalPurple,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: ListTile(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LeaderboardScreen(
                      store: widget.store,
                      authStore: widget.authStore,
                    ),
                  ),
                );
              },
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: PollivaColors.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: PollivaColors.pureWhite,
                ),
              ),
              title: Text(
                'Level ${levelInfo.level} · ${levelInfo.title}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              subtitle: Text(
                '${levelInfo.points} pts · ${levelInfo.streakDays}-day streak · View Leaderboard',
                style: const TextStyle(
                  fontSize: 12,
                  color: PollivaColors.royalPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: PollivaColors.royalPurple,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.settingsStore != null) ...[
            _SettingsAccessibilityCard(
              settingsStore: widget.settingsStore!,
              onOpenVoiceAssistant: widget.onOpenVoiceAssistant,
            ),
            const SizedBox(height: 16),
          ],
          if (widget.adminStore != null) ...[
            Card(
              child: ListTile(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdminDashboardScreen(
                        adminStore: widget.adminStore!,
                        pollStore: widget.store,
                      ),
                    ),
                  );
                },
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: PollivaColors.softViolet,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: PollivaColors.royalPurple,
                  ),
                ),
                title: const Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
                subtitle: Text(
                  '${widget.adminStore!.pendingReportCount} pending reports · Manage users & categories',
                  style: const TextStyle(
                    fontSize: 12,
                    color: PollivaColors.mutedSlate,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: PollivaColors.royalPurple,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: SwitchListTile.adaptive(
              secondary: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: PollivaColors.softViolet,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.visibility_off_rounded,
                  color: PollivaColors.royalPurple,
                ),
              ),
              title: const Text(
                'Anonymous Voting Mode',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              subtitle: const Text(
                'Hide your identity when participating in polls',
                style: TextStyle(
                  fontSize: 12,
                  color: PollivaColors.mutedSlate,
                ),
              ),
              value: widget.authStore.anonymousMode,
              activeTrackColor: PollivaColors.royalPurple,
              onChanged: widget.authStore.setAnonymousMode,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Interests',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableInterests.map((interest) {
              final selected = user.interests.contains(interest);
              return FilterChip(
                selected: selected,
                onSelected: (_) => widget.authStore.toggleInterest(interest),
                label: Text(interest),
                selectedColor: PollivaColors.royalPurple,
                backgroundColor: PollivaColors.pureWhite,
                checkmarkColor: PollivaColors.pureWhite,
                side: BorderSide(
                  color: selected
                      ? PollivaColors.royalPurple
                      : PollivaColors.borderViolet,
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? PollivaColors.pureWhite
                      : PollivaColors.inkIndigo,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Favourite Categories',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _favoriteCategoryOptions.map((cat) {
              final selected = user.favoriteCategories.contains(cat);
              return FilterChip(
                selected: selected,
                onSelected: (_) =>
                    widget.authStore.toggleFavoriteCategory(cat),
                label: Text(cat),
                selectedColor: PollivaColors.electricBlue,
                backgroundColor: PollivaColors.pureWhite,
                checkmarkColor: PollivaColors.pureWhite,
                side: BorderSide(
                  color: selected
                      ? PollivaColors.electricBlue
                      : PollivaColors.borderViolet,
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? PollivaColors.pureWhite
                      : PollivaColors.inkIndigo,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Location Preference',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _regionOptions.map((region) {
              final selected = user.preferredRegion == region;
              return ChoiceChip(
                selected: selected,
                onSelected: (_) =>
                    widget.authStore.setPreferredRegion(region),
                label: Text(region),
                showCheckmark: false,
                selectedColor: PollivaColors.royalPurple,
                backgroundColor: PollivaColors.pureWhite,
                side: BorderSide(
                  color: selected
                      ? PollivaColors.royalPurple
                      : PollivaColors.borderViolet,
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? PollivaColors.pureWhite
                      : PollivaColors.inkIndigo,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Text(
            'Achievements',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: achievements.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 120,
            ),
            itemBuilder: (context, index) {
              final item = achievements[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: item.unlocked
                      ? PollivaColors.softSurfaceGradient
                      : null,
                  color: item.unlocked ? null : PollivaColors.pureWhite,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: item.unlocked
                        ? PollivaColors.royalPurple.withValues(alpha: 0.4)
                        : PollivaColors.borderViolet,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: item.unlocked
                                ? PollivaColors.royalPurple
                                : PollivaColors.mistViolet,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            item.icon,
                            size: 18,
                            color: item.unlocked
                                ? PollivaColors.pureWhite
                                : PollivaColors.mutedSlate,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          item.unlocked
                              ? Icons.check_circle_rounded
                              : Icons.lock_outline_rounded,
                          size: 16,
                          color: item.unlocked
                              ? PollivaColors.electricBlue
                              : PollivaColors.mutedSlate,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: item.unlocked
                            ? PollivaColors.inkIndigo
                            : PollivaColors.mutedSlate,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: PollivaColors.mutedSlate,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Text(
            'Voting History',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          const SizedBox(height: 10),
          SegmentedButton<_HistoryFilter>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: _HistoryFilter.voted,
                label: Text(
                  'Voted',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(fontSize: 12.5),
                ),
                icon: Icon(Icons.how_to_vote_outlined, size: 17),
              ),
              ButtonSegment(
                value: _HistoryFilter.created,
                label: Text(
                  'Created',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(fontSize: 12.5),
                ),
                icon: Icon(Icons.edit_note_rounded, size: 17),
              ),
              ButtonSegment(
                value: _HistoryFilter.saved,
                label: Text(
                  'Saved',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(fontSize: 12.5),
                ),
                icon: Icon(Icons.bookmark_border_rounded, size: 17),
              ),
            ],
            selected: {_historyFilter},
            onSelectionChanged: (selection) {
              setState(() => _historyFilter = selection.first);
            },
          ),
          const SizedBox(height: 14),
          if (historyPolls.isEmpty)
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                child: Column(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 32,
                      color: PollivaColors.royalPurple,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No ${_historyFilter.name} polls yet',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Participate in polls to build your history and earn points.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: PollivaColors.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final poll in historyPolls) ...[
              PollCard(
                poll: poll,
                isAnonymousMode: widget.authStore.anonymousMode,
                onVote: (optionId) => widget.store.vote(
                  poll.id,
                  optionId,
                  anonymous: widget.authStore.anonymousMode,
                ),
                onToggleBookmark: () => widget.store.toggleBookmark(poll.id),
                onOpenDiscussion: () => showPollDiscussionSheet(
                  context,
                  store: widget.store,
                  pollId: poll.id,
                  authStore: widget.authStore,
                ),
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }

  _TierInfo _tierForScore(int score) {
    if (score < 75) {
      return _TierInfo(
        tierName: 'Rising Voice',
        progress: (score / 75).clamp(0.0, 1.0),
        nextTierHint: '${75 - score} pts to Trendsetter',
      );
    }
    if (score < 150) {
      return _TierInfo(
        tierName: 'Trendsetter',
        progress: ((score - 75) / 75).clamp(0.0, 1.0),
        nextTierHint: '${150 - score} pts to Community Catalyst',
      );
    }
    return const _TierInfo(
      tierName: 'Community Catalyst',
      progress: 1.0,
      nextTierHint: 'Top community tier unlocked!',
    );
  }
}

class _SettingsAccessibilityCard extends StatelessWidget {
  const _SettingsAccessibilityCard({
    required this.settingsStore,
    this.onOpenVoiceAssistant,
  });

  final SettingsStore settingsStore;
  final VoidCallback? onOpenVoiceAssistant;

  @override
  Widget build(BuildContext context) {
    final strings = settingsStore.strings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  strings.appearanceAndAccessibility,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
                const Spacer(),
                if (onOpenVoiceAssistant != null)
                  IconButton(
                    onPressed: onOpenVoiceAssistant,
                    tooltip: 'Voice Assistant',
                    icon: const Icon(
                      Icons.assistant_rounded,
                      color: PollivaColors.royalPurple,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('Auto'),
                  icon: Icon(Icons.brightness_auto_outlined),
                ),
              ],
              selected: {settingsStore.themeMode},
              onSelectionChanged: (s) => settingsStore.setThemeMode(s.first),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text(
                  'Font Size',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
                const Spacer(),
                Text(
                  '${settingsStore.fontScale.toStringAsFixed(2)}x',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.royalPurple,
                  ),
                ),
              ],
            ),
            Slider(
              value: settingsStore.fontScale,
              min: 0.85,
              max: 1.30,
              divisions: 9,
              activeColor: PollivaColors.royalPurple,
              onChanged: settingsStore.setFontScale,
            ),
            const SizedBox(height: 8),
            const Text(
              'Language',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: AppLanguage.values.map((lang) {
                final selected = settingsStore.language == lang;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => settingsStore.setLanguage(lang),
                  label: Text(lang.displayName),
                  showCheckmark: false,
                  selectedColor: PollivaColors.electricBlue,
                  backgroundColor: PollivaColors.mistViolet,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? PollivaColors.pureWhite
                        : PollivaColors.inkIndigo,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityTrustCard extends StatelessWidget {
  const _CommunityTrustCard({required this.report});

  final TrustScoreReport report;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: PollivaColors.softViolet,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    size: 20,
                    color: PollivaColors.royalPurple,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Community Trust Score',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      Text(
                        'Rewards genuine participation, respectful discussion & help',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: PollivaColors.brandGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${report.totalScore}/100',
                    style: const TextStyle(
                      color: PollivaColors.pureWhite,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _TrustPillarRow(
              label: 'Genuine Participation',
              score: report.participationScore,
              maxScore: 40,
              color: PollivaColors.royalPurple,
            ),
            const SizedBox(height: 10),
            _TrustPillarRow(
              label: 'Respectful Discussion',
              score: report.discussionScore,
              maxScore: 30,
              color: PollivaColors.electricBlue,
            ),
            const SizedBox(height: 10),
            _TrustPillarRow(
              label: 'Helpful Contributions',
              score: report.helpfulnessScore,
              maxScore: 30,
              color: PollivaColors.vividViolet,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    report.trustTier,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.electricBlue,
                    ),
                  ),
                ),
                for (final perk in report.perks)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: PollivaColors.mistViolet,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      perk,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: PollivaColors.royalPurple,
                      ),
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

class _TrustPillarRow extends StatelessWidget {
  const _TrustPillarRow({
    required this.label,
    required this.score,
    required this.maxScore,
    required this.color,
  });

  final String label;
  final int score;
  final int maxScore;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const Spacer(),
            Text(
              '$score / $maxScore',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (score / maxScore).clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: PollivaColors.softViolet,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.name,
    required this.avatarIndex,
    required this.radius,
  });

  final String name;
  final int avatarIndex;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final preset = _ProfileScreenState._avatarPresets[
        avatarIndex.clamp(0, _ProfileScreenState._avatarPresets.length - 1)];
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'P';

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: preset.colors,
        ),
      ),
      alignment: Alignment.center,
      child: preset.icon != null
          ? Icon(
              preset.icon,
              color: PollivaColors.pureWhite,
              size: radius * 0.95,
            )
          : Text(
              initial,
              style: TextStyle(
                color: PollivaColors.pureWhite,
                fontSize: radius * 0.85,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _AvatarPreset {
  const _AvatarPreset({required this.icon, required this.colors});

  final IconData? icon;
  final List<Color> colors;
}

class _Achievement {
  const _Achievement({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.unlocked,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool unlocked;
}

class _TierInfo {
  const _TierInfo({
    required this.tierName,
    required this.progress,
    required this.nextTierHint,
  });

  final String tierName;
  final double progress;
  final String nextTierHint;
}
