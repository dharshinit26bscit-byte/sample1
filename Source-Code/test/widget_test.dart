import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/admin_store.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/admin_dashboard_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva AdminDashboardScreen manages users, reports, discussions, categories, and activity',
      (tester) async {
    final adminStore = AdminStore();
    final pollStore = PollStore();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AdminDashboardScreen(
          adminStore: adminStore,
          pollStore: pollStore,
        ),
      ),
    );

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Application Activity Log'), findsOneWidget);

    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    expect(find.text('Suspend'), findsWidgets);
    await tester.tap(find.text('Suspend').first);
    await tester.pumpAndSettle();
    expect(find.text('Restore'), findsOneWidget);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsWidgets);
    await tester.tap(find.text('Approve').first);
    await tester.pumpAndSettle();
    expect(adminStore.pendingReportCount, 1);

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sustainability');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Sustainability'), findsOneWidget);
  });
}
