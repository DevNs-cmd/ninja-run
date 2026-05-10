/// Firebase Leaderboard Repository
/// Requires Firebase to be initialized with google-services.json
///
/// To activate: uncomment the Firebase imports + methods below
/// and call FirebaseLeaderboardRepository instead of mock data.

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../../../core/constants/app_constants.dart';

class LeaderboardEntry {
  final String playerId;
  final String playerName;
  final int score;
  final String carId;
  final DateTime timestamp;

  const LeaderboardEntry({
    required this.playerId,
    required this.playerName,
    required this.score,
    required this.carId,
    required this.timestamp,
  });

  factory LeaderboardEntry.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntry(
      playerId: map['playerId'] ?? '',
      playerName: map['playerName'] ?? 'Unknown',
      score: map['score'] ?? 0,
      carId: map['carId'] ?? 'neon_blade',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
    );
  }

  Map<String, dynamic> toMap() => {
        'playerId': playerId,
        'playerName': playerName,
        'score': score,
        'carId': carId,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };
}

abstract class ILeaderboardRepository {
  Future<List<LeaderboardEntry>> getTopScores({int limit = 50});
  Future<void> submitScore({
    required String playerName,
    required int score,
    required String carId,
  });
  Future<int?> getPlayerRank(String playerId);
}

/// Firebase implementation — uncomment when Firebase is configured
/*
class FirebaseLeaderboardRepository implements ILeaderboardRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<List<LeaderboardEntry>> getTopScores({int limit = 50}) async {
    final snap = await _db
        .collection(AppConstants.leaderboardCollection)
        .orderBy('score', descending: true)
        .limit(limit)
        .get();

    return snap.docs.map((d) => LeaderboardEntry.fromMap(d.data())).toList();
  }

  @override
  Future<void> submitScore({
    required String playerName,
    required int score,
    required String carId,
  }) async {
    final user = _auth.currentUser ?? await _auth.signInAnonymously().then((c) => c.user);
    if (user == null) return;

    final ref = _db
        .collection(AppConstants.leaderboardCollection)
        .doc(user.uid);

    final snap = await ref.get();
    if (!snap.exists || (snap.data()?['score'] ?? 0) < score) {
      await ref.set({
        'playerId': user.uid,
        'playerName': playerName,
        'score': score,
        'carId': carId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  @override
  Future<int?> getPlayerRank(String playerId) async {
    final snap = await _db
        .collection(AppConstants.leaderboardCollection)
        .orderBy('score', descending: true)
        .get();

    final idx = snap.docs.indexWhere((d) => d.id == playerId);
    return idx >= 0 ? idx + 1 : null;
  }
}
*/

/// Mock implementation for offline/development use
class MockLeaderboardRepository implements ILeaderboardRepository {
  @override
  Future<List<LeaderboardEntry>> getTopScores({int limit = 50}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final now = DateTime.now();
    return [
      LeaderboardEntry(playerName: 'GHOST_X', score: 98540, playerId: '1', carId: 'void_striker', timestamp: now),
      LeaderboardEntry(playerName: 'NEO_RACER', score: 87230, playerId: '2', carId: 'ghost_runner', timestamp: now),
      LeaderboardEntry(playerName: 'CYPHER_77', score: 73410, playerId: '3', carId: 'plasma_storm', timestamp: now),
      LeaderboardEntry(playerName: 'VIPER_01', score: 65880, playerId: '4', carId: 'cyber_viper', timestamp: now),
      LeaderboardEntry(playerName: 'NITRO_K', score: 58200, playerId: '5', carId: 'neon_blade', timestamp: now),
    ];
  }

  @override
  Future<void> submitScore({
    required String playerName,
    required int score,
    required String carId,
  }) async {
    // No-op in mock
  }

  @override
  Future<int?> getPlayerRank(String playerId) async => null;
}
