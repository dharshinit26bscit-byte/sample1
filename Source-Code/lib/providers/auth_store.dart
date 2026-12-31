import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/security_utils.dart';

/// Authenticated user model for Polliva.
class PollivaUser {
  const PollivaUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.provider,
    this.username = '',
    this.bio = 'Exploring live polls & community ideas.',
    this.avatarIndex = 0,
    this.interests = const ['Tech', 'Design', 'Product'],
    this.favoriteCategories = const ['Design', 'Tech'],
    this.preferredRegion = 'India',
    this.votingStreakDays = 1,
    this.isVerified = true,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String provider; // 'email', 'phone', 'google'
  final String username;
  final String bio;
  final int avatarIndex;
  final List<String> interests;
  final List<String> favoriteCategories;
  final String preferredRegion;
  final int votingStreakDays;
  final bool isVerified;

  String get handle {
    if (username.trim().isNotEmpty) {
      final clean = username.trim().replaceAll('@', '');
      return '@$clean';
    }
    final base = email.isNotEmpty
        ? email.split('@').first
        : name.toLowerCase().replaceAll(' ', '_');
    return '@$base';
  }

  PollivaUser copyWith({
    String? name,
    String? username,
    String? bio,
    int? avatarIndex,
    List<String>? interests,
    List<String>? favoriteCategories,
    String? preferredRegion,
    int? votingStreakDays,
  }) {
    return PollivaUser(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone,
      provider: provider,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      interests: interests ?? this.interests,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      preferredRegion: preferredRegion ?? this.preferredRegion,
      votingStreakDays: votingStreakDays ?? this.votingStreakDays,
      isVerified: isVerified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'provider': provider,
        'username': username,
        'bio': bio,
        'avatarIndex': avatarIndex,
        'interests': interests,
        'favoriteCategories': favoriteCategories,
        'preferredRegion': preferredRegion,
        'votingStreakDays': votingStreakDays,
        'isVerified': isVerified,
      };

  factory PollivaUser.fromJson(Map<String, dynamic> json) => PollivaUser(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Polliva User',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        provider: json['provider'] as String? ?? 'email',
        username: json['username'] as String? ?? '',
        bio: json['bio'] as String? ?? 'Exploring live polls & community ideas.',
        avatarIndex: json['avatarIndex'] as int? ?? 0,
        interests: (json['interests'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['Tech', 'Design', 'Product'],
        favoriteCategories: (json['favoriteCategories'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['Design', 'Tech'],
        preferredRegion: json['preferredRegion'] as String? ?? 'India',
        votingStreakDays: json['votingStreakDays'] as int? ?? 1,
        isVerified: json['isVerified'] as bool? ?? true,
      );
}

class _StoredCredential {
  const _StoredCredential({
    required this.user,
    required this.salt,
    required this.passwordHash,
  });

  final PollivaUser user;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'salt': salt,
        'passwordHash': passwordHash,
      };

  factory _StoredCredential.fromJson(Map<String, dynamic> json) =>
      _StoredCredential(
        user: PollivaUser.fromJson(json['user'] as Map<String, dynamic>),
        salt: json['salt'] as String,
        passwordHash: json['passwordHash'] as String,
      );
}

/// Pending OTP challenge awaiting verification.
class OtpChallenge {
  const OtpChallenge({
    required this.targetLabel,
    required this.code,
    required this.expiresAt,
    required this.pendingUser,
  });

  final String targetLabel;
  final String code;
  final DateTime expiresAt;
  final PollivaUser pendingUser;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Manages secure registration, login (any email, phone, Google), and OTP verification.
class AuthStore extends ChangeNotifier {
  static const _usersKey = 'polliva_users_v1';
  static const _sessionKey = 'polliva_active_session_v1';
  static const _anonKey = 'polliva_anonymous_mode_v1';

  final Map<String, _StoredCredential> _usersByEmail = {};
  PollivaUser? _currentUser;
  OtpChallenge? _pendingOtp;
  bool _initialized = false;
  bool _anonymousMode = false;

  PollivaUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  OtpChallenge? get pendingOtp => _pendingOtp;
  bool get initialized => _initialized;
  bool get anonymousMode => _anonymousMode;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersRaw = prefs.getString(_usersKey);
      if (usersRaw != null) {
        final decoded = jsonDecode(usersRaw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          _usersByEmail[entry.key] = _StoredCredential.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
      final sessionRaw = prefs.getString(_sessionKey);
      if (sessionRaw != null) {
        _currentUser = PollivaUser.fromJson(
          jsonDecode(sessionRaw) as Map<String, dynamic>,
        );
      }
      _anonymousMode = prefs.getBool(_anonKey) ?? false;
    } catch (_) {
      // Fallback gracefully to in-memory auth when preferences aren't available.
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serializedUsers = {
        for (final entry in _usersByEmail.entries)
          entry.key: entry.value.toJson(),
      };
      await prefs.setString(_usersKey, jsonEncode(serializedUsers));
      if (_currentUser != null) {
        await prefs.setString(_sessionKey, jsonEncode(_currentUser!.toJson()));
      } else {
        await prefs.remove(_sessionKey);
      }
    } catch (_) {
      // Ignore storage errors in restricted/test environments.
    }
  }

  /// Registers a new account and issues a 6-digit OTP challenge.
  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalizedEmail)) {
      return 'An account with this email already exists. Please sign in.';
    }

    final salt = SecurityUtils.generateSalt();
    final hash = SecurityUtils.hashPassword(password, salt);
    final user = PollivaUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      provider: 'email',
      isVerified: true,
    );

    _usersByEmail[normalizedEmail] = _StoredCredential(
      user: user,
      salt: salt,
      passwordHash: hash,
    );
    await _persist();

    _issueOtp(
      targetLabel: phone.trim().isNotEmpty ? phone.trim() : normalizedEmail,
      pendingUser: user,
    );
    return null;
  }

  /// Logs in with any valid email + password, or phone + OTP.
  /// Any valid email works: registered accounts verify their salted hash;
  /// new emails are provisioned cleanly and verified via OTP.
  Future<String?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = _usersByEmail[normalizedEmail];

    if (existing != null) {
      final candidateHash = SecurityUtils.hashPassword(password, existing.salt);
      if (!SecurityUtils.constantTimeEquals(candidateHash, existing.passwordHash)) {
        return 'Incorrect password for $normalizedEmail. Try again or use OTP login.';
      }
      _issueOtp(targetLabel: normalizedEmail, pendingUser: existing.user);
      return null;
    }

    // Any valid email can log in: auto-provision a salted credential and issue OTP.
    final rawName = normalizedEmail.split('@').first;
    final displayName = rawName.isEmpty
        ? 'Polliva User'
        : rawName[0].toUpperCase() + rawName.substring(1);

    final salt = SecurityUtils.generateSalt();
    final hash = SecurityUtils.hashPassword(password, salt);
    final user = PollivaUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: displayName,
      email: normalizedEmail,
      phone: '',
      provider: 'email',
      isVerified: true,
    );

