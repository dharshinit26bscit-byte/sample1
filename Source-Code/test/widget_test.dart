import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/auth_store.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/services/poll_recommendation_engine.dart';

void main() {
  testWidgets(
      'Polliva recommends polls based on interests, votes, location, and favourites',
      (tester) async {
    final store = PollStore();
    const user = PollivaUser(
      id: 'u1',
      name: 'Dharshini',
      email: 'dharshini@polliva.app',
      phone: '',
      provider: 'email',
      interests: ['Campus'],
      favoriteCategories: ['Campus'],
      preferredRegion: 'India',
    );

    final recs = PollRecommendationEngine.recommend(
      allPolls: store.allPolls,
      user: user,
    );
    expect(recs.first.poll.id, 'p3');
    expect(recs.first.reasons.join(', '), contains('Near India'));

    await tester.pumpWidget(const PollivaApp());
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'anyone@domain.com');
    await tester.enterText(fields.at(1), 'Secure123');
    await tester.tap(find.text('Continue & Verify OTP'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Auto-fill'));
    await tester.pump();
    await tester.tap(find.text('Verify & Enter Polliva'));
    await tester.pumpAndSettle();

    expect(find.text('Recommended For You'), findsOneWidget);
    expect(find.textContaining('% Match'), findsWidgets);
  });
}
