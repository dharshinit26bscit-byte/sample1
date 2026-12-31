import 'package:speech_to_text/speech_to_text.dart';

import '../models/poll.dart';
import 'ai_poll_assistant.dart';

/// Result of converting a spoken voice command (Tamil or English) into a poll.
class VoicePollDraft {
  const VoicePollDraft({
    required this.spokenText,
    required this.wasTamilTranslated,
    required this.englishQuestion,
    required this.suggestedCategory,
    required this.generatedOptions,
  });

  final String spokenText;
  final bool wasTamilTranslated;
  final String englishQuestion;
  final PollCategory suggestedCategory;
  final List<String> generatedOptions;
}

/// Converts spoken voice commands into English poll questions and
/// automatically generates answer options, translating Tamil speech to English.
class VoicePollService {
  final SpeechToText _speech = SpeechToText();
  bool _speechAvailable = false;

  bool get isListening => _speech.isListening;

  Future<bool> initializeSpeech() async {
    try {
      _speechAvailable = await _speech.initialize();
      return _speechAvailable;
    } catch (_) {
      _speechAvailable = false;
      return false;
    }
  }

  Future<void> startListening({
    required String localeId,
    required void Function(String words) onResult,
  }) async {
    if (!_speechAvailable) {
      await initializeSpeech();
    }
    if (!_speechAvailable) return;
    try {
      await _speech.listen(
        localeId: localeId,
        onResult: (result) => onResult(result.recognizedWords),
      );
    } catch (_) {
      // Ignore on unsupported platforms/headless environments.
    }
  }

  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {
      // Ignore if not active.
    }
  }

  /// Checks if [text] contains Tamil script characters.
  static bool containsTamil(String text) =>
      RegExp(r'[\u0B80-\u0BFF]').hasMatch(text);

  /// Translates common Tamil poll questions & phrases into natural English.
  static String translateTamilToEnglish(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';

    const exactPhrases = <String, String>{
      'நமது கல்லூரியில் அடுத்த நிகழ்வு எப்போது நடத்தலாம்?':
          'When should we host the next event at our college?',
      'நமது கல்லூரியில் அடுத்த நிகழ்வு எப்போது நடத்தலாம்':
          'When should we host the next event at our college?',
      'வேலை செய்ய சிறந்த நேரம் எது?':
          'Which is the best time slot for focused work?',
      'வேலை செய்ய சிறந்த நேரம் எது':
          'Which is the best time slot for focused work?',
      'நமது நகரத்தில் எந்த வசதி முதலில் மேம்படுத்த வேண்டும்?':
          'Which public facility in our city should we improve first?',
      'நமது நகரத்தில் எந்த வசதி முதலில் மேம்படுத்த வேண்டும்':
          'Which public facility in our city should we improve first?',
    };

    if (exactPhrases.containsKey(trimmed)) {
      return exactPhrases[trimmed]!;
    }

    const tokenMap = <String, String>{
      'நமது': 'our',
      'கல்லூரியில்': 'college',
      'கல்லூரி': 'college',
      'நகரத்தில்': 'city',
      'நகரம்': 'city',
      'அடுத்த': 'next',
      'நிகழ்வு': 'event',
      'எப்போது': 'when',
      'நடத்தலாம்': 'should we host',
      'வேலை': 'work',
      'செய்ய': 'to do',
      'சிறந்த': 'best',
      'நேரம்': 'time',
      'எது': 'which is',
      'எந்த': 'which',
      'வசதி': 'facility',
      'முதலில்': 'first',
      'மேம்படுத்த': 'improve',
      'வேண்டும்': 'should we',
      'வடிவமைப்பு': 'design',
      'ஆப்': 'app',
      'நூலகம்': 'library',
      'பூங்கா': 'park',
      'போக்குவரத்து': 'transport',
      'உணவு': 'food',
      'விளையாட்டு': 'sports',
      'புதிய': 'new',
      'கருத்து': 'opinion',
      'ஆம்': 'yes',
      'இல்லை': 'no',
    };

    var translated = trimmed;
    for (final entry in tokenMap.entries) {
      translated = translated.replaceAll(entry.key, entry.value);
    }

    // Remove any leftover untranslated Tamil characters cleanly and normalize.
    translated = translated
        .replaceAll(RegExp(r'[\u0B80-\u0BFF]+'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (translated.isEmpty) {
      return 'Which option do you prefer for our community?';
    }

    return AiPollAssistant.improveQuestion(translated).improved;
  }

  /// Processes spoken [spokenText] (Tamil or English), translates if Tamil,
  /// infers the best category, and auto-generates 4 balanced options.
  static VoicePollDraft processVoiceCommand({
    required String spokenText,
    PollCategory fallbackCategory = PollCategory.tech,
  }) {
    final isTamil = containsTamil(spokenText);
    final english = isTamil
        ? translateTamilToEnglish(spokenText)
        : AiPollAssistant.improveQuestion(spokenText).improved;

    final lower = english.toLowerCase();
    var category = fallbackCategory;
    if (lower.contains('college') || lower.contains('campus') || lower.contains('event')) {
      category = PollCategory.campus;
    } else if (lower.contains('design') || lower.contains('ui')) {
      category = PollCategory.design;
    } else if (lower.contains('city') || lower.contains('facility')) {
      category = PollCategory.product;
    } else if (lower.contains('time') || lower.contains('work')) {
      category = PollCategory.lifestyle;
    }

    final options = AiPollAssistant.suggestOptions(
      question: english,
      category: category,
    );

    return VoicePollDraft(
      spokenText: spokenText.trim(),
      wasTamilTranslated: isTamil,
      englishQuestion: english,
      suggestedCategory: category,
      generatedOptions: options,
    );
  }
}
