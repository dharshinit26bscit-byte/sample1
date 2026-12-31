import 'package:flutter/material.dart';

import '../providers/settings_store.dart';
import '../services/voice_poll_service.dart';
import '../theme/app_theme.dart';

/// Opens the Polliva Voice Assistant for hands-free navigation and settings control.
Future<void> showVoiceAssistantSheet(
  BuildContext context, {
  required SettingsStore settingsStore,
  required ValueChanged<int> onNavigateTab,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return _VoiceAssistantSheet(
        settingsStore: settingsStore,
        onNavigateTab: onNavigateTab,
      );
    },
  );
}

class _VoiceAssistantSheet extends StatefulWidget {
  const _VoiceAssistantSheet({
    required this.settingsStore,
    required this.onNavigateTab,
  });

  final SettingsStore settingsStore;
  final ValueChanged<int> onNavigateTab;

  @override
  State<_VoiceAssistantSheet> createState() => _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends State<_VoiceAssistantSheet> {
  final VoicePollService _voiceService = VoicePollService();
  final TextEditingController _commandController = TextEditingController();
  bool _isListening = false;
  String _assistantReply =
      'Say or tap a command like "Dark Mode", "Large Font", "Tamil", or "Open Map".';

  static const List<String> _quickCommands = [
    'Dark Mode',
    'Light Mode',
    'Large Font',
    'Switch to Tamil',
    'Open Explore',
    'Open Map',
    'Create Poll',
  ];

  @override
  void dispose() {
    _voiceService.stopListening();
    _commandController.dispose();
    super.dispose();
  }

  void _executeCommand(String raw) {
    final cmd = raw.trim().toLowerCase();
    if (cmd.isEmpty) return;

    if (cmd.contains('dark')) {
      widget.settingsStore.setThemeMode(ThemeMode.dark);
      setState(() => _assistantReply = 'Switched Polliva to Dark Mode.');
      return;
    }
    if (cmd.contains('light')) {
      widget.settingsStore.setThemeMode(ThemeMode.light);
      setState(() => _assistantReply = 'Switched Polliva to Light Mode.');
      return;
    }
    if (cmd.contains('large') || cmd.contains('bigger') || cmd.contains('increase')) {
      widget.settingsStore.setFontScale(1.2);
      setState(() => _assistantReply = 'Increased font size to 1.2x.');
      return;
    }
    if (cmd.contains('reset font') || cmd.contains('normal font')) {
      widget.settingsStore.setFontScale(1.0);
      setState(() => _assistantReply = 'Reset font size to 1.0x.');
      return;
    }
    if (cmd.contains('tamil') || cmd.contains('தமிழ்')) {
      widget.settingsStore.setLanguage(AppLanguage.tamil);
      setState(() => _assistantReply = 'Language changed to தமிழ் (Tamil).');
      return;
    }
    if (cmd.contains('hindi') || cmd.contains('हिन्दी')) {
      widget.settingsStore.setLanguage(AppLanguage.hindi);
      setState(() => _assistantReply = 'Language changed to हिन्दी (Hindi).');
      return;
    }
    if (cmd.contains('spanish') || cmd.contains('español')) {
      widget.settingsStore.setLanguage(AppLanguage.spanish);
      setState(() => _assistantReply = 'Language changed to Español.');
      return;
    }
    if (cmd.contains('english')) {
      widget.settingsStore.setLanguage(AppLanguage.english);
      setState(() => _assistantReply = 'Language changed to English.');
      return;
    }
    if (cmd.contains('explore') || cmd.contains('trending')) {
      Navigator.pop(context);
      widget.onNavigateTab(1);
      return;
    }
    if (cmd.contains('map')) {
      Navigator.pop(context);
      widget.onNavigateTab(2);
      return;
    }
    if (cmd.contains('create') || cmd.contains('poll')) {
      Navigator.pop(context);
      widget.onNavigateTab(3);
      return;
    }
    if (cmd.contains('profile')) {
      Navigator.pop(context);
      widget.onNavigateTab(4);
      return;
    }

    setState(
      () => _assistantReply =
          'Heard "$raw". Try "Dark Mode", "Large Font", "Tamil", or "Open Map".',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: PollivaColors.brandGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.assistant_rounded,
                    color: PollivaColors.pureWhite,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Polliva Voice Assistant',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PollivaColors.softViolet.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _assistantReply,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: FilledButton.icon(
                onPressed: () async {
                  if (_isListening) {
                    await _voiceService.stopListening();
                    setState(() => _isListening = false);
                  } else {
                    setState(() => _isListening = true);
                    await _voiceService.startListening(
                      localeId: 'en-IN',
                      onResult: (words) {
                        _commandController.text = words;
                        _executeCommand(words);
                      },
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: PollivaColors.royalPurple,
                  foregroundColor: PollivaColors.pureWhite,
                ),
                icon: Icon(
                  _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                ),
                label: Text(_isListening ? 'Stop Listening' : 'Tap to Speak'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commandController,
              onSubmitted: _executeCommand,
              decoration: InputDecoration(
                hintText: 'Type or speak a command...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send_rounded),
                  onPressed: () => _executeCommand(_commandController.text),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _quickCommands.map((cmd) {
                return ActionChip(
                  onPressed: () {
                    _commandController.text = cmd;
                    _executeCommand(cmd);
                  },
                  label: Text(cmd, style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
