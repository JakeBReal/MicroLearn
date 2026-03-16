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
      final provider = user.providerData.first.providerId.trim();
      if (provider.isNotEmpty) return provider;
    }
    return 'password';
  }

  Future<void> ensureUserProfile(User user) async {
    final docRef = _users.doc(user.uid);
    final snapshot = await docRef.get();
    final existingData = snapshot.data() ?? {};

    final authName = (user.displayName ?? '').trim();
    final authEmail = (user.email ?? '').trim();

    final resolvedName = authName.isNotEmpty
        ? authName
        : _fallbackNameFromEmail(authEmail);

    final dataToSave = <String, dynamic>{
      'uid': user.uid,
      'provider': existingData['provider'] ?? _resolveProvider(user),
      'interests': existingData['interests'] ?? <String>[],
      'preferredLevel': existingData['preferredLevel'] ?? 'Básico',
      'learningGoal': existingData['learningGoal'] ?? 'Aprender desde cero',
      'dailyMinutesGoal': existingData['dailyMinutesGoal'] ?? 10,
      'onboardingCompleted': existingData['onboardingCompleted'] ?? false,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!snapshot.exists) {
      dataToSave['createdAt'] = FieldValue.serverTimestamp();

      if (resolvedName.isNotEmpty) {
        dataToSave['name'] = resolvedName;
      }

      if (authEmail.isNotEmpty) {
        dataToSave['email'] = authEmail;
      }

      await docRef.set(dataToSave);
      return;
    }

    final existingName = (existingData['name'] ?? '').toString().trim();
    final existingEmail = (existingData['email'] ?? '').toString().trim();

    if (existingName.isEmpty && resolvedName.isNotEmpty) {
      dataToSave['name'] = resolvedName;
    }

    if (existingEmail.isEmpty && authEmail.isNotEmpty) {
      dataToSave['email'] = authEmail;
    }

    await docRef.set(dataToSave, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.data();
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
      'preferredLevel': preferredLevel,
      'learningGoal': learningGoal,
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
    final cleanedName = name.trim();
    final cleanedEmail = email.trim();

    final data = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};

    if (cleanedName.isNotEmpty) {
      data['name'] = cleanedName;
    }

    if (cleanedEmail.isNotEmpty) {
      data['email'] = cleanedEmail;
    }

    await _users.doc(uid).set(data, SetOptions(merge: true));
  }
}
