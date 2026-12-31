import 'package:flutter/material.dart';

import '../providers/notification_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';
import '../widgets/live_poll_chart.dart';

/// Notifications center for new polls, voting deadlines, trending discussions,
/// poll results, and community updates.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.notificationStore,
    this.pollStore,
  });

  final NotificationStore notificationStore;
  final PollStore? pollStore;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _selectedType;

  Future<void> _openPreferences() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: widget.notificationStore,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notification Preferences',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final type in NotificationType.values)
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(type.icon, color: type.color),
                      title: Text(
                        type.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      value: widget.notificationStore.isTypeEnabled(type),
                      activeTrackColor: PollivaColors.royalPurple,
                      onChanged: (val) =>
                          widget.notificationStore.setTypeEnabled(type, val),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.notificationStore,
      builder: (context, _) {
        final all = widget.notificationStore.all;
        final filtered = _selectedType == null
            ? all
            : all.where((n) => n.type == _selectedType).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Notifications',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                onPressed: _openPreferences,
                tooltip: 'Notification settings',
                icon: const Icon(
                  Icons.tune_rounded,
                  color: PollivaColors.royalPurple,
                ),
              ),
              TextButton(
                onPressed: widget.notificationStore.markAllAsRead,
                child: const Text('Mark all read'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ChoiceChip(
                      selected: _selectedType == null,
                      onSelected: (_) => setState(() => _selectedType = null),
                      label: const Text('All'),
                      showCheckmark: false,
                      selectedColor: PollivaColors.royalPurple,
                      backgroundColor: PollivaColors.pureWhite,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _selectedType == null
                            ? PollivaColors.pureWhite
                            : PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (final type in NotificationType.values) ...[
                      ChoiceChip(
                        selected: _selectedType == type,
                        onSelected: (_) =>
                            setState(() => _selectedType = type),
                        label: Text(type.label),
                        showCheckmark: false,
                        selectedColor: PollivaColors.royalPurple,
                        backgroundColor: PollivaColors.pureWhite,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _selectedType == type
                              ? PollivaColors.pureWhite
                              : PollivaColors.inkIndigo,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final item in filtered) ...[
                Card(
                  color: item.isRead
                      ? PollivaColors.pureWhite
                      : PollivaColors.mistViolet,
                  child: ListTile(
                    onTap: () {
                      widget.notificationStore.markAsRead(item.id);
                      if (item.pollId != null && widget.pollStore != null) {
                        showLivePollResultsSheet(
                          context,
                          store: widget.pollStore!,
                          pollId: item.pollId!,
                        );
                      }
                    },
                    contentPadding: const EdgeInsets.all(14),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: item.type.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.type.icon, color: item.type.color),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: PollivaColors.inkIndigo,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: PollivaColors.electricBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${item.body}\n${item.type.label} · ${item.timeAgo}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: PollivaColors.mutedSlate,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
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
