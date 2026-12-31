import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/opinion_map_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva Global Opinion Map lists geo-polls and shows marker details',
      (tester) async {
    final store = PollStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OpinionMapScreen(
          store: store,
          showMapWidget: false,
        ),
      ),
    );

    expect(find.text('Global Opinion Map'), findsOneWidget);
    expect(find.text('All Global'), findsOneWidget);
    expect(find.text('Nearby (300 km)'), findsOneWidget);
    expect(find.textContaining('Bengaluru Tech Hub'), findsOneWidget);

    await tester.tap(find.text('Nearby (300 km)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Coimbatore Campus'), findsOneWidget);

    await tester.tap(find.textContaining('Coimbatore Campus'));
    await tester.pumpAndSettle();
    expect(find.text('Tap an option to vote'), findsOneWidget);
  });
}
