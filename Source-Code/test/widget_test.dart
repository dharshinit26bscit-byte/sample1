import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/notification_store.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/notifications_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva NotificationsScreen displays all 5 alert types and supports preferences',
      (tester) async {
    final notificationStore = NotificationStore();
    final pollStore = PollStore();

    expect(notificationStore.unreadCount, 4);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: NotificationsScreen(
          notificationStore: notificationStore,
          pollStore: pollStore,
        ),
      ),
    );

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('New Polls'), findsOneWidget);
    expect(find.text('Deadlines'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Poll Results'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(notificationStore.unreadCount, 0);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Notification Preferences'), findsOneWidget);
  });
}
