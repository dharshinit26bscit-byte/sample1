import 'package:flutter/material.dart';

/// Four civic pillars on the Polliva Community Decision Board.
enum DecisionTopic {
  all('All Topics', Icons.dashboard_outlined),
  localProblem('Local Problems', Icons.report_problem_outlined),
  publicFacility('Public Facilities', Icons.account_balance_outlined),
  communityEvent('Community Events', Icons.event_available_outlined),
  improvement('Improvements', Icons.tips_and_updates_outlined);

  const DecisionTopic(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum DecisionVote { support, oppose }

/// Represents a community decision proposal members can vote on.
class CommunityDecision {
  const CommunityDecision({
    required this.id,
    required this.title,
    required this.description,
    required this.topic,
    required this.locationLabel,
    required this.authorName,
    required this.statusLabel,
    required this.supportVotes,
    required this.opposeVotes,
    this.myVote,
  });

  final String id;
  final String title;
  final String description;
  final DecisionTopic topic;
  final String locationLabel;
  final String authorName;
  final String statusLabel;
  final int supportVotes;
  final int opposeVotes;
  final DecisionVote? myVote;

  int get totalVotes => supportVotes + opposeVotes;

  double get supportRatio =>
      totalVotes == 0 ? 0.5 : (supportVotes / totalVotes).clamp(0.0, 1.0);

  CommunityDecision copyWith({
    int? supportVotes,
    int? opposeVotes,
    DecisionVote? myVote,
    bool clearVote = false,
  }) {
    return CommunityDecision(
      id: id,
      title: title,
      description: description,
      topic: topic,
      locationLabel: locationLabel,
      authorName: authorName,
      statusLabel: statusLabel,
      supportVotes: supportVotes ?? this.supportVotes,
      opposeVotes: opposeVotes ?? this.opposeVotes,
      myVote: clearVote ? null : (myVote ?? this.myVote),
    );
  }
}
