import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/poll.dart';

/// Integrates Firebase Firestore (`poll_locations` collection) to store and
/// query location-based public opinion metadata, with safe offline fallback.
class FirestoreLocationService {
  static const String _collectionName = 'poll_locations';

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  /// Persists a poll's geographic location and summary to Cloud Firestore.
  Future<bool> savePollLocation({
    required String pollId,
    required String question,
    required String category,
    required PollLocation location,
    required int totalVotes,
  }) async {
    if (!isFirebaseReady) return false;
    try {
      await FirebaseFirestore.instance
          .collection(_collectionName)
          .doc(pollId)
          .set({
        'pollId': pollId,
        'question': question,
        'category': category,
        'totalVotes': totalVotes,
        'location': location.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetches stored poll locations from Cloud Firestore when configured.
  Future<Map<String, PollLocation>> fetchStoredLocations() async {
    if (!isFirebaseReady) return const {};
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(_collectionName)
          .get();
      final result = <String, PollLocation>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final locMap = data['location'] as Map<String, dynamic>?;
        if (locMap != null) {
          result[doc.id] = PollLocation.fromMap(locMap);
        }
      }
      return result;
    } catch (_) {
      return const {};
    }
  }

  /// Haversine distance in kilometers between two coordinates.
  static double distanceKm({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
}
