import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import '../widgets/poll_card.dart';

enum _ActivityFilter { voted, created, saved }

/// Screen displaying the user's voting history, created polls, and saved polls.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  final PollStore store;
  final AuthStore? authStore;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  _ActivityFilter _filter = _ActivityFilter.voted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final voted = widget.store.votedPolls;
    final created = widget.store.createdPolls;
    final saved = widget.store.bookmarkedPolls;

    final List<Poll> displayed = switch (_filter) {
      _ActivityFilter.voted => voted,
      _ActivityFilter.created => created,
      _ActivityFilter.saved => saved,
    };

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            'Your Activity',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: PollivaColors.inkIndigo,
            ),
          ),
          if (widget.authStore?.currentUser != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        gradient: PollivaColors.brandGradient,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.authStore!.currentUser!.name.isNotEmpty
                            ? widget.authStore!.currentUser!.name[0]
                                .toUpperCase()
                            : 'P',
                        style: const TextStyle(
                          color: PollivaColors.pureWhite,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.authStore!.currentUser!.name,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                          Text(
                            widget.authStore!.currentUser!.email.isNotEmpty
                                ? widget.authStore!.currentUser!.email
                                : widget.authStore!.currentUser!.phone,
                            style: textTheme.bodySmall?.copyWith(
                              color: PollivaColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: widget.authStore!.signOut,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: PollivaColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: PollivaColors.royalPurple.withValues(alpha: 0.24),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(label: 'Voted', count: voted.length),
                _StatDivider(),
                _StatItem(label: 'Created', count: created.length),
                _StatDivider(),
                _StatItem(label: 'Saved', count: saved.length),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SegmentedButton<_ActivityFilter>(
            segments: const [
              ButtonSegment(
                value: _ActivityFilter.voted,
                label: Text('Voted'),
                icon: Icon(Icons.how_to_vote_outlined),
              ),
              ButtonSegment(
                value: _ActivityFilter.created,
                label: Text('Created'),
                icon: Icon(Icons.edit_note_rounded),
              ),
              ButtonSegment(
                value: _ActivityFilter.saved,
                label: Text('Saved'),
                icon: Icon(Icons.bookmark_border_rounded),
              ),
            ],
            selected: {_filter},
            onSelectionChanged: (selection) {
              setState(() => _filter = selection.first);
            },
          ),
          const SizedBox(height: 18),
          if (displayed.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: PollivaColors.softViolet,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.inbox_outlined,
                        size: 30,
                        color: PollivaColors.royalPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nothing here yet',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Vote, create, or bookmark polls to track them here.',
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
            for (final poll in displayed) ...[
              PollCard(
                poll: poll,
                onVote: (optionId) => widget.store.vote(poll.id, optionId),
                onToggleBookmark: () => widget.store.toggleBookmark(poll.id),
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: const TextStyle(
            color: PollivaColors.pureWhite,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: PollivaColors.pureWhite.withValues(alpha: 0.85),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: PollivaColors.pureWhite.withValues(alpha: 0.25),
    );
  }
}
