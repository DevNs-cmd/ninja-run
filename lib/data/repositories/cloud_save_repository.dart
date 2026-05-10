/// Cloud Save Repository
/// Syncs game progress to Firebase Firestore for cross-device support
///
/// Activate by: adding google-services.json + uncommenting Firebase code

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../models/hive/game_save_model.dart';
// import '../../core/constants/app_constants.dart';

abstract class ICloudSaveRepository {
  Future<void> uploadSave(Map<String, dynamic> saveData);
  Future<Map<String, dynamic>?> downloadSave();
}

/*
class FirebaseCloudSaveRepository implements ICloudSaveRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<void> uploadSave(Map<String, dynamic> saveData) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _db
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set({'save': saveData, 'updatedAt': FieldValue.serverTimestamp()},
            SetOptions(merge: true));
  }

  @override
  Future<Map<String, dynamic>?> downloadSave() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final snap = await _db
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .get();
    return snap.data()?['save'] as Map<String, dynamic>?;
  }
}
*/
