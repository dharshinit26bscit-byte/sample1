import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../services/firestore_location_service.dart';
import '../services/polliva_backend_service.dart';
import '../services/vote_verification_service.dart';

/// In-memory state store managing polls, voting, bookmarks, custom categories,
/// filtering, and real-time vote updates.
class PollStore extends ChangeNotifier {
  PollStore() : _polls = _initialPolls();

  final List<Poll> _polls;
  final List<String> _customCategories = [];
  final FirestoreLocationService _locationService = FirestoreLocationService();
  final PollivaBackendService _backendService = PollivaBackendService();
  final VoteVerificationService _verificationService =
      VoteVerificationService();
  final Random _random = Random();
  Timer? _liveTimer;
  bool _liveUpdatesEnabled = false;
  PollCategory _selectedCategory = PollCategory.all;
  CommunityScope _selectedScope = CommunityScope.all;
  String? _selectedCustomCategory;
  String _searchQuery = '';

  List<Poll> get allPolls => List.unmodifiable(_polls);
  List<String> get customCategories => List.unmodifiable(_customCategories);
  bool get liveUpdatesEnabled => _liveUpdatesEnabled;
  PollCategory get selectedCategory => _selectedCategory;
  CommunityScope get selectedScope => _selectedScope;
  String? get selectedCustomCategory => _selectedCustomCategory;
  String get searchQuery => _searchQuery;

  Future<void> initialize() async {
    final loaded = await _backendService.loadPolls();
    if (loaded.isNotEmpty) {
      _polls
        ..clear()
        ..addAll(loaded);
      notifyListeners();
    }
  }

  void _syncPolls() {
    _backendService.savePolls(_polls);
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }

