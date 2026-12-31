import 'package:flutter/material.dart';

import '../models/community_decision.dart';

/// State store for Polliva's Community Decision Board.
class DecisionBoardStore extends ChangeNotifier {
  DecisionBoardStore() : _items = _initialDecisions();

  final List<CommunityDecision> _items;
  DecisionTopic _selectedTopic = DecisionTopic.all;

  DecisionTopic get selectedTopic => _selectedTopic;

  List<CommunityDecision> get filteredDecisions {
    if (_selectedTopic == DecisionTopic.all) {
      return List.unmodifiable(_items);
    }
    return _items.where((d) => d.topic == _selectedTopic).toList();
  }

  int get totalCount => _items.length;

  void setTopic(DecisionTopic topic) {
    if (_selectedTopic == topic) return;
    _selectedTopic = topic;
    notifyListeners();
  }

  void castVote(String decisionId, DecisionVote vote) {
    final index = _items.indexWhere((d) => d.id == decisionId);
    if (index == -1) return;

    final item = _items[index];
    if (item.myVote == vote) return;

    var support = item.supportVotes;
    var oppose = item.opposeVotes;

    if (item.myVote == DecisionVote.support && support > 0) support -= 1;
    if (item.myVote == DecisionVote.oppose && oppose > 0) oppose -= 1;

    if (vote == DecisionVote.support) {
      support += 1;
    } else {
      oppose += 1;
    }

    _items[index] = item.copyWith(
      supportVotes: support,
      opposeVotes: oppose,
      myVote: vote,
    );
    notifyListeners();
  }

  void addProposal({
    required String title,
    required String description,
    required DecisionTopic topic,
    required String locationLabel,
    String authorName = 'You',
  }) {
    final proposal = CommunityDecision(
      id: 'dec_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      topic: topic,
      locationLabel:
          locationLabel.trim().isEmpty ? 'Local Community' : locationLabel.trim(),
      authorName: authorName,
      statusLabel: 'Open for Vote',
      supportVotes: 1,
      opposeVotes: 0,
      myVote: DecisionVote.support,
    );

    _items.insert(0, proposal);
    _selectedTopic = DecisionTopic.all;
    notifyListeners();
  }

  static List<CommunityDecision> _initialDecisions() => [
        const CommunityDecision(
          id: 'd1',
          title: 'Fix streetlight outage & add crosswalk near North Gate',
          description:
              'Three streetlights have been dim for two weeks, creating poor visibility for evening pedestrians.',
          topic: DecisionTopic.localProblem,
          locationLabel: 'North Gate · Ward 4',
          authorName: 'Karthik R',
          statusLabel: 'Open for Vote',
          supportVotes: 148,
          opposeVotes: 12,
        ),
        const CommunityDecision(
          id: 'd2',
          title: 'Extend public library & study hall hours until 10:00 PM',
          description:
              'Keeping the main reading wing open later on weekdays would support students and remote workers.',
          topic: DecisionTopic.publicFacility,
          locationLabel: 'Central Library',
          authorName: 'Ananya S',
          statusLabel: 'Under Review',
          supportVotes: 214,
          opposeVotes: 29,
        ),
        const CommunityDecision(
          id: 'd3',
          title: 'Host Sunday Morning Park Clean-Up & Native Tree Drive',
          description:
              'Community volunteers gather at 7:30 AM with saplings, gloves, and refreshments provided.',
          topic: DecisionTopic.communityEvent,
          locationLabel: 'Botanical Park',
          authorName: 'Green Civic Club',
          statusLabel: 'Approved',
          supportVotes: 176,
          opposeVotes: 8,
        ),
        const CommunityDecision(
          id: 'd4',
          title: 'Install smart waste-sorting bins at bus & metro stops',
          description:
              'Color-coded dry/wet/recyclable bins with QR feedback to report full containers quickly.',
          topic: DecisionTopic.improvement,
          locationLabel: 'Transit Corridor',
          authorName: 'Meera K',
          statusLabel: 'Open for Vote',
          supportVotes: 192,
          opposeVotes: 34,
        ),
      ];
}
