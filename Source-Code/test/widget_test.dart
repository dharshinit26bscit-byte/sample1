import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/local_discovery_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva LocalDiscoveryScreen filters neighbourhood, city, college, and local community polls',
      (tester) async {
    final store = PollStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LocalDiscoveryScreen(store: store),
      ),
    );

    expect(find.text('Local & Community Polls'), findsOneWidget);
    expect(find.text('Neighbourhood'), findsOneWidget);
    expect(find.text('City'), findsOneWidget);
    expect(find.text('College'), findsOneWidget);
    expect(find.text('Local Community'), findsOneWidget);

    await tester.tap(find.text('College'));
    await tester.pumpAndSettle();

    expect(find.text('College Polls (1)'), findsOneWidget);
    expect(find.text('KPR Tech Club'), findsOneWidget);
  });
}
