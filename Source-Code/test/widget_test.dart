import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/auth_store.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/leaderboard_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva Leaderboard displays levels, daily streaks, points, and rankings',
      (tester) async {
    final pollStore = PollStore();
    final authStore = AuthStore();

    await authStore.signInWithGoogle(
      name: 'Dharshini',
      email: 'dharshini@polliva.app',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LeaderboardScreen(
          store: pollStore,
          authStore: authStore,
        ),
      ),
    );

    expect(find.text('Community Leaderboard'), findsOneWidget);
    expect(find.text('1-Day Streak'), findsOneWidget);
    expect(find.text('Top Contributors'), findsOneWidget);
    expect(find.text('Dharshini (You)'), findsOneWidget);

    await tester.tap(find.text('+ Check-in Streak'));
    await tester.pumpAndSettle();

    expect(find.text('2-Day Streak'), findsOneWidget);
  });
}
