import '../models/poll.dart';

/// A complete AI-generated poll idea ready to populate the poll creator.
class AiPollIdea {
  const AiPollIdea({
    required this.question,
    required this.description,
    required this.options,
    required this.category,
  });

  final String question;
  final String description;
  final List<String> options;
  final PollCategory category;
}

/// Result of analyzing and rewriting an unclear poll question.
class QuestionImprovementResult {
  const QuestionImprovementResult({
    required this.original,
    required this.improved,
    required this.clarityScore,
    required this.tips,
  });

  final String original;
  final String improved;
  final int clarityScore;
  final List<String> tips;
}

/// Built-in AI Poll Assistant that generates engaging poll questions,
/// suggests balanced answer options, and improves unclear questions.
abstract final class AiPollAssistant {
  /// Generates 3 engaging poll ideas for [category] and an optional [topicHint].
  static List<AiPollIdea> generateIdeas({
    required PollCategory category,
    String topicHint = '',
  }) {
    final topic = topicHint.trim();
    if (topic.isNotEmpty) {
      return [
        AiPollIdea(
          question: 'What matters most to you when choosing $topic?',
          description:
              'Help the community weigh the top priority around $topic.',
          options: const [
            'Speed & simplicity',
            'Design & polish',
            'Reliability & trust',
            'Cost / value',
          ],
          category: category,
        ),
        AiPollIdea(
          question: 'How often do you engage with $topic each week?',
          description: 'Quick pulse check on community habits with $topic.',
          options: const [
            'Every day',
            'A few times a week',
            'Occasionally',
            'Just getting started',
          ],
          category: category,
        ),
        AiPollIdea(
          question: 'What is the biggest challenge with $topic right now?',
          description:
              'Share where improvements would make the biggest impact.',
          options: const [
            'Learning curve',
            'Lack of clear tools',
            'Time constraints',
            'Collaboration friction',
          ],
          category: category,
        ),
      ];
    }

    return switch (category) {
      PollCategory.tech => const [
          AiPollIdea(
            question:
                'Which AI coding workflow saves your team the most time?',
            description:
                'Compare where AI assistance delivers the clearest day-to-day boost.',
            options: [
              'Automated test generation',
              'Code review & refactoring',
              'UI prototyping',
              'Debugging & log analysis',
            ],
            category: PollCategory.tech,
          ),
          AiPollIdea(
            question: 'What should be the #1 priority for mobile apps in 2026?',
            description: 'Pick the quality that keeps you using an app daily.',
            options: [
              'Fast offline-first performance',
              'Clean, distraction-free UI',
              'Strong privacy & security',
              'Smart personalization',
            ],
            category: PollCategory.tech,
          ),
          AiPollIdea(
            question: 'Preferred backend stack for rapid MVP launches?',
            description: 'Best balance of developer speed and scalability.',
            options: [
              'Supabase / Postgres',
              'Firebase',
              'Node / Express API',
              'Python FastAPI',
            ],
            category: PollCategory.tech,
          ),
        ],
      PollCategory.design => const [
          AiPollIdea(
            question: 'Which visual style feels most trustworthy in finance or voting apps?',
            description: 'Vote on the aesthetic that balances clarity and delight.',
            options: [
              'Crisp white with violet accents',
              'Deep dark mode with neon glow',
              'Soft pastel minimalism',
              'Classic high-contrast monochrome',
            ],
            category: PollCategory.design,
          ),
          AiPollIdea(
            question: 'What makes a mobile dashboard feel effortless to scan?',
            description: 'Choose the layout principle that matters most.',
            options: [
              'Generous whitespace',
              'Clear visual hierarchy',
              'Compact summary cards',
              'Interactive charts',
            ],
            category: PollCategory.design,
          ),
          AiPollIdea(
            question: 'Preferred micro-interaction style for voting buttons?',
            description: 'How should feedback feel right after you tap?',
            options: [
              'Smooth animated progress fill',
              'Subtle haptic + badge pop',
              'Instant colour shift',
              'Minimalist checkmark',
            ],
            category: PollCategory.design,
          ),
        ],
      PollCategory.campus => const [
          AiPollIdea(
            question: 'Which weekend workshop format helps students learn fastest?',
            description: 'Planning next month’s campus builder series.',
            options: [
              '2-hour hands-on buildathon',
              'Peer code & design critique',
              'Industry mentor AMA',
              'Team mini-hackathon',
            ],
            category: PollCategory.campus,
          ),
          AiPollIdea(
            question: 'Best study spot on campus for deep focus?',
            description: 'Where do you get your best work done?',
            options: [
              'Quiet library upper floor',
              'Innovation lab',
              'Outdoor courtyard',
              'Campus café',
            ],
            category: PollCategory.campus,
          ),
          AiPollIdea(
            question: 'Preferred timing for club demo days?',
            description: 'Help us pick a slot with maximum turnout.',
            options: [
              'Friday 3:00 PM',
              'Saturday 10:30 AM',
              'Wednesday 4:30 PM',
              'Online evening showcase',
            ],
            category: PollCategory.campus,
          ),
        ],
      PollCategory.product => const [
          AiPollIdea(
            question: 'Which notification style is most helpful without feeling noisy?',
            description: 'Shaping how Polliva keeps you updated on live polls.',
            options: [
              'Final results summary only',
              '24h deadline reminders',
              'Daily digest',
              'Silent in-app badge only',
            ],
            category: PollCategory.product,
          ),
          AiPollIdea(
            question: 'What motivates you most to participate in community polls?',
            description: 'Tell us what makes voting rewarding.',
            options: [
              'Seeing live consensus charts',
              'Anonymous voting privacy',
              'Earning community badges',
              'Fast 1-tap voting',
            ],
            category: PollCategory.product,
          ),
          AiPollIdea(
            question: 'Best way to share a Polliva poll with a group?',
            description: 'Pick the sharing flow you use most.',
            options: [
              'Instant QR code',
              'One-tap invite link',
              'Embeddable result card',
              'Direct team mention',
            ],
            category: PollCategory.product,
          ),
        ],
      _ => const [
          AiPollIdea(
            question: 'What is your ideal morning routine before starting work?',
            description: 'See how the community sets up a productive day.',
            options: [
              'Coffee/tea & quiet planning',
              'Quick workout or walk',
              'Dive straight into deep work',
              'Reading & podcasts',
            ],
            category: PollCategory.lifestyle,
          ),
          AiPollIdea(
            question: 'Preferred way to unwind after a busy week?',
            description: 'Vote for your favorite weekend reset.',
            options: [
              'Outdoor trip or nature walk',
              'Movies & comfort food',
              'Hanging out with friends',
              'Side projects & hobbies',
            ],
            category: PollCategory.lifestyle,
          ),
          AiPollIdea(
            question: 'Which habit improved your focus the most this year?',
            description: 'Share what actually stuck.',
            options: [
              'Time-blocking my calendar',
              'Turning off phone alerts',
              '25-minute Pomodoro sprints',
              'Daily top-3 task list',
            ],
            category: PollCategory.lifestyle,
          ),
        ],
    };
  }

