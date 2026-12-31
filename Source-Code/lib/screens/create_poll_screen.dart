import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';

/// Screen for creating and publishing a new Polliva poll.
class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({
    super.key,
    required this.store,
    required this.onPublished,
  });

  final PollStore store;
  final VoidCallback onPublished;

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  PollCategory _selectedCategory = PollCategory.tech;
  String _selectedDuration = '24h';

  static const List<String> _durations = ['12h', '24h', '3d', '7d'];

  @override
  void dispose() {
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_optionControllers.length >= 5) return;
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length <= 2) return;
    setState(() {
      final removed = _optionControllers.removeAt(index);
      removed.dispose();
    });
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;

    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least 2 poll options.')),
      );
      return;
    }

    widget.store.createPoll(
      question: _questionController.text.trim(),
      category: _selectedCategory,
      optionLabels: options,
      durationLabel: _selectedDuration,
    );

    _questionController.clear();
    for (final controller in _optionControllers) {
      controller.clear();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Poll published to Polliva!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    widget.onPublished();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final categories = PollCategory.values
        .where((c) => c != PollCategory.all)
        .toList();

    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Text(
              'Create a Poll',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: PollivaColors.inkIndigo,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ask a clear question and get instant community votes.',
              style: textTheme.bodyMedium?.copyWith(
                color: PollivaColors.mutedSlate,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _questionController,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Which design system works best for mobile?',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 6) {
                          return 'Enter a question with at least 6 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Options',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: PollivaColors.inkIndigo,
                          ),
                        ),
                        const Spacer(),
                        if (_optionControllers.length < 5)
                          TextButton.icon(
                            onPressed: _addOption,
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                            label: const Text('Add option'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _optionControllers.length; i++) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _optionControllers[i],
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: 'Option ${i + 1}',
                                prefixIcon: const Icon(
                                  Icons.radio_button_unchecked_rounded,
                                  size: 18,
                                  color: PollivaColors.royalPurple,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Option ${i + 1} cannot be empty';
                                }
                                return null;
                              },
                            ),
                          ),
                          if (_optionControllers.length > 2) ...[
                            const SizedBox(width: 6),
                            IconButton(
                              onPressed: () => _removeOption(i),
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                                color: PollivaColors.mutedSlate,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          selected: isSelected,
                          onSelected: (_) => setState(() => _selectedCategory = category),
                          label: Text(category.label),
                          showCheckmark: false,
                          selectedColor: PollivaColors.royalPurple,
                          backgroundColor: PollivaColors.mistViolet,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? PollivaColors.pureWhite
                                : PollivaColors.inkIndigo,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Duration',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: _durations.map((duration) {
                        final isSelected = _selectedDuration == duration;
                        return ChoiceChip(
                          selected: isSelected,
                          onSelected: (_) => setState(() => _selectedDuration = duration),
                          label: Text(duration),
                          showCheckmark: false,
                          selectedColor: PollivaColors.electricBlue,
                          backgroundColor: PollivaColors.mistViolet,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? PollivaColors.pureWhite
                                : PollivaColors.inkIndigo,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: PollivaColors.brandGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: PollivaColors.royalPurple.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FilledButton.icon(
                onPressed: _publish,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: PollivaColors.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.rocket_launch_rounded),
                label: const Text(
                  'Publish Poll',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
