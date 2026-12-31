import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/poll.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/screens/create_poll_screen.dart';
import 'package:rainwater_calculator/services/voice_poll_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  testWidgets(
      'Polliva Voice Poll Studio translates Tamil speech to English and generates options',
      (tester) async {
    final draft = VoicePollService.processVoiceCommand(
      spokenText: 'நமது கல்லூரியில் அடுத்த நிகழ்வு எப்போது நடத்தலாம்?',
    );
    expect(draft.wasTamilTranslated, isTrue);
    expect(
      draft.englishQuestion,
      'When should we host the next event at our college?',
    );
    expect(draft.suggestedCategory, PollCategory.campus);
    expect(draft.generatedOptions.length, 4);

    final store = PollStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CreatePollScreen(
            store: store,
            onPublished: () {},
          ),
        ),
      ),
    );

    expect(find.text('Create Poll by Voice (தமிழ் / English)'), findsOneWidget);
    await tester.tap(find.text('Create Poll by Voice (தமிழ் / English)'));
    await tester.pumpAndSettle();

    expect(find.text('Voice Poll Studio'), findsOneWidget);
    await tester.tap(
      find.text('நமது கல்லூரியில் அடுத்த நிகழ்வு எப்போது நடத்தலாம்?'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Translated from தமிழ்'), findsOneWidget);
    expect(
      find.text('When should we host the next event at our college?'),
      findsOneWidget,
    );
    expect(find.text('Apply Voice Poll'), findsOneWidget);
  });
}