  /// Toggles real-time incoming vote simulation on active polls.
  void setLiveUpdates(bool enabled) {
    if (_liveUpdatesEnabled == enabled) return;
    _liveUpdatesEnabled = enabled;
    _liveTimer?.cancel();
    if (enabled) {
      _liveTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => _simulateIncomingVote(),
      );
    }
    notifyListeners();
  }

  void _simulateIncomingVote() {
    if (_polls.isEmpty) return;
    final pollIndex = _random.nextInt(_polls.length);
    final poll = _polls[pollIndex];
    if (poll.options.isEmpty) return;

    final optionIndex = _random.nextInt(poll.options.length);
    final updatedOptions = <PollOption>[
      for (var i = 0; i < poll.options.length; i++)
        i == optionIndex
            ? poll.options[i].copyWith(votes: poll.options[i].votes + 1)
            : poll.options[i],
    ];

    _polls[pollIndex] = poll.copyWith(
      options: updatedOptions,
      anonymousVotesCount: poll.allowAnonymous && _random.nextBool()
          ? poll.anonymousVotesCount + 1
          : poll.anonymousVotesCount,
    );
    notifyListeners();
  }

  /// Triggers an immediate live vote tick (useful for instant feedback/testing).
  void simulateVoteTick() => _simulateIncomingVote();

  Poll get featuredPoll => _polls.firstWhere(
        (poll) => poll.isFeatured,
        orElse: () => _polls.first,
      );

  List<Poll> get filteredPolls {
    final query = _searchQuery.trim().toLowerCase();
    return _polls.where((poll) {
      final matchesCategory = _selectedCustomCategory != null
          ? poll.categoryLabel.toLowerCase() ==
              _selectedCustomCategory!.toLowerCase()
          : (_selectedCategory == PollCategory.all ||
              (poll.customCategory == null &&
                  poll.category == _selectedCategory));

      final matchesScope = _selectedScope == CommunityScope.all ||
          poll.communityScope == _selectedScope;

      final matchesQuery = query.isEmpty ||
          poll.question.toLowerCase().contains(query) ||
          poll.description.toLowerCase().contains(query) ||
          poll.authorName.toLowerCase().contains(query) ||
          poll.categoryLabel.toLowerCase().contains(query) ||
          (poll.location?.placeName.toLowerCase().contains(query) ?? false);

      return matchesCategory && matchesScope && matchesQuery;
    }).toList();
  }

  List<Poll> get votedPolls => _polls.where((poll) => poll.hasVoted).toList();

  List<Poll> get bookmarkedPolls =>
      _polls.where((poll) => poll.isBookmarked).toList();

  List<Poll> get createdPolls =>
      _polls.where((poll) => poll.createdByMe).toList();

  /// Computes a composite trending score from votes, discussion, and interest.
  int trendingScore(Poll poll) {
    final debateBoost = poll.totalVotes > 0 ? (100 - poll.consensusScore) : 0;
    final featuredBoost = poll.isFeatured ? 60 : 0;
    return poll.totalVotes +
        (poll.totalCommentCount * 20) +
        debateBoost +
        featuredBoost;
  }

  /// Polls sorted by overall popularity, participation, and engagement.
  List<Poll> get trendingPolls {
    final sorted = [..._polls];
    sorted.sort((a, b) => trendingScore(b).compareTo(trendingScore(a)));
    return sorted;
  }

  void setCommunityScope(CommunityScope scope) {
    if (_selectedScope == scope) return;
    _selectedScope = scope;
    notifyListeners();
  }

  List<Poll> pollsForScope(CommunityScope scope) {
    if (scope == CommunityScope.all) return List.unmodifiable(_polls);
    return _polls.where((p) => p.communityScope == scope).toList();
  }

  void setCategory(PollCategory category) {
    _selectedCategory = category;
    _selectedCustomCategory = null;
    notifyListeners();
  }

  void setCustomCategoryFilter(String customCategory) {
    _selectedCustomCategory = customCategory;
    _selectedCategory = PollCategory.all;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void addCustomCategory(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    if (!_customCategories
        .any((c) => c.toLowerCase() == clean.toLowerCase())) {
      _customCategories.add(clean);
      notifyListeners();
    }
  }

  void removeCustomCategory(String name) {
    _customCategories.remove(name);
    if (_selectedCustomCategory == name) {
      _selectedCustomCategory = null;
    }
    notifyListeners();
  }

  void removePoll(String pollId) {
    _polls.removeWhere((p) => p.id == pollId);
    notifyListeners();
  }

  void removeComment({
    required String pollId,
    required String commentId,
  }) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;
    final poll = _polls[index];
    final updated = poll.comments
        .where((c) => c.id != commentId)
        .map(
          (c) => c.copyWith(
            replies: c.replies.where((r) => r.id != commentId).toList(),
          ),
        )
        .toList();
    _polls[index] = poll.copyWith(comments: updated);
    notifyListeners();
  }

  PollReliabilityReport reliabilityFor(Poll poll) =>
      _verificationService.evaluatePoll(poll);

  /// Attempts to record a vote for [voterKey] without switching options.
  /// Returns `false` if blocked as a duplicate and updates audit findings.
  bool recordVerifiedVoteOrBlockDuplicate(
    String pollId, {
    String voterKey = 'local_user',
  }) {
    final allowed = _verificationService.validateAndRecordVote(
      pollId: pollId,
      voterKey: voterKey,
      isOptionSwitch: false,
    );
    notifyListeners();
    return allowed;
  }

  /// Casts or switches the user's vote on [pollId] for [optionId].
  /// Prevents duplicate votes and records audit telemetry for reliability.
  void vote(
    String pollId,
    String optionId, {
    bool anonymous = false,
    String voterKey = 'local_user',
  }) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final poll = _polls[index];
    if (poll.isClosed) return;
    final previousOptionId = poll.selectedOptionId;
    final useAnonymous = anonymous && poll.allowAnonymous;
    if (previousOptionId == optionId && poll.votedAnonymously == useAnonymous) {
      _verificationService.validateAndRecordVote(
        pollId: pollId,
        voterKey: voterKey,
        isOptionSwitch: false,
      );
      notifyListeners();
      return;
    }

    final allowed = _verificationService.validateAndRecordVote(
      pollId: pollId,
      voterKey: voterKey,
      isOptionSwitch: previousOptionId != null,
    );
    if (!allowed) {
      notifyListeners();
      return;
    }

    final updatedOptions = poll.options.map((option) {
      if (previousOptionId != optionId && option.id == previousOptionId) {
        return option.copyWith(votes: option.votes > 0 ? option.votes - 1 : 0);
      }
      if (previousOptionId != optionId && option.id == optionId) {
        return option.copyWith(votes: option.votes + 1);
      }
      return option;
    }).toList();

    var anonCount = poll.anonymousVotesCount;
    if (previousOptionId == null && useAnonymous) {
      anonCount += 1;
    } else if (previousOptionId != null &&
        poll.votedAnonymously != useAnonymous) {
      anonCount = useAnonymous ? anonCount + 1 : (anonCount > 0 ? anonCount - 1 : 0);
    }

    _polls[index] = poll.copyWith(
      options: updatedOptions,
      selectedOptionId: optionId,
      votedAnonymously: useAnonymous,
      anonymousVotesCount: anonCount,
    );
    _syncPolls();
    notifyListeners();
  }

  void toggleBookmark(String pollId) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;
    final poll = _polls[index];
    _polls[index] = poll.copyWith(isBookmarked: !poll.isBookmarked);
    _syncPolls();
    notifyListeners();
  }

  /// Toggles anonymous mode on a specific poll's cast vote.
  void togglePollAnonymous(String pollId) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;
    final poll = _polls[index];
    if (!poll.allowAnonymous) return;
    final nextAnon = !poll.votedAnonymously;
    var count = poll.anonymousVotesCount;
    if (poll.hasVoted) {
      count = nextAnon ? count + 1 : (count > 0 ? count - 1 : 0);
    }
    _polls[index] = poll.copyWith(
      votedAnonymously: nextAnon,
      anonymousVotesCount: count,
    );
    _syncPolls();
    notifyListeners();
  }

  /// Adds a top-level discussion comment (optionally sharing a poll option).
  void addComment({
    required String pollId,
    required String text,
    String? sharedOptionLabel,
    String authorName = 'You',
    String authorHandle = '@you',
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final comment = PollComment(
      id: 'cmt_${DateTime.now().millisecondsSinceEpoch}',
      authorName: authorName,
      authorHandle: authorHandle,
      text: trimmed,
      timeAgo: 'Just now',
      sharedOptionLabel: sharedOptionLabel,
    );

    final poll = _polls[index];
    _polls[index] = poll.copyWith(comments: [comment, ...poll.comments]);
    notifyListeners();
  }

  /// Adds a reply under [parentCommentId] in [pollId].
  void addReply({
    required String pollId,
    required String parentCommentId,
    required String text,
    String? sharedOptionLabel,
    String authorName = 'You',
    String authorHandle = '@you',
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final reply = PollComment(
      id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
      authorName: authorName,
      authorHandle: authorHandle,
      text: trimmed,
      timeAgo: 'Just now',
      sharedOptionLabel: sharedOptionLabel,
    );

    final poll = _polls[index];
    final updatedComments = poll.comments.map((comment) {
      if (comment.id != parentCommentId) return comment;
      return comment.copyWith(replies: [...comment.replies, reply]);
    }).toList();

    _polls[index] = poll.copyWith(comments: updatedComments);
    notifyListeners();
  }

  /// Toggles like on either a top-level comment or a nested reply.
  void toggleCommentLike({
    required String pollId,
    required String commentId,
  }) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final poll = _polls[index];
    final updatedComments = poll.comments.map((comment) {
      if (comment.id == commentId) {
        final liked = !comment.isLiked;
        return comment.copyWith(
          isLiked: liked,
          likes: liked ? comment.likes + 1 : mathMaxZero(comment.likes - 1),
        );
      }
      final updatedReplies = comment.replies.map((reply) {
        if (reply.id != commentId) return reply;
        final liked = !reply.isLiked;
        return reply.copyWith(
          isLiked: liked,
          likes: liked ? reply.likes + 1 : mathMaxZero(reply.likes - 1),
        );
      }).toList();
      return comment.copyWith(replies: updatedReplies);
    }).toList();

    _polls[index] = poll.copyWith(comments: updatedComments);
    notifyListeners();
  }

  /// Marks or unmarks a comment/reply as helpful for Community Trust Score.
  void toggleCommentHelpful({
    required String pollId,
    required String commentId,
  }) {
    final index = _polls.indexWhere((p) => p.id == pollId);
    if (index == -1) return;

    final poll = _polls[index];
    final updatedComments = poll.comments.map((comment) {
      if (comment.id == commentId) {
        final marked = !comment.isHelpful;
        return comment.copyWith(
          isHelpful: marked,
          helpfulCount: marked
              ? comment.helpfulCount + 1
              : mathMaxZero(comment.helpfulCount - 1),
        );
      }
      final updatedReplies = comment.replies.map((reply) {
        if (reply.id != commentId) return reply;
        final marked = !reply.isHelpful;
        return reply.copyWith(
          isHelpful: marked,
          helpfulCount: marked
              ? reply.helpfulCount + 1
              : mathMaxZero(reply.helpfulCount - 1),
        );
      }).toList();
      return comment.copyWith(replies: updatedReplies);
    }).toList();

    _polls[index] = poll.copyWith(comments: updatedComments);
    notifyListeners();
  }

  static int mathMaxZero(int value) => value < 0 ? 0 : value;

  List<Poll> get geoPolls =>
      _polls.where((poll) => poll.location != null).toList();

  Future<bool> syncLocationToFirestore(Poll poll) async {
    final loc = poll.location;
    if (loc == null) return false;
    return _locationService.savePollLocation(
      pollId: poll.id,
      question: poll.question,
      category: poll.categoryLabel,
      location: loc,
      totalVotes: poll.totalVotes,
    );
  }

  Future<void> createPoll({
    required String question,
    String description = '',
    required PollCategory category,
    String? customCategory,
    required List<PollOptionDraft> optionDrafts,
    required DateTime deadline,
    bool allowAnonymous = true,
    bool anonymousHost = false,
    CommunityScope communityScope = CommunityScope.localCommunity,
    PollLocation? location,
    String authorName = 'You',
    String authorHandle = '@you',
  }) async {
    final id = 'poll_${DateTime.now().millisecondsSinceEpoch}';
    final options = <PollOption>[
      for (var i = 0; i < optionDrafts.length; i++)
        PollOption(
          id: '${id}_opt_$i',
          label: optionDrafts[i].label,
          votes: 0,
          imageUrl: optionDrafts[i].imageUrl,
        ),
    ];

    final cleanCustom = customCategory?.trim();
    if (cleanCustom != null &&
        cleanCustom.isNotEmpty &&
        !_customCategories
            .any((c) => c.toLowerCase() == cleanCustom.toLowerCase())) {
      _customCategories.add(cleanCustom);
    }

    final newPoll = Poll(
      id: id,
      question: question,
      description: description.trim(),
      authorName: anonymousHost ? 'Anonymous' : authorName,
      authorHandle: anonymousHost ? '@hidden' : authorHandle,
      category: category,
      customCategory:
          (cleanCustom != null && cleanCustom.isNotEmpty) ? cleanCustom : null,
      timeRemaining: '',
      deadline: deadline,
      allowAnonymous: allowAnonymous,
      communityScope: communityScope,
      location: location,
      options: options,
      createdByMe: true,
    );

    _polls.insert(0, newPoll);
    _selectedCategory = PollCategory.all;
    _selectedCustomCategory = null;
    _syncPolls();
    notifyListeners();
    if (location != null) {
      await syncLocationToFirestore(newPoll);
    }
  }

  static List<Poll> _initialPolls() {
    final now = DateTime.now();
    return [
      Poll(
        id: 'p1',
        question: 'Which UI theme feels cleanest for mobile productivity apps?',
        description:
            'Compare clarity, contrast, and daily readability across these three visual styles.',
        authorName: 'Aarav Mehta',
        authorHandle: '@aarav_ux',
        category: PollCategory.design,
        communityScope: CommunityScope.city,
        timeRemaining: '14h left',
        deadline: now.add(const Duration(hours: 14)),
        isFeatured: true,
        isBookmarked: true,
        anonymousVotesCount: 42,
        location: const PollLocation(
          latitude: 12.9716,
          longitude: 77.5946,
          placeName: 'Bengaluru Tech Hub',
          region: 'India',
        ),
        options: const [
          PollOption(
            id: 'p1_o1',
            label: 'Violet & Crisp White',
            votes: 184,
            imageUrl: 'preset:violet',
          ),
          PollOption(
            id: 'p1_o2',
            label: 'Royal Blue Glass',
            votes: 126,
            imageUrl: 'preset:blue',
          ),
          PollOption(
            id: 'p1_o3',
            label: 'Minimal Monochrome',
            votes: 68,
          ),
        ],
        comments: const [
          PollComment(
            id: 'c1',
            authorName: 'Maya Lin',
            authorHandle: '@maya_ui',
            text:
                'Violet + crisp white keeps cards super scannable without straining eyes.',
            timeAgo: '18m ago',
            sharedOptionLabel: 'Violet & Crisp White',
            likes: 14,
            replies: [
              PollComment(
                id: 'r1',
                authorName: 'Rohan S',
                authorHandle: '@rohan_dev',
                text:
                    'Agreed! Looking at the live results, it is leading by a wide margin too.',
                timeAgo: '9m ago',
                likes: 5,
              ),
            ],
          ),
        ],
      ),
      Poll(
        id: 'p2',
        question: 'Preferred state management for medium Flutter apps in 2026?',
        description:
            'Considering maintainability, testability, and onboarding speed for a 4-person team.',
        authorName: 'Priya Nair',
        authorHandle: '@priya_dev',
        category: PollCategory.tech,
        communityScope: CommunityScope.city,
        timeRemaining: '2d left',
        deadline: now.add(const Duration(days: 2)),
        location: const PollLocation(
          latitude: 37.7749,
          longitude: -122.4194,
          placeName: 'San Francisco Bay',
          region: 'USA',
        ),
        options: const [
          PollOption(id: 'p2_o1', label: 'Riverpod', votes: 215),
          PollOption(
            id: 'p2_o2',
            label: 'ChangeNotifier / Provider',
            votes: 142,
          ),
          PollOption(id: 'p2_o3', label: 'Bloc / Cubit', votes: 118),
          PollOption(id: 'p2_o4', label: 'Signals', votes: 64),
        ],
      ),
      Poll(
        id: 'p3',
        question: 'Best time slot for Friday design & code sprint?',
        authorName: 'KPR Tech Club',
        authorHandle: '@kpr_builders',
        category: PollCategory.campus,
        communityScope: CommunityScope.college,
        timeRemaining: '6h left',
        deadline: now.add(const Duration(hours: 6)),
        location: const PollLocation(
          latitude: 11.0168,
          longitude: 76.9558,
          placeName: 'Coimbatore Campus',
          region: 'India',
        ),
        options: const [
          PollOption(id: 'p3_o1', label: '10:00 AM – 12:30 PM', votes: 92),
          PollOption(id: 'p3_o2', label: '2:00 PM – 4:30 PM', votes: 149),
          PollOption(id: 'p3_o3', label: '5:00 PM – 7:00 PM', votes: 43),
        ],
      ),
      Poll(
        id: 'p4',
        question: 'Which feature should Polliva ship next?',
        authorName: 'Polliva Team',
        authorHandle: '@polliva',
        category: PollCategory.product,
        communityScope: CommunityScope.localCommunity,
        timeRemaining: '5d left',
        deadline: now.add(const Duration(days: 5)),
        location: const PollLocation(
          latitude: 51.5072,
          longitude: -0.1276,
          placeName: 'London Innovation District',
          region: 'UK',
        ),
        options: const [
          PollOption(
            id: 'p4_o1',
            label: 'Live QR code poll sharing',
            votes: 310,
            imageUrl: 'preset:qr',
          ),
          PollOption(id: 'p4_o2', label: 'Anonymous team mode', votes: 245),
          PollOption(id: 'p4_o3', label: 'Scheduled poll closing', votes: 129),
        ],
      ),
      Poll(
        id: 'p5',
        question: 'Go-to focus drink during late-night builds?',
        authorName: 'Neha Verma',
        authorHandle: '@neha_v',
        category: PollCategory.lifestyle,
        communityScope: CommunityScope.neighbourhood,
        timeRemaining: '1d left',
        deadline: now.add(const Duration(days: 1)),
        location: const PollLocation(
          latitude: 35.6762,
          longitude: 139.6503,
          placeName: 'Shibuya Crossing',
          region: 'Japan',
        ),
        options: const [
          PollOption(id: 'p5_o1', label: 'Iced Americano', votes: 112),
          PollOption(id: 'p5_o2', label: 'Masala Chai', votes: 196),
          PollOption(id: 'p5_o3', label: 'Matcha Latte', votes: 74),
        ],
      ),
    ];
  }
}
