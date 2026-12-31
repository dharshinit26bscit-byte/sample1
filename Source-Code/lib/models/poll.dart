import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Local community scope for discovering nearby and relevant polls.
enum CommunityScope {
  all('All Scopes', Icons.public_rounded),
  neighbourhood('Neighbourhood', Icons.home_work_outlined),
  city('City', Icons.location_city_rounded),
  college('College', Icons.school_outlined),
  localCommunity('Local Community', Icons.groups_outlined);

  const CommunityScope(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Categories available for Polliva polls.
enum PollCategory {
  all('All', Icons.auto_awesome_rounded),
  tech('Tech', Icons.memory_rounded),
  design('Design', Icons.palette_outlined),
  campus('Campus', Icons.school_outlined),
  product('Product', Icons.rocket_launch_outlined),
  lifestyle('Lifestyle', Icons.coffee_outlined);

  const PollCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Draft input for creating a poll option with an optional image.
class PollOptionDraft {
  const PollOptionDraft({
    required this.label,
    this.imageUrl,
  });

  final String label;
  final String? imageUrl;
}

/// A single selectable choice inside a [Poll].
class PollOption {
  const PollOption({
    required this.id,
    required this.label,
    required this.votes,
    this.imageUrl,
  });

  final String id;
  final String label;
  final int votes;
  final String? imageUrl;

  PollOption copyWith({
    String? id,
    String? label,
    int? votes,
    String? imageUrl,
  }) {
    return PollOption(
      id: id ?? this.id,
      label: label ?? this.label,
      votes: votes ?? this.votes,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// Geographic coordinates and label for location-based polls.
class PollLocation {
  const PollLocation({
    required this.latitude,
    required this.longitude,
    required this.placeName,
    this.region = '',
  });

  final double latitude;
  final double longitude;
  final String placeName;
  final String region;

  Map<String, dynamic> toMap() => {
        'latitude': latitude,
        'longitude': longitude,
        'placeName': placeName,
        'region': region,
      };

  factory PollLocation.fromMap(Map<String, dynamic> map) => PollLocation(
        latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
        placeName: map['placeName'] as String? ?? 'Unknown Location',
        region: map['region'] as String? ?? '',
      );
}

/// A comment or nested reply in a poll's discussion section.
class PollComment {
  const PollComment({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.text,
    required this.timeAgo,
    this.sharedOptionLabel,
    this.likes = 0,
    this.isLiked = false,
    this.helpfulCount = 0,
    this.isHelpful = false,
    this.replies = const [],
  });

  final String id;
  final String authorName;
  final String authorHandle;
  final String text;
  final String timeAgo;
  final String? sharedOptionLabel;
  final int likes;
  final bool isLiked;
  final int helpfulCount;
  final bool isHelpful;
  final List<PollComment> replies;

  PollComment copyWith({
    int? likes,
    bool? isLiked,
    int? helpfulCount,
    bool? isHelpful,
    List<PollComment>? replies,
  }) {
    return PollComment(
      id: id,
      authorName: authorName,
      authorHandle: authorHandle,
      text: text,
      timeAgo: timeAgo,
      sharedOptionLabel: sharedOptionLabel,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isHelpful: isHelpful ?? this.isHelpful,
      replies: replies ?? this.replies,
    );
  }
}

/// Represents a live community poll in Polliva.
class Poll {
  const Poll({
    required this.id,
    required this.question,
    this.description = '',
    required this.authorName,
    required this.authorHandle,
    required this.category,
    this.customCategory,
    this.communityScope = CommunityScope.localCommunity,
    required this.timeRemaining,
    this.deadline,
    required this.options,
    this.comments = const [],
    this.location,
    this.selectedOptionId,
    this.allowAnonymous = true,
    this.votedAnonymously = false,
    this.anonymousVotesCount = 0,
    this.isBookmarked = false,
    this.isFeatured = false,
    this.createdByMe = false,
  });

  final String id;
  final String question;
  final String description;
  final String authorName;
  final String authorHandle;
  final PollCategory category;
  final String? customCategory;
  final CommunityScope communityScope;
  final String timeRemaining;
  final DateTime? deadline;
  final List<PollOption> options;
  final List<PollComment> comments;
  final PollLocation? location;
  final String? selectedOptionId;
  final bool allowAnonymous;
  final bool votedAnonymously;
  final int anonymousVotesCount;
  final bool isBookmarked;
  final bool isFeatured;
  final bool createdByMe;

  String get categoryLabel =>
      (customCategory != null && customCategory!.trim().isNotEmpty)
          ? customCategory!.trim()
          : category.label;

  bool get isClosed =>
      deadline != null && !deadline!.isAfter(DateTime.now());

  Duration get remainingDuration {
    if (deadline == null) return Duration.zero;
    final diff = deadline!.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  String formatCountdown([DateTime? reference]) {
    if (deadline == null) return timeRemaining;
    final now = reference ?? DateTime.now();
    final diff = deadline!.difference(now);
    if (diff.isNegative || diff == Duration.zero) return 'Closed';

    final days = diff.inDays;
    final hours = diff.inHours.remainder(24).toString().padLeft(2, '0');
    final mins = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = diff.inSeconds.remainder(60).toString().padLeft(2, '0');

    if (days >= 1) {
      return '${days}d ${hours}h ${mins}m';
    }
    return '${hours}h ${mins}m ${secs}s';
  }

  String get deadlineLabel => formatCountdown();

  int get totalVotes => options.fold<int>(0, (sum, item) => sum + item.votes);

  int get totalCommentCount => comments.fold<int>(
        0,
        (sum, comment) => sum + 1 + comment.replies.length,
      );

  bool get hasVoted => selectedOptionId != null;

  double percentageFor(PollOption option) {
    if (totalVotes == 0) return 0;
    return option.votes / totalVotes;
  }

  /// Measures community agreement from 0 (evenly split) to 100 (unanimous)
  /// using normalized Shannon entropy across poll options.
  int get consensusScore {
    final total = totalVotes;
    final k = options.length;
    if (total == 0 || k < 2) return 0;

    var entropy = 0.0;
    for (final option in options) {
      if (option.votes <= 0) continue;
      final p = option.votes / total;
      entropy -= p * math.log(p);
    }
    final maxEntropy = math.log(k);
    if (maxEntropy <= 0) return 0;
    final normalized = (1.0 - (entropy / maxEntropy)).clamp(0.0, 1.0);
    return (normalized * 100).round();
  }

  String get consensusLabel {
    if (totalVotes == 0) return 'Awaiting Votes';
    final score = consensusScore;
    if (score >= 80) return 'Strong Consensus';
    if (score >= 55) return 'Growing Agreement';
    if (score >= 30) return 'Mixed Views';
    return 'Divided / Split';
  }

  PollOption? get leadingOption {
    if (options.isEmpty) return null;
    return options.reduce((a, b) => a.votes >= b.votes ? a : b);
  }

  Poll copyWith({
    String? id,
    String? question,
    String? description,
    String? authorName,
    String? authorHandle,
    PollCategory? category,
    String? customCategory,
    CommunityScope? communityScope,
    String? timeRemaining,
    DateTime? deadline,
    List<PollOption>? options,
    List<PollComment>? comments,
    PollLocation? location,
    String? selectedOptionId,
    bool clearSelectedOption = false,
    bool? allowAnonymous,
    bool? votedAnonymously,
    int? anonymousVotesCount,
    bool? isBookmarked,
    bool? isFeatured,
    bool? createdByMe,
  }) {
    return Poll(
      id: id ?? this.id,
      question: question ?? this.question,
      description: description ?? this.description,
      authorName: authorName ?? this.authorName,
      authorHandle: authorHandle ?? this.authorHandle,
      category: category ?? this.category,
      customCategory: customCategory ?? this.customCategory,
      communityScope: communityScope ?? this.communityScope,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      deadline: deadline ?? this.deadline,
      options: options ?? this.options,
      comments: comments ?? this.comments,
      location: location ?? this.location,
      selectedOptionId:
          clearSelectedOption ? null : (selectedOptionId ?? this.selectedOptionId),
      allowAnonymous: allowAnonymous ?? this.allowAnonymous,
      votedAnonymously: votedAnonymously ?? this.votedAnonymously,
      anonymousVotesCount: anonymousVotesCount ?? this.anonymousVotesCount,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isFeatured: isFeatured ?? this.isFeatured,
      createdByMe: createdByMe ?? this.createdByMe,
    );
  }
}
