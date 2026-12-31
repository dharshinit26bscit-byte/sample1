import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/providers/settings_store.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/widgets/voice_assistant_sheet.dart';

void main() {
  testWidgets(
      'Polliva supports dark/light mode, adjustable font size, multilingual UI, and voice assistant',
      (tester) async {
    final settingsStore = SettingsStore();

    await tester.pumpWidget(
      AnimatedBuilder(
        animation: settingsStore,
        builder: (context, _) {
          return MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settingsStore.themeMode,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(settingsStore.strings.home),
                      ElevatedButton(
                        onPressed: () => showVoiceAssistantSheet(
                          context,
                          settingsStore: settingsStore,
                          onNavigateTab: (_) {},
                        ),
                        child: const Text('Open Assistant'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(settingsStore.themeMode, ThemeMode.light);

    await settingsStore.setFontScale(1.2);
    expect(settingsStore.fontScale, 1.2);

    await tester.tap(find.text('Open Assistant'));
    await tester.pumpAndSettle();

    expect(find.text('Polliva Voice Assistant'), findsOneWidget);
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    expect(settingsStore.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Switch to Tamil'));
    await tester.pumpAndSettle();
    expect(settingsStore.language, AppLanguage.tamil);
    expect(settingsStore.strings.home, 'முகப்பு');
  });
}
