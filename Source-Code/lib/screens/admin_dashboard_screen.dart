import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/admin_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';

enum _AdminSection {
  activity('Activity'),
  users('Users'),
  reports('Reports'),
  discussions('Discuss'),
  categories('Categories');

  const _AdminSection(this.label);

  final String label;
}

/// Admin Dashboard for managing users, reviewing reported polls,
/// moderating discussions, managing categories, and monitoring app activity.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.adminStore,
    required this.pollStore,
  });

  final AdminStore adminStore;
  final PollStore pollStore;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  _AdminSection _section = _AdminSection.activity;
  final _newCategoryController = TextEditingController();

  @override
  void dispose() {
    _newCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.adminStore, widget.pollStore]),
      builder: (context, _) {
        final polls = widget.pollStore.allPolls;
        final totalVotes =
            polls.fold<int>(0, (sum, p) => sum + p.totalVotes);
        final totalComments =
            polls.fold<int>(0, (sum, p) => sum + p.totalCommentCount);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Admin Dashboard',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _AdminSection.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final sec = _AdminSection.values[index];
                    final selected = _section == sec;
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) => setState(() => _section = sec),
                      label: Text(sec.label),
                      showCheckmark: false,
                      selectedColor: PollivaColors.royalPurple,
                      backgroundColor: PollivaColors.pureWhite,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? PollivaColors.pureWhite
                            : PollivaColors.inkIndigo,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (_section == _AdminSection.activity) ...[
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 92,
                  ),
                  children: [
                    _MetricCard(
                      label: 'Total Polls',
                      value: '${polls.length}',
                      color: PollivaColors.royalPurple,
                    ),
                    _MetricCard(
                      label: 'Total Votes',
                      value: '$totalVotes',
                      color: PollivaColors.electricBlue,
                    ),
                    _MetricCard(
                      label: 'Pending Reports',
                      value: '${widget.adminStore.pendingReportCount}',
                      color: const Color(0xFFD97706),
                    ),
                    _MetricCard(
                      label: 'Comments',
                      value: '$totalComments',
                      color: PollivaColors.vividViolet,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Application Activity Log',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
                const SizedBox(height: 10),
                for (final event in widget.adminStore.activityLog) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.bolt_rounded,
                        color: PollivaColors.royalPurple,
                      ),
                      title: Text(
                        event.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text('${event.detail} · ${event.timeAgo}'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ] else if (_section == _AdminSection.users) ...[
                for (final user in widget.adminStore.users) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: user.isSuspended
                                ? PollivaColors.mutedSlate
                                : PollivaColors.royalPurple,
                            foregroundColor: PollivaColors.pureWhite,
                            child: Text(user.name[0]),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${user.name} (${user.role})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: PollivaColors.inkIndigo,
                                  ),
                                ),
                                Text(
                                  '${user.handle} · Trust ${user.trustScore}% · ${user.isSuspended ? 'Suspended' : 'Active'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: PollivaColors.mutedSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                widget.adminStore.toggleModeratorRole(user.id),
                            child: Text(
                              user.role == 'Moderator' ? 'Demote' : 'Mod',
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                widget.adminStore.toggleUserSuspension(user.id),
                            child: Text(
                              user.isSuspended ? 'Restore' : 'Suspend',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ] else if (_section == _AdminSection.reports) ...[
                for (final report in widget.adminStore.reports) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${report.reportCount} reports · ${report.status}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: PollivaColors.electricBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            report.question,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Reason: ${report.reason}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: PollivaColors.mutedSlate,
                            ),
                          ),
                          if (report.status == 'Pending') ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                OutlinedButton(
                                  onPressed: () => widget.adminStore
                                      .approveReport(report.id),
                                  child: const Text('Approve'),
                                ),
                                const SizedBox(width: 10),
                                FilledButton(
                                  onPressed: () {
                                    widget.pollStore.removePoll(report.pollId);
                                    widget.adminStore
                                        .markReportRemoved(report.id);
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFB91C1C),
                                  ),
                                  child: const Text('Remove Poll'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ] else if (_section == _AdminSection.discussions) ...[
                for (final poll in polls)
                  for (final comment in poll.comments) ...[
                    Card(
                      child: ListTile(
                        title: Text(
                          '${comment.authorName} (${comment.authorHandle})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        subtitle: Text(
                          '${comment.text}\nOn: ${poll.question}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFB91C1C),
                          ),
                          onPressed: () {
                            widget.pollStore.removeComment(
                              pollId: poll.id,
                              commentId: comment.id,
                            );
                            widget.adminStore.logEvent(
                              'Comment Moderated',
                              'Removed comment by ${comment.authorHandle}.',
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newCategoryController,
                        decoration: const InputDecoration(
                          hintText: 'Add new category...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final name = _newCategoryController.text.trim();
                        if (name.isEmpty) return;
                        widget.pollStore.addCustomCategory(name);
                        widget.adminStore.logEvent(
                          'Category Added',
                          'Added category "$name".',
                        );
                        _newCategoryController.clear();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: PollivaColors.royalPurple,
                      ),
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final cat in PollCategory.values
                        .where((c) => c != PollCategory.all))
                      Chip(label: Text(cat.label)),
                    for (final custom in widget.pollStore.customCategories)
                      Chip(
                        label: Text(custom),
                        onDeleted: () {
                          widget.pollStore.removeCustomCategory(custom);
                          widget.adminStore.logEvent(
                            'Category Removed',
                            'Removed "$custom".',
                          );
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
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