    _usersByEmail[normalizedEmail] = _StoredCredential(
      user: user,
      salt: salt,
      passwordHash: hash,
    );
    await _persist();

    _issueOtp(targetLabel: normalizedEmail, pendingUser: user);
    return null;
  }

  /// Starts passwordless OTP login for any email or phone number.
  Future<void> startOtpLogin({required String identifier}) async {
    final cleaned = identifier.trim();
    final isEmail = cleaned.contains('@');
    final normalized = isEmail ? cleaned.toLowerCase() : cleaned;

    PollivaUser? user;
    if (isEmail) {
      user = _usersByEmail[normalized]?.user;
    } else {
      for (final cred in _usersByEmail.values) {
        if (cred.user.phone == normalized) {
          user = cred.user;
          break;
        }
      }
    }

    user ??= PollivaUser(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: isEmail ? normalized.split('@').first : 'Polliva Member',
      email: isEmail ? normalized : '',
      phone: isEmail ? '' : normalized,
      provider: isEmail ? 'email' : 'phone',
      isVerified: true,
    );

    _issueOtp(targetLabel: normalized, pendingUser: user);
  }

  /// Signs in with a Google account (instant verified session).
  Future<void> signInWithGoogle({
    required String name,
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = PollivaUser(
      id: 'google_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: '',
      provider: 'google',
      isVerified: true,
    );
    _currentUser = user;
    _pendingOtp = null;
    await _persist();
    notifyListeners();
  }

  void _issueOtp({
    required String targetLabel,
    required PollivaUser pendingUser,
  }) {
    _pendingOtp = OtpChallenge(
      targetLabel: targetLabel,
      code: SecurityUtils.generateOtp(),
      expiresAt: DateTime.now().add(const Duration(minutes: 2)),
      pendingUser: pendingUser,
    );
    notifyListeners();
  }

  /// Regenerates a fresh 6-digit OTP for the current challenge.
  void resendOtp() {
    final current = _pendingOtp;
    if (current == null) return;
    _issueOtp(
      targetLabel: current.targetLabel,
      pendingUser: current.pendingUser,
    );
  }

  /// Verifies [code] against the active OTP challenge.
  Future<String?> verifyOtp(String code) async {
    final challenge = _pendingOtp;
    if (challenge == null) {
      return 'No active OTP challenge. Please request a new code.';
    }
    if (challenge.isExpired) {
      return 'This OTP has expired. Tap Resend OTP for a new code.';
    }
    if (code.trim() != challenge.code) {
      return 'Invalid OTP code. Please check the 6-digit code and try again.';
    }

    _currentUser = challenge.pendingUser;
    _pendingOtp = null;
    await _persist();
    notifyListeners();
    return null;
  }

  void cancelOtp() {
    _pendingOtp = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String username,
    required String bio,
    required int avatarIndex,
  }) async {
    final user = _currentUser;
    if (user == null) return;
    _currentUser = user.copyWith(
      name: name.trim().isEmpty ? user.name : name.trim(),
      username: username.trim(),
      bio: bio.trim(),
      avatarIndex: avatarIndex,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> toggleInterest(String interest) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = List<String>.from(user.interests);
    if (updated.contains(interest)) {
      updated.remove(interest);
    } else {
      updated.add(interest);
    }
    _currentUser = user.copyWith(interests: updated);
    await _persist();
    notifyListeners();
  }

  Future<void> toggleFavoriteCategory(String category) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = List<String>.from(user.favoriteCategories);
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    _currentUser = user.copyWith(favoriteCategories: updated);
    await _persist();
    notifyListeners();
  }

  Future<void> setPreferredRegion(String region) async {
    final user = _currentUser;
    if (user == null || user.preferredRegion == region) return;
    _currentUser = user.copyWith(preferredRegion: region);
    await _persist();
    notifyListeners();
  }

  Future<void> incrementDailyStreak() async {
    final user = _currentUser;
    if (user == null) return;
    _currentUser = user.copyWith(votingStreakDays: user.votingStreakDays + 1);
    await _persist();
    notifyListeners();
  }

  Future<void> setAnonymousMode(bool enabled) async {
    if (_anonymousMode == enabled) return;
    _anonymousMode = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_anonKey, enabled);
    } catch (_) {
      // Ignore storage errors in restricted environments.
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    _currentUser = null;
    _pendingOtp = null;
    await _persist();
    notifyListeners();
  }
}
