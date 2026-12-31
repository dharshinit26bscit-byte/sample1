import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../services/ai_poll_assistant.dart';
import '../services/voice_poll_service.dart';
import '../theme/app_theme.dart';
import '../widgets/poll_card.dart';

class _OptionInputItem {
  _OptionInputItem() : controller = TextEditingController();

  final TextEditingController controller;
  String? imageUrl;
}

/// Screen for creating polls with question, description, multiple option images,
/// custom poll categories, and deadlines.
class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({
    super.key,
    required this.store,
    this.authStore,
    required this.onPublished,
  });

  final PollStore store;
  final AuthStore? authStore;
  final VoidCallback onPublished;

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final List<_OptionInputItem> _options = [
    _OptionInputItem(),
    _OptionInputItem(),
  ];

  PollCategory _selectedCategory = PollCategory.tech;
  CommunityScope _selectedScope = CommunityScope.localCommunity;
  bool _useCustomCategory = false;
  bool _allowAnonymous = true;
  bool _anonymousHost = false;
  DateTime _deadline = DateTime.now().add(const Duration(hours: 24));
  String _selectedPresetDuration = '24h';

  static const Map<String, Duration> _durationPresets = {
    '6h': Duration(hours: 6),
    '24h': Duration(hours: 24),
    '3d': Duration(days: 3),
    '7d': Duration(days: 7),
  };

  static const List<({String key, String label})> _imagePresets = [
    (key: 'preset:violet', label: 'Violet UI'),
    (key: 'preset:blue', label: 'Royal Blue'),
    (key: 'preset:qr', label: 'QR Code'),
    (key: 'preset:rocket', label: 'Launch'),
    (key: 'preset:code', label: 'Code'),
    (key: 'preset:spark', label: 'Spark'),
  ];

  @override
  void dispose() {
    _questionController.dispose();
    _descriptionController.dispose();
    _customCategoryController.dispose();
    for (final item in _options) {
      item.controller.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_options.length >= 6) return;
    setState(() => _options.add(_OptionInputItem()));
  }

  void _removeOption(int index) {
    if (_options.length <= 2) return;
    setState(() {
      final removed = _options.removeAt(index);
      removed.controller.dispose();
    });
  }

  Future<void> _pickOptionImage(int index) async {
    final urlController = TextEditingController(
      text: (_options[index].imageUrl?.startsWith('preset:') ?? true)
          ? ''
          : _options[index].imageUrl ?? '',
    );

    final selected = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Option ${index + 1} Image',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: PollivaColors.inkIndigo,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pick a Polliva visual badge or paste any image URL.',
                style: TextStyle(fontSize: 13, color: PollivaColors.mutedSlate),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _imagePresets.map((preset) {
                  return InkWell(
                    onTap: () => Navigator.pop(sheetContext, preset.key),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 96,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: PollivaColors.iceWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: PollivaColors.borderViolet),
                      ),
                      child: Column(
                        children: [
                          OptionImageThumbnail(imageUrl: preset.key, size: 42),
                          const SizedBox(height: 6),
                          Text(
                            preset.label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Or paste image URL',
                  hintText: 'https://example.com/image.png',
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.check_circle_rounded,
                      color: PollivaColors.royalPurple,
                    ),
                    onPressed: () {
                      final url = urlController.text.trim();
                      if (url.isNotEmpty) {
                        Navigator.pop(sheetContext, url);
                      }
                    },
                  ),
                ),
              ),
              if (_options[index].imageUrl != null) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => Navigator.pop(sheetContext, ''),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Remove current image'),
                ),
              ],
            ],
          ),
        );
      },
    );

    urlController.dispose();
    if (selected != null && mounted) {
      setState(() {
        _options[index].imageUrl = selected.isEmpty ? null : selected;
      });
    }
  }

  Future<void> _pickCustomDeadline() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _deadline.isAfter(now) ? _deadline : now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      _deadline = combined.isAfter(now)
          ? combined
          : now.add(const Duration(hours: 1));
      _selectedPresetDuration = 'custom';
    });
  }

  String _formatDeadline(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month}/${dt.year} · $hour12:$minute $period';
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;

    if (_useCustomCategory && _customCategoryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a custom category name.')),
      );
      return;
    }

    final drafts = _options
        .where((item) => item.controller.text.trim().isNotEmpty)
        .map(
          (item) => PollOptionDraft(
            label: item.controller.text.trim(),
            imageUrl: item.imageUrl,
          ),
        )
        .toList();

    if (drafts.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least 2 poll options.')),
      );
      return;
    }

    final user = widget.authStore?.currentUser;
    widget.store.createPoll(
      question: _questionController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      customCategory:
          _useCustomCategory ? _customCategoryController.text.trim() : null,
      optionDrafts: drafts,
      deadline: _deadline,
      allowAnonymous: _allowAnonymous,
      anonymousHost: _anonymousHost,
      communityScope: _selectedScope,
      authorName: user?.name ?? 'You',
      authorHandle: user?.handle ?? '@you',
    );

    _questionController.clear();
    _descriptionController.clear();
    _customCategoryController.clear();
    for (final item in _options) {
      item.controller.clear();
      item.imageUrl = null;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Poll published to Polliva!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    widget.onPublished();
  }

  void _applyOptions(List<String> labels) {
    setState(() {
      for (final item in _options) {
        item.controller.dispose();
      }
      _options
        ..clear()
        ..addAll(
          labels.take(6).map((label) {
            final item = _OptionInputItem();
            item.controller.text = label;
            return item;
          }),
        );
      while (_options.length < 2) {
        _options.add(_OptionInputItem());
      }
    });
  }

  Future<void> _showAiAssistantSheet({int initialTab = 0}) async {
    final topicController = TextEditingController();
    var activeTab = initialTab;
    var selectedCat = _selectedCategory;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final ideas = AiPollAssistant.generateIdeas(
              category: selectedCat,
              topicHint: topicController.text,
            );
            final suggestedOptions = AiPollAssistant.suggestOptions(
              question: _questionController.text,
              category: selectedCat,
            );
            final improvement =
                AiPollAssistant.improveQuestion(_questionController.text);

            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.55,
              maxChildSize: 0.94,
              expand: false,
              builder: (context, scrollController) {
                return ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    MediaQuery.of(sheetContext).viewInsets.bottom + 24,
                  ),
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
                            Icons.auto_awesome_rounded,
                            color: PollivaColors.pureWhite,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AI Poll Assistant',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: PollivaColors.inkIndigo,
                                ),
                              ),
                              Text(
                                'Generate ideas, options & clearer questions',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: PollivaColors.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(
                          value: 0,
                          label: Text('Generate'),
                          icon: Icon(Icons.lightbulb_outline_rounded),
                        ),
                        ButtonSegment(
                          value: 1,
                          label: Text('Options'),
                          icon: Icon(Icons.list_alt_rounded),
                        ),
                        ButtonSegment(
                          value: 2,
                          label: Text('Improve'),
                          icon: Icon(Icons.auto_fix_high_rounded),
                        ),
                      ],
                      selected: {activeTab},
                      onSelectionChanged: (s) =>
                          setSheetState(() => activeTab = s.first),
                    ),
                    const SizedBox(height: 16),
                    if (activeTab == 0) ...[
                      TextField(
                        controller: topicController,
                        onChanged: (_) => setSheetState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Topic keyword (optional)',
                          hintText: 'e.g. remote work, Flutter, campus fest',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: PollivaColors.royalPurple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: PollCategory.values
                            .where((c) => c != PollCategory.all)
                            .map((cat) {
                          final selected = selectedCat == cat;
                          return ChoiceChip(
                            selected: selected,
                            onSelected: (_) =>
                                setSheetState(() => selectedCat = cat),
                            label: Text(cat.label),
                            showCheckmark: false,
                            selectedColor: PollivaColors.royalPurple,
                            backgroundColor: PollivaColors.mistViolet,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? PollivaColors.pureWhite
                                  : PollivaColors.inkIndigo,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      for (final idea in ideas) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: PollivaColors.iceWhite,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: PollivaColors.borderViolet),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                idea.question,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: PollivaColors.inkIndigo,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                idea.description,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: PollivaColors.mutedSlate,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: idea.options
                                    .map(
                                      (o) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: PollivaColors.softViolet,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          o,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: PollivaColors.royalPurple,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton.tonal(
                                  onPressed: () {
                                    setState(() {
                                      _questionController.text = idea.question;
                                      _descriptionController.text =
                                          idea.description;
                                      _useCustomCategory = false;
                                      _selectedCategory = idea.category;
                                    });
                                    _applyOptions(idea.options);
                                    Navigator.pop(sheetContext);
                                  },
                                  child: const Text('Use This Poll'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ] else if (activeTab == 1) ...[
                      Text(
                        _questionController.text.trim().isEmpty
                            ? 'Suggested options for ${selectedCat.label}:'
                            : 'Suggested options for "${_questionController.text.trim()}":',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < suggestedOptions.length; i++) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: PollivaColors.iceWhite,
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: PollivaColors.borderViolet),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: PollivaColors.electricBlue,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  suggestedOptions[i],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: PollivaColors.inkIndigo,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () {
                          _applyOptions(suggestedOptions);
                          Navigator.pop(sheetContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: PollivaColors.royalPurple,
                          foregroundColor: PollivaColors.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: const Text('Apply Suggested Options'),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: PollivaColors.softSurfaceGradient,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: PollivaColors.borderViolet),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Clarity Score',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: PollivaColors.inkIndigo,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PollivaColors.royalPurple,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${improvement.clarityScore}/100',
                                    style: const TextStyle(
                                      color: PollivaColors.pureWhite,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Suggested Rewrite:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: PollivaColors.mutedSlate,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              improvement.improved,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: PollivaColors.inkIndigo,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final tip in improvement.tips) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.tips_and_updates_outlined,
                                    size: 16,
                                    color: PollivaColors.electricBlue,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      tip,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: PollivaColors.mutedSlate,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _questionController.text = improvement.improved;
                          });
                          Navigator.pop(sheetContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: PollivaColors.electricBlue,
                          foregroundColor: PollivaColors.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.auto_fix_high_rounded),
                        label: const Text('Apply Improved Question'),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );

    topicController.dispose();
  }

  Future<void> _showVoicePollSheet() async {
    final voiceService = VoicePollService();
    final spokenController = TextEditingController();
    var localeId = 'ta-IN';
    var isListening = false;

    const tamilSamples = [
      'நமது கல்லூரியில் அடுத்த நிகழ்வு எப்போது நடத்தலாம்?',
      'வேலை செய்ய சிறந்த நேரம் எது?',
      'நமது நகரத்தில் எந்த வசதி முதலில் மேம்படுத்த வேண்டும்?',
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final draft = spokenController.text.trim().isNotEmpty
                ? VoicePollService.processVoiceCommand(
                    spokenText: spokenController.text,
                    fallbackCategory: _selectedCategory,
                  )
                : null;

            return DraggableScrollableSheet(
              initialChildSize: 0.80,
              minChildSize: 0.55,
              maxChildSize: 0.94,
              expand: false,
              builder: (context, scrollController) {
                return ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    MediaQuery.of(sheetContext).viewInsets.bottom + 24,
                  ),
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
                            Icons.mic_rounded,
                            color: PollivaColors.pureWhite,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Voice Poll Studio',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: PollivaColors.inkIndigo,
                                ),
                              ),
                              Text(
                                'Speak in Tamil or English — auto-translates & creates options',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: PollivaColors.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'ta-IN',
                          label: Text('தமிழ் → English'),
                          icon: Icon(Icons.translate_rounded),
                        ),
                        ButtonSegment(
                          value: 'en-IN',
                          label: Text('English Voice'),
                          icon: Icon(Icons.record_voice_over_outlined),
                        ),
                      ],
                      selected: {localeId},
                      onSelectionChanged: (s) =>
                          setSheetState(() => localeId = s.first),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: InkWell(
                        onTap: () async {
                          if (isListening) {
                            await voiceService.stopListening();
                            setSheetState(() => isListening = false);
                          } else {
                            setSheetState(() => isListening = true);
                            await voiceService.startListening(
                              localeId: localeId,
                              onResult: (words) {
                                setSheetState(() {
                                  spokenController.text = words;
                                });
                              },
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: PollivaColors.brandGradient,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isListening
                                    ? Icons.stop_circle_outlined
                                    : Icons.mic_rounded,
                                color: PollivaColors.pureWhite,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isListening
                                    ? 'Listening... Tap to stop'
                                    : 'Tap Mic to Speak',
                                style: const TextStyle(
                                  color: PollivaColors.pureWhite,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: spokenController,
                      maxLines: 2,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Spoken Voice Transcript',
                        hintText:
                            'Speak or type in தமிழ் / English...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Try a Tamil voice sample:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: tamilSamples.map((sample) {
                        return ActionChip(
                          onPressed: () {
                            setSheetState(() {
                              spokenController.text = sample;
                            });
                          },
                          label: Text(
                            sample,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          backgroundColor: PollivaColors.mistViolet,
                          side: const BorderSide(
                            color: PollivaColors.borderViolet,
                          ),
                        );
                      }).toList(),
                    ),
                    if (draft != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: PollivaColors.softSurfaceGradient,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: PollivaColors.borderViolet),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (draft.wasTamilTranslated)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: PollivaColors.electricBlue,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Translated from தமிழ்',
                                      style: TextStyle(
                                        color: PollivaColors.pureWhite,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                Text(
                                  draft.suggestedCategory.label,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: PollivaColors.royalPurple,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              draft.englishQuestion,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: PollivaColors.inkIndigo,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: draft.generatedOptions
                                  .map(
                                    (opt) => Chip(
                                      label: Text(
                                        opt,
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                      backgroundColor: PollivaColors.pureWhite,
                                      side: const BorderSide(
                                        color: PollivaColors.borderViolet,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _questionController.text = draft.englishQuestion;
                            _useCustomCategory = false;
                            _selectedCategory = draft.suggestedCategory;
                          });
                          _applyOptions(draft.generatedOptions);
                          Navigator.pop(sheetContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: PollivaColors.royalPurple,
                          foregroundColor: PollivaColors.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Apply Voice Poll'),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );

    await voiceService.stopListening();
    spokenController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final categories =
        PollCategory.values.where((c) => c != PollCategory.all).toList();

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
              'Add a question, description, option images, deadline, and category.',
              style: textTheme.bodyMedium?.copyWith(
                color: PollivaColors.mutedSlate,
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () => _showAiAssistantSheet(initialTab: 0),
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: PollivaColors.brandGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: PollivaColors.pureWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: PollivaColors.pureWhite,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Poll Assistant',
                            style: TextStyle(
                              color: PollivaColors.pureWhite,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Generate questions, suggest options & improve clarity',
                            style: TextStyle(
                              color: PollivaColors.pureWhite,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: PollivaColors.pureWhite,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _showVoicePollSheet,
              style: OutlinedButton.styleFrom(
                foregroundColor: PollivaColors.royalPurple,
                backgroundColor: PollivaColors.pureWhite,
                side: const BorderSide(color: PollivaColors.borderViolet),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.mic_rounded),
              label: const Text(
                'Create Poll by Voice (தமிழ் / English)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Question',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: PollivaColors.inkIndigo,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _showAiAssistantSheet(initialTab: 2),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                          label: const Text('Improve'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _questionController,
                      maxLines: 2,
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
                    const SizedBox(height: 16),
                    Text(
                      'Description (optional)',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText:
                            'Add context, criteria, or background for voters...',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Options & Images',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: PollivaColors.inkIndigo,
                          ),
                        ),
                        const Spacer(),
                        if (_options.length < 6)
                          TextButton.icon(
                            onPressed: _addOption,
                            icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Add option'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _options.length; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (_options[i].imageUrl != null) ...[
                            OptionImageThumbnail(
                              imageUrl: _options[i].imageUrl!,
                              size: 44,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: TextFormField(
                              controller: _options[i].controller,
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
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () => _pickOptionImage(i),
                            tooltip: 'Attach option image',
                            icon: Icon(
                              _options[i].imageUrl != null
                                  ? Icons.image_rounded
                                  : Icons.add_photo_alternate_outlined,
                              color: _options[i].imageUrl != null
                                  ? PollivaColors.electricBlue
                                  : PollivaColors.royalPurple,
                            ),
                          ),
                          if (_options.length > 2)
                            IconButton(
                              onPressed: () => _removeOption(i),
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                                color: PollivaColors.mutedSlate,
                              ),
                            ),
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
                      children: [
                        ...categories.map((category) {
                          final isSelected =
                              !_useCustomCategory && _selectedCategory == category;
                          return ChoiceChip(
                            selected: isSelected,
                            onSelected: (_) => setState(() {
                              _useCustomCategory = false;
                              _selectedCategory = category;
                            }),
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
                        }),
                        ChoiceChip(
                          selected: _useCustomCategory,
                          onSelected: (_) =>
                              setState(() => _useCustomCategory = true),
                          avatar: Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: _useCustomCategory
                                ? PollivaColors.pureWhite
                                : PollivaColors.electricBlue,
                          ),
                          label: const Text('Custom'),
                          showCheckmark: false,
                          selectedColor: PollivaColors.electricBlue,
                          backgroundColor: PollivaColors.mistViolet,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _useCustomCategory
                                ? PollivaColors.pureWhite
                                : PollivaColors.inkIndigo,
                          ),
                        ),
                      ],
                    ),
                    if (_useCustomCategory) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _customCategoryController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Custom Category Name',
                          hintText: 'e.g. Hackathon, Photography, Sports',
                          prefixIcon: Icon(
                            Icons.label_outline_rounded,
                            color: PollivaColors.electricBlue,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      'Community Scope',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CommunityScope.values
                          .where((s) => s != CommunityScope.all)
                          .map((scope) {
                        final isSelected = _selectedScope == scope;
                        return ChoiceChip(
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedScope = scope),
                          label: Text(scope.label),
                          showCheckmark: false,
                          selectedColor: PollivaColors.royalPurple,
                          backgroundColor: PollivaColors.mistViolet,
                          labelStyle: TextStyle(
                            fontSize: 12,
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
                      'Deadline',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._durationPresets.entries.map((entry) {
                          final isSelected =
                              _selectedPresetDuration == entry.key;
                          return ChoiceChip(
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                _selectedPresetDuration = entry.key;
                                _deadline = DateTime.now().add(entry.value);
                              });
                            },
                            label: Text(entry.key),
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
                        }),
                        ActionChip(
                          onPressed: _pickCustomDeadline,
                          avatar: const Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: PollivaColors.royalPurple,
                          ),
                          label: const Text('Pick Date & Time'),
                          backgroundColor:
                              _selectedPresetDuration == 'custom'
                                  ? PollivaColors.softViolet
                                  : PollivaColors.pureWhite,
                          side: const BorderSide(
                            color: PollivaColors.borderViolet,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Closes: ${_formatDeadline(_deadline)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: PollivaColors.royalPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: PollivaColors.borderViolet),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Allow Anonymous Voting',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      subtitle: const Text(
                        'Voters can hide their identity from others',
                        style: TextStyle(
                          fontSize: 12,
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                      value: _allowAnonymous,
                      activeTrackColor: PollivaColors.royalPurple,
                      onChanged: (v) => setState(() => _allowAnonymous = v),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Post Poll Anonymously',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.inkIndigo,
                        ),
                      ),
                      subtitle: const Text(
                        'Show creator as Anonymous instead of your name',
                        style: TextStyle(
                          fontSize: 12,
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                      value: _anonymousHost,
                      activeTrackColor: PollivaColors.electricBlue,
                      onChanged: (v) => setState(() => _anonymousHost = v),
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