  /// Suggests 4 balanced answer options tailored to [question] and [category].
  static List<String> suggestOptions({
    required String question,
    required PollCategory category,
  }) {
    final q = question.toLowerCase();

    if (q.contains('when') || q.contains('time') || q.contains('schedule')) {
      return const [
        'Morning (9 AM – 12 PM)',
        'Afternoon (2 PM – 5 PM)',
        'Evening (6 PM – 8 PM)',
        'Flexible / Asynchronous',
      ];
    }
    if (q.contains('agree') || q.contains('should') || q.contains('support')) {
      return const [
        'Strongly agree',
        'Somewhat agree',
        'Neutral / Need more info',
        'Disagree',
      ];
    }
    if (q.contains('how often') || q.contains('frequently')) {
      return const [
        'Daily',
        '2–3 times a week',
        'Once a week',
        'Rarely',
      ];
    }
    if (q.contains('rate') || q.contains('experience') || q.contains('satisfied')) {
      return const [
        'Excellent',
        'Good',
        'Fair — needs polish',
        'Needs major improvement',
      ];
    }

    return generateIdeas(category: category).first.options;
  }

  /// Analyzes [rawQuestion] for clarity and returns a sharper, neutral rewrite.
  static QuestionImprovementResult improveQuestion(String rawQuestion) {
    final trimmed = rawQuestion.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) {
      return const QuestionImprovementResult(
        original: '',
        improved: 'Which option best reflects your view on this topic?',
        clarityScore: 25,
        tips: [
          'Start with a specific topic or decision you want feedback on.',
          'Frame it as a clear question ending with a question mark.',
        ],
      );
    }

    final tips = <String>[];
    var score = 92;
    var improved = trimmed;

    // Capitalize first letter
    if (improved.isNotEmpty &&
        improved[0] == improved[0].toLowerCase() &&
        improved[0] != improved[0].toUpperCase()) {
      improved = improved[0].toUpperCase() + improved.substring(1);
      tips.add('Capitalized the opening word for a clean presentation.');
      score -= 8;
    }

    // Remove vague lead-ins
    final lower = improved.toLowerCase();
    for (final prefix in [
      'tell me ',
      'i want to know ',
      'guys ',
      'please vote on ',
      'vote for ',
    ]) {
      if (lower.startsWith(prefix)) {
        improved = improved.substring(prefix.length).trim();
        if (improved.isNotEmpty) {
          improved = improved[0].toUpperCase() + improved.substring(1);
        }
        tips.add('Removed conversational filler so voters read the core question faster.');
        score -= 14;
        break;
      }
    }

    // Convert statement into a clear question if needed
    if (!improved.endsWith('?')) {
      if (improved.split(' ').length <= 4) {
        improved = 'What is your preference on $improved?';
        tips.add('Expanded short phrase into a complete, specific question.');
        score -= 22;
      } else {
        improved = '$improved?';
        tips.add('Added a question mark for directness.');
        score -= 10;
      }
    }

    // Neutralize leading phrasing
    if (improved.toLowerCase().contains('don\'t you think') ||
        improved.toLowerCase().contains('is it true that')) {
      improved = improved
          .replaceAll(RegExp(r"don't you think\s+", caseSensitive: false), '')
          .replaceAll(RegExp(r'is it true that\s+', caseSensitive: false), '');
      if (improved.isNotEmpty) {
        improved = 'How do you feel about ${improved[0].toLowerCase()}${improved.substring(1)}';
      }
      tips.add('Rewrote leading phrasing into neutral language to avoid bias.');
      score -= 18;
    }

    if (tips.isEmpty) {
      tips.add('Your question is already clear, concise, and ready for voting.');
    }

    return QuestionImprovementResult(
      original: trimmed,
      improved: improved,
      clarityScore: score.clamp(20, 100),
      tips: tips,
    );
  }
}
