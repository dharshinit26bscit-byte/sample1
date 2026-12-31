import 'package:flutter/material.dart';

import '../models/poll.dart';

/// In-memory state store managing polls, voting, bookmarks, and filtering.
class PollStore extends ChangeNotifier {
  PollStore() : _polls = _initialPolls();

  final List<Poll> _polls;
  PollCategory _selectedCategory = PollCategory.all;
  String _searchQuery = '';

  List<Poll> get allPolls => List.unmodifiable(_polls);
  PollCategory get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Poll get featuredPoll => _polls.firstWhere(
        (poll) => poll.isFeatured,
        orElse: () => _polls.first,
      );

  List<Poll> get filteredPolls {
    final query = _searchQuery.trim().toLowerCase();
    return _polls.where((poll) {
      final matchesCategory = _selectedCategory == PollCategory.all ||
          poll.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          poll.question.toLowerCase().contains(query) ||
          poll.authorName.toLowerCase().contains(query) ||
          poll.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<Poll> get votedPolls =>
      _polls.where((poll) => poll.hasVoted).toList();

  List<Poll> get bookmarkedPolls =>
      _polls.where((poll) => poll.isBookmarked).toList();

  List<Poll> get createdPolls =>
      _polls.where((poll) => poll.createdByMe).toList();

  void setCategory(PollCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Casts or switches the user's vote on [pollId] for [optionId].
  void vote(String pollId, String optionId) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final poll = _polls[index];
    final previousOptionId = poll.selectedOptionId;
    if (previousOptionId == optionId) return;

    final updatedOptions = poll.options.map((option) {
      if (option.id == previousOptionId) {
        return option.copyWith(votes: option.votes > 0 ? option.votes - 1 : 0);
      }
      if (option.id == optionId) {
        return option.copyWith(votes: option.votes + 1);
      }
      return option;
    }).toList();

    _polls[index] = poll.copyWith(
      options: updatedOptions,
      selectedOptionId: optionId,
    );
    notifyListeners();
  }

  void toggleBookmark(String pollId) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;
    final poll = _polls[index];
    _polls[index] = poll.copyWith(isBookmarked: !poll.isBookmarked);
    notifyListeners();
  }

  void createPoll({
    required String question,
    required PollCategory category,
    required List<String> optionLabels,
    required String durationLabel,
  }) {
    final id = 'poll_${DateTime.now().millisecondsSinceEpoch}';
    final options = <PollOption>[
      for (var i = 0; i < optionLabels.length; i++)
        PollOption(
          id: '${id}_opt_$i',
          label: optionLabels[i],
          votes: 0,
        ),
    ];

    final newPoll = Poll(
      id: id,
      question: question,
      authorName: 'You',
      authorHandle: '@you',
      category: category,
      timeRemaining: '$durationLabel left',
      options: options,
      createdByMe: true,
    );

    _polls.insert(0, newPoll);
    _selectedCategory = PollCategory.all;
    notifyListeners();
  }

  static List<Poll> _initialPolls() => [
        const Poll(
          id: 'p1',
          question: 'Which UI theme feels cleanest for mobile productivity apps?',
          authorName: 'Aarav Mehta',
          authorHandle: '@aarav_ux',
          category: PollCategory.design,
          timeRemaining: '14h left',
          isFeatured: true,
          isBookmarked: true,
          options: [
            PollOption(id: 'p1_o1', label: 'Violet & Crisp White', votes: 184),
            PollOption(id: 'p1_o2', label: 'Royal Blue Glass', votes: 126),
            PollOption(id: 'p1_o3', label: 'Minimal Monochrome', votes: 68),
          ],
        ),
        const Poll(
          id: 'p2',
          question: 'Preferred state management for medium Flutter apps in 2026?',
          authorName: 'Priya Nair',
          authorHandle: '@priya_dev',
          category: PollCategory.tech,
          timeRemaining: '2d left',
          options: [
            PollOption(id: 'p2_o1', label: 'Riverpod', votes: 215),
            PollOption(id: 'p2_o2', label: 'ChangeNotifier / Provider', votes: 142),
            PollOption(id: 'p2_o3', label: 'Bloc / Cubit', votes: 118),
            PollOption(id: 'p2_o4', label: 'Signals', votes: 64),
          ],
        ),
        const Poll(
          id: 'p3',
          question: 'Best time slot for Friday design & code sprint?',
          authorName: 'KPR Tech Club',
          authorHandle: '@kpr_builders',
          category: PollCategory.campus,
          timeRemaining: '6h left',
          options: [
            PollOption(id: 'p3_o1', label: '10:00 AM – 12:30 PM', votes: 92),
            PollOption(id: 'p3_o2', label: '2:00 PM – 4:30 PM', votes: 149),
            PollOption(id: 'p3_o3', label: '5:00 PM – 7:00 PM', votes: 43),
          ],
        ),
        const Poll(
          id: 'p4',
          question: 'Which feature should Polliva ship next?',
          authorName: 'Polliva Team',
          authorHandle: '@polliva',
          category: PollCategory.product,
          timeRemaining: '5d left',
          options: [
            PollOption(id: 'p4_o1', label: 'Live QR code poll sharing', votes: 310),
            PollOption(id: 'p4_o2', label: 'Anonymous team mode', votes: 245),
            PollOption(id: 'p4_o3', label: 'Scheduled poll closing', votes: 129),
          ],
        ),
        const Poll(
          id: 'p5',
          question: 'Go-to focus drink during late-night builds?',
          authorName: 'Neha Verma',
          authorHandle: '@neha_v',
          category: PollCategory.lifestyle,
          timeRemaining: '1d left',
          options: [
            PollOption(id: 'p5_o1', label: 'Iced Americano', votes: 112),
            PollOption(id: 'p5_o2', label: 'Masala Chai', votes: 196),
            PollOption(id: 'p5_o3', label: 'Matcha Latte', votes: 74),
          ],
        ),
      ];
}
