import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Five notification categories in Polliva.
enum NotificationType {
  newPoll('New Polls', Icons.poll_outlined, PollivaColors.royalPurple),
  deadline('Deadlines', Icons.timer_outlined, PollivaColors.electricBlue),
  trendingDiscussion(
    'Trending',
    Icons.forum_outlined,
    PollivaColors.vividViolet,
  ),
  pollResults(
    'Poll Results',
    Icons.pie_chart_outline_rounded,
    PollivaColors.royalPurple,
  ),
  communityUpdate(
    'Community',
    Icons.campaign_outlined,
    PollivaColors.electricBlue,
  );

  const NotificationType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class PollivaNotification {
  const PollivaNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timeAgo,
    this.isRead = false,
    this.pollId,
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final String timeAgo;
  final bool isRead;
  final String? pollId;

  PollivaNotification copyWith({bool? isRead}) {
    return PollivaNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
      pollId: pollId,
    );
  }
}

/// Manages in-app notifications and category preferences for Polliva.
class NotificationStore extends ChangeNotifier {
  NotificationStore() : _items = _initialNotifications();

  final List<PollivaNotification> _items;
  final Map<NotificationType, bool> _enabledTypes = {
    for (final t in NotificationType.values) t: true,
  };

  List<PollivaNotification> get all => List.unmodifiable(_items);

  int get unreadCount => _items.where((n) => !n.isRead).length;

  bool isTypeEnabled(NotificationType type) => _enabledTypes[type] ?? true;

  void setTypeEnabled(NotificationType type, bool enabled) {
    _enabledTypes[type] = enabled;
    notifyListeners();
  }

  void sendNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? pollId,
  }) {
    if (!isTypeEnabled(type)) return;
    final item = PollivaNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      timeAgo: 'Just now',
      pollId: pollId,
    );
    _items.insert(0, item);
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((n) => n.id == id);
    if (index == -1 || _items[index].isRead) return;
    _items[index] = _items[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllAsRead() {
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }

  static List<PollivaNotification> _initialNotifications() => [
        const PollivaNotification(
          id: 'n1',
          title: 'New Poll Published',
          body: 'Aarav Mehta posted "Which UI theme feels cleanest for mobile productivity apps?"',
          type: NotificationType.newPoll,
          timeAgo: '5m ago',
          pollId: 'p1',
        ),
        const PollivaNotification(
          id: 'n2',
          title: 'Voting Deadline Approaching',
          body: '"Best time slot for Friday design & code sprint?" closes in less than 6 hours.',
          type: NotificationType.deadline,
          timeAgo: '22m ago',
          pollId: 'p3',
        ),
        const PollivaNotification(
          id: 'n3',
          title: 'Trending Discussion',
          body: 'Maya Lin & Rohan S are discussing "Violet & Crisp White" in live results.',
          type: NotificationType.trendingDiscussion,
          timeAgo: '35m ago',
          pollId: 'p1',
        ),
        const PollivaNotification(
          id: 'n4',
          title: 'Poll Results Update',
          body: '"Which feature should Polliva ship next?" crossed 680+ total votes.',
          type: NotificationType.pollResults,
          timeAgo: '1h ago',
          pollId: 'p4',
          isRead: true,
        ),
        const PollivaNotification(
          id: 'n5',
          title: 'Community Decision Update',
          body: 'North Gate streetlight proposal reached 148 support votes on the Decision Board.',
          type: NotificationType.communityUpdate,
          timeAgo: '2h ago',
        ),
      ];
}
