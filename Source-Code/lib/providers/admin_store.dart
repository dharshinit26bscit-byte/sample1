import 'package:flutter/material.dart';

class AdminUserRecord {
  const AdminUserRecord({
    required this.id,
    required this.name,
    required this.handle,
    required this.role,
    required this.trustScore,
    this.isSuspended = false,
  });

  final String id;
  final String name;
  final String handle;
  final String role;
  final int trustScore;
  final bool isSuspended;

  AdminUserRecord copyWith({String? role, bool? isSuspended}) {
    return AdminUserRecord(
      id: id,
      name: name,
      handle: handle,
      role: role ?? this.role,
      trustScore: trustScore,
      isSuspended: isSuspended ?? this.isSuspended,
    );
  }
}

class ReportedPollItem {
  const ReportedPollItem({
    required this.id,
    required this.pollId,
    required this.question,
    required this.reason,
    required this.reportCount,
    this.status = 'Pending',
  });

  final String id;
  final String pollId;
  final String question;
  final String reason;
  final int reportCount;
  final String status; // 'Pending', 'Approved', 'Removed'

  ReportedPollItem copyWith({String? status}) {
    return ReportedPollItem(
      id: id,
      pollId: pollId,
      question: question,
      reason: reason,
      reportCount: reportCount,
      status: status ?? this.status,
    );
  }
}

class AdminActivityEvent {
  const AdminActivityEvent({
    required this.title,
    required this.detail,
    required this.timeAgo,
  });

  final String title;
  final String detail;
  final String timeAgo;
}

/// Manages Admin Dashboard state: users, reported polls, moderation logs, and activity.
class AdminStore extends ChangeNotifier {
  final List<AdminUserRecord> _users = [
    const AdminUserRecord(
      id: 'u1',
      name: 'Aarav Mehta',
      handle: '@aarav_ux',
      role: 'Moderator',
      trustScore: 92,
    ),
    const AdminUserRecord(
      id: 'u2',
      name: 'Priya Nair',
      handle: '@priya_dev',
      role: 'Member',
      trustScore: 86,
    ),
    const AdminUserRecord(
      id: 'u3',
      name: 'Maya Lin',
      handle: '@maya_ui',
      role: 'Member',
      trustScore: 79,
    ),
    const AdminUserRecord(
      id: 'u4',
      name: 'Rohan S',
      handle: '@rohan_dev',
      role: 'Member',
      trustScore: 68,
    ),
  ];

  final List<ReportedPollItem> _reports = [
    const ReportedPollItem(
      id: 'rep_1',
      pollId: 'p2',
      question: 'Preferred state management for medium Flutter apps in 2026?',
      reason: 'Rapid-burst voting spike detected',
      reportCount: 2,
    ),
    const ReportedPollItem(
      id: 'rep_2',
      pollId: 'p5',
      question: 'Go-to focus drink during late-night builds?',
      reason: 'Duplicate topic submitted in Lifestyle',
      reportCount: 1,
    ),
  ];

  final List<AdminActivityEvent> _activityLog = [
    const AdminActivityEvent(
      title: 'Poll Verified',
      detail: 'Integrity check passed for "Which UI theme feels cleanest?"',
      timeAgo: '4m ago',
    ),
    const AdminActivityEvent(
      title: 'New Discussion Reply',
      detail: '@rohan_dev replied in Design thread',
      timeAgo: '9m ago',
    ),
    const AdminActivityEvent(
      title: 'Location Synced',
      detail: '5 geo-polls synced with Firestore location index',
      timeAgo: '24m ago',
    ),
  ];

  List<AdminUserRecord> get users => List.unmodifiable(_users);
  List<ReportedPollItem> get reports => List.unmodifiable(_reports);
  List<AdminActivityEvent> get activityLog => List.unmodifiable(_activityLog);

  int get pendingReportCount =>
      _reports.where((r) => r.status == 'Pending').length;

  void toggleUserSuspension(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final user = _users[idx];
    final next = !user.isSuspended;
    _users[idx] = user.copyWith(isSuspended: next);
    _log(
      next ? 'User Suspended' : 'User Restored',
      '${user.name} (${user.handle}) ${next ? 'suspended' : 'restored'} by admin.',
    );
    notifyListeners();
  }

  void toggleModeratorRole(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final user = _users[idx];
    final nextRole = user.role == 'Moderator' ? 'Member' : 'Moderator';
    _users[idx] = user.copyWith(role: nextRole);
    _log('Role Updated', '${user.name} set to $nextRole.');
    notifyListeners();
  }

  void approveReport(String reportId) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return;
    _reports[idx] = _reports[idx].copyWith(status: 'Approved');
    _log('Report Dismissed', 'Approved "${_reports[idx].question}".');
    notifyListeners();
  }

  void markReportRemoved(String reportId) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return;
    _reports[idx] = _reports[idx].copyWith(status: 'Removed');
    _log('Poll Removed', 'Removed "${_reports[idx].question}".');
    notifyListeners();
  }

  void logEvent(String title, String detail) {
    _log(title, detail);
    notifyListeners();
  }

  void _log(String title, String detail) {
    _activityLog.insert(
      0,
      AdminActivityEvent(title: title, detail: detail, timeAgo: 'Just now'),
    );
  }
}
