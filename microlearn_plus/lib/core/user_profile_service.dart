import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  String _fallbackNameFromEmail(String? email) {
    final value = (email ?? '').trim();
    if (value.isEmpty || !value.contains('@')) return '';
    return value.split('@').first;
  }

  String _resolveProvider(User user) {
    if (user.providerData.isNotEmpty) {
      for (final provider in user.providerData.reversed) {
        final providerId = provider.providerId.trim();
        if (providerId.isNotEmpty) return providerId;
      }
    }
    return 'password';
  }

  Future<void> ensureUserProfile(User user) async {
    final docRef = _users.doc(user.uid);
    final snapshot = await docRef.get();
    final existingData = snapshot.data() ?? {};

    final authName = (user.displayName ?? '').trim();
    final authEmail = (user.email ?? '').trim();
    final authPhotoUrl = (user.photoURL ?? '').trim();

    final existingName = (existingData['name'] ?? '').toString().trim();
    final existingEmail = (existingData['email'] ?? '').toString().trim();
    final existingPhotoUrl = (existingData['photoUrl'] ?? '').toString().trim();
    final existingRole = (existingData['role'] ?? 'user').toString().trim();

    final resolvedName = authName.isNotEmpty
        ? authName
        : existingName.isNotEmpty
            ? existingName
            : _fallbackNameFromEmail(authEmail);

    final resolvedEmail = authEmail.isNotEmpty ? authEmail : existingEmail;

    final resolvedPhotoUrl = authPhotoUrl.isNotEmpty
        ? authPhotoUrl
        : existingPhotoUrl;

    final payload = <String, dynamic>{
      'uid': user.uid,
      'name': resolvedName,
      'email': resolvedEmail,
      'photoUrl': resolvedPhotoUrl,
      'provider': _resolveProvider(user),
      'role': existingRole.isEmpty ? 'user' : existingRole,
      'interests': List<String>.from(existingData['interests'] ?? const []),
      'preferredLevel': (existingData['preferredLevel'] ?? 'Básico').toString(),
      'learningGoal':
          (existingData['learningGoal'] ?? 'Aprender desde cero').toString(),
      'dailyMinutesGoal':
          ((existingData['dailyMinutesGoal'] ?? 10) as num).toInt(),
      'onboardingCompleted':
          (existingData['onboardingCompleted'] ?? false) == true,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!snapshot.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await docRef.set(payload, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.data();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamUserProfile(String uid) {
    return _users.doc(uid).snapshots();
  }

  Future<void> updateLearningPreferences({
    required String uid,
    required List<String> interests,
    required String preferredLevel,
    required String learningGoal,
    required int dailyMinutesGoal,
  }) async {
    await _users.doc(uid).set({
      'interests': interests,
      'preferredLevel': preferredLevel.trim(),
      'learningGoal': learningGoal.trim(),
      'dailyMinutesGoal': dailyMinutesGoal,
      'onboardingCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateBasicProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _users.doc(uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updatePhotoUrl({
    required String uid,
    required String photoUrl,
  }) async {
    await _users.doc(uid).set({
      'photoUrl': photoUrl.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}