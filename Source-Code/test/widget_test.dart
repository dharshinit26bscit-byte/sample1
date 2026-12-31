import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/community_decision.dart';
import 'package:rainwater_calculator/models/poll.dart';
import 'package:rainwater_calculator/providers/admin_store.dart';
import 'package:rainwater_calculator/providers/auth_store.dart';
import 'package:rainwater_calculator/providers/decision_board_store.dart';
import 'package:rainwater_calculator/providers/notification_store.dart';
import 'package:rainwater_calculator/providers/poll_store.dart';
import 'package:rainwater_calculator/providers/settings_store.dart';
import 'package:rainwater_calculator/services/ai_poll_assistant.dart';
import 'package:rainwater_calculator/services/gamification_service.dart';
import 'package:rainwater_calculator/services/poll_prediction_service.dart';
import 'package:rainwater_calculator/services/poll_recommendation_engine.dart';
import 'package:rainwater_calculator/services/polliva_backend_service.dart';
import 'package:rainwater_calculator/services/trust_score_service.dart';
import 'package:rainwater_calculator/services/voice_poll_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Backend, Auth, Voting, AI, Voice, Trust, Board & Admin services work',
      () async {
    final authStore = AuthStore();
    await authStore.initialize();

    // Any valid email can log in via salted hash + OTP
    final loginErr = await authStore.loginWithEmail(
      email: 'member@polliva.app',
      password: 'Password123',
    );
    expect(loginErr, isNull);
    expect(authStore.pendingOtp, isNotNull);

    final otpErr = await authStore.verifyOtp(authStore.pendingOtp!.code);
    expect(otpErr, isNull);
    expect(authStore.isAuthenticated, isTrue);

    // PollStore + Backend persistence + Verification + Predictions
    final pollStore = PollStore();
    await pollStore.createPoll(
      question: 'Best community sprint day?',
      description: 'Weekly builder meetup',
      category: PollCategory.campus,
      optionDrafts: const [
        PollOptionDraft(label: 'Friday'),
        PollOptionDraft(label: 'Saturday'),
      ],
      deadline: DateTime.now().add(const Duration(hours: 12)),
    );

    final created = pollStore.allPolls.first;
    pollStore.vote(created.id, created.options.first.id, anonymous: true);
    expect(pollStore.allPolls.first.votedAnonymously, isTrue);

    final backend = PollivaBackendService();
    await backend.savePolls(pollStore.allPolls);
    final loaded = await backend.loadPolls();
    expect(loaded.length, pollStore.allPolls.length);

    final prediction = PollPredictionService.estimate(pollStore.allPolls.last);
    expect(prediction.projectedTotalVotes, greaterThan(0));

    // AI Assistant & Tamil Voice Translation
    final improved = AiPollAssistant.improveQuestion('best app theme');
    expect(improved.improved.endsWith('?'), isTrue);
    final voiceDraft = VoicePollService.processVoiceCommand(
      spokenText: 'நமது கல்லூரியில் அடுத்த நிகழ்வு எப்போது நடத்தலாம்?',
    );
    expect(voiceDraft.wasTamilTranslated, isTrue);
    expect(voiceDraft.generatedOptions.length, 4);

    // Recommendations, Trust, Gamification, Decision Board, Notifications, Admin
    final recs = PollRecommendationEngine.recommend(
      allPolls: pollStore.allPolls,
      user: authStore.currentUser,
    );
    expect(recs, isNotEmpty);

    final boardStore = DecisionBoardStore();
    boardStore.castVote('d1', DecisionVote.support);
    final trust = TrustScoreService.evaluate(
      user: authStore.currentUser,
      allPolls: pollStore.allPolls,
      decisions: boardStore.filteredDecisions,
    );
    expect(trust.totalScore, greaterThan(0));

    final level = GamificationService.computeLevel(
      user: authStore.currentUser,
      allPolls: pollStore.allPolls,
    );
    expect(level.points, greaterThan(0));

    final notifStore = NotificationStore();
    notifStore.sendNotification(
      title: 'Test',
      body: 'Body',
      type: NotificationType.newPoll,
    );
    expect(notifStore.unreadCount, greaterThan(0));

    final adminStore = AdminStore();
    adminStore.approveReport('rep_1');
    expect(adminStore.pendingReportCount, 1);

    final settingsStore = SettingsStore();
    await settingsStore.setThemeMode(ThemeMode.dark);
    await settingsStore.setLanguage(AppLanguage.tamil);
    expect(settingsStore.themeMode, ThemeMode.dark);
    expect(settingsStore.strings.home, 'முகப்பு');
  });

  testWidgets('Full PollivaApp end-to-end flow renders smoothly',
      (tester) async {
    await tester.pumpWidget(const PollivaApp());
    expect(find.text('Polliva'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Polliva'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'user@polliva.app');
    await tester.enterText(fields.at(1), 'Secure123');
    await tester.tap(find.text('Continue & Verify OTP'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Auto-fill'));
    await tester.pump();
    await tester.tap(find.text('Verify & Enter Polliva'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
