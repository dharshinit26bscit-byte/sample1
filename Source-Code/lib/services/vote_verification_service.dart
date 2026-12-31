import '../models/poll.dart';

/// Audit record for a single vote or blocked duplicate attempt.
class VoteAuditEvent {
  const VoteAuditEvent({
    required this.pollId,
    required this.voterKey,
    required this.timestamp,
    required this.isDuplicateBlocked,
    required this.isRapidBurst,
  });

  final String pollId;
  final String voterKey;
  final DateTime timestamp;
  final bool isDuplicateBlocked;
  final bool isRapidBurst;
}

/// Reliability and anomaly report for a [Poll].
class PollReliabilityReport {
  const PollReliabilityReport({
    required this.reliabilityScore,
    required this.statusLabel,
    required this.duplicateAttemptsBlocked,
    required this.rapidBurstEvents,
    required this.unusualSkewDetected,
    required this.findings,
  });

  final int reliabilityScore;
  final String statusLabel;
  final int duplicateAttemptsBlocked;
  final int rapidBurstEvents;
  final bool unusualSkewDetected;
  final List<String> findings;

  bool get isFlagged => reliabilityScore < 75;
}

/// Detects suspicious voting patterns, prevents duplicate votes,
/// and scores poll reliability.
class VoteVerificationService {
  final Map<String, Set<String>> _votedFingerprintsByPoll = {};
  final Map<String, DateTime> _lastVoteTimeByPoll = {};
  final List<VoteAuditEvent> _auditLog = [];

  List<VoteAuditEvent> eventsForPoll(String pollId) =>
      _auditLog.where((e) => e.pollId == pollId).toList();

  /// Checks whether [voterKey] is allowed to cast a vote on [pollId].
  /// Returns `true` if allowed, or `false` if blocked as a duplicate.
  bool validateAndRecordVote({
    required String pollId,
    required String voterKey,
    bool isOptionSwitch = false,
  }) {
    final now = DateTime.now();
    final voters = _votedFingerprintsByPoll.putIfAbsent(pollId, () => {});
    final lastTime = _lastVoteTimeByPoll[pollId];
    final isBurst =
        lastTime != null && now.difference(lastTime).inMilliseconds < 1500;

    if (!isOptionSwitch && voters.contains(voterKey)) {
      _auditLog.insert(
        0,
        VoteAuditEvent(
          pollId: pollId,
          voterKey: voterKey,
          timestamp: now,
          isDuplicateBlocked: true,
          isRapidBurst: isBurst,
        ),
      );
      return false;
    }

    voters.add(voterKey);
    _lastVoteTimeByPoll[pollId] = now;
    _auditLog.insert(
      0,
      VoteAuditEvent(
        pollId: pollId,
        voterKey: voterKey,
        timestamp: now,
        isDuplicateBlocked: false,
        isRapidBurst: isBurst,
      ),
    );
    return true;
  }

  /// Generates a reliability & suspicious-pattern report for [poll].
  PollReliabilityReport evaluatePoll(Poll poll) {
    final events = eventsForPoll(poll.id);
    final duplicateBlocks = events.where((e) => e.isDuplicateBlocked).length;
    final burstEvents = events.where((e) => e.isRapidBurst).length;

    final leading = poll.leadingOption;
    final leadingShare = (leading != null && poll.totalVotes > 0)
        ? poll.percentageFor(leading)
        : 0.0;
    final unusualSkew = poll.totalVotes >= 20 && leadingShare >= 0.90;

    var score = 98;
    final findings = <String>[];

    if (duplicateBlocks > 0) {
      score -= (duplicateBlocks * 10).clamp(0, 30);
      findings.add(
        'Blocked $duplicateBlocks duplicate vote ${duplicateBlocks == 1 ? 'attempt' : 'attempts'} from repeat fingerprints.',
      );
    } else {
      findings.add('No duplicate votes detected; 1-person-1-vote guard active.');
    }

    if (burstEvents > 0) {
      score -= (burstEvents * 8).clamp(0, 25);
      findings.add(
        'Detected $burstEvents rapid-burst vote ${burstEvents == 1 ? 'event' : 'events'} (<1.5s interval).',
      );
    } else {
      findings.add('Vote velocity is organic with no bot-like spikes.');
    }

    if (unusualSkew) {
      score -= 15;
      findings.add(
        'High concentration (${(leadingShare * 100).round()}% on one option) flagged for review.',
      );
    } else {
      findings.add('Option distribution is within healthy community variance.');
    }

    final clamped = score.clamp(25, 100);
    final status = clamped >= 85
        ? 'Verified Reliable'
        : clamped >= 65
            ? 'Monitoring'
            : 'Flagged Activity';

    return PollReliabilityReport(
      reliabilityScore: clamped,
      statusLabel: status,
      duplicateAttemptsBlocked: duplicateBlocks,
      rapidBurstEvents: burstEvents,
      unusualSkewDetected: unusualSkew,
      findings: findings,
    );
  }
}
