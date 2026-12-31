import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import '../widgets/live_poll_chart.dart';
import '../widgets/poll_card.dart';
import '../widgets/poll_discussion_sheet.dart';

/// Discover polls related to your neighbourhood, city, college, or local community.
class LocalDiscoveryScreen extends StatefulWidget {
  const LocalDiscoveryScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  final PollStore store;
  final AuthStore? authStore;

  @override
  State<LocalDiscoveryScreen> createState() => _LocalDiscoveryScreenState();
}

class _LocalDiscoveryScreenState extends State<LocalDiscoveryScreen> {
  CommunityScope _scope = CommunityScope.all;
  String _areaQuery = '';

  @override
  Widget build(BuildContext context) {
    final scopes = CommunityScope.values
        .where((s) => s != CommunityScope.all)
        .toList();

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final query = _areaQuery.trim().toLowerCase();
        final polls = widget.store.pollsForScope(_scope).where((poll) {
          if (query.isEmpty) return true;
          final place = poll.location?.placeName.toLowerCase() ?? '';
          final region = poll.location?.region.toLowerCase() ?? '';
          return place.contains(query) ||
              region.contains(query) ||
              poll.question.toLowerCase().contains(query) ||
              poll.communityScope.label.toLowerCase().contains(query);
        }).toList();

        final isAnon = widget.authStore?.anonymousMode ?? false;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Local & Community Polls',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              TextField(
                onChanged: (v) => setState(() => _areaQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Filter by neighbourhood, city, or college...',
                  prefixIcon: Icon(
                    Icons.location_searching_rounded,
                    color: PollivaColors.royalPurple,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: scopes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.9,
                ),
                itemBuilder: (context, index) {
                  final scope = scopes[index];
                  final selected = _scope == scope;
                  final count = widget.store.pollsForScope(scope).length;

                  return InkWell(
                    onTap: () => setState(() {
                      _scope = selected ? CommunityScope.all : scope;
                    }),
                    borderRadius: BorderRadius.circular(18),
                    child: Ink(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? PollivaColors.brandGradient
                            : PollivaColors.softSurfaceGradient,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? PollivaColors.royalPurple
                              : PollivaColors.borderViolet,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            scope.icon,
                            color: selected
                                ? PollivaColors.pureWhite
                                : PollivaColors.royalPurple,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  scope.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? PollivaColors.pureWhite
                                        : PollivaColors.inkIndigo,
                                  ),
                                ),
                                Text(
                                  '$count ${count == 1 ? 'poll' : 'polls'}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: selected
                                        ? PollivaColors.pureWhite
                                            .withValues(alpha: 0.85)
                                        : PollivaColors.mutedSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              Text(
                _scope == CommunityScope.all
                    ? 'All Local Polls (${polls.length})'
                    : '${_scope.label} Polls (${polls.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const SizedBox(height: 12),
              for (final poll in polls) ...[
                PollCard(
                  poll: poll,
                  isAnonymousMode: isAnon,
                  onVote: (optId) => widget.store.vote(
                    poll.id,
                    optId,
                    anonymous: isAnon,
                  ),
                  onToggleBookmark: () => widget.store.toggleBookmark(poll.id),
                  onOpenLiveCharts: () => showLivePollResultsSheet(
                    context,
                    store: widget.store,
                    pollId: poll.id,
                    isAnonymousMode: isAnon,
                  ),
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
      },
    );
  }
}
