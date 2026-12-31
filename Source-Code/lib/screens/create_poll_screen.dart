import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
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
