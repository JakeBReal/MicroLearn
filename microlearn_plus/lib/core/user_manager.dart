import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserManager extends ChangeNotifier {
  String _uid = '';
  String _name = 'Usuario';
  String _email = 'usuario@microlearn.com';
  String _provider = 'local';
  String _role = 'user';
  String _photoUrl = '';
  bool _isLoggedIn = false;

  List<String> _interests = [];
  String _preferredLevel = 'Básico';
  String _learningGoal = 'Aprender desde cero';
  int _dailyMinutesGoal = 10;
  bool _onboardingCompleted = false;

  String get uid => _uid;
  String get name => _name;
  String get email => _email;
  String get provider => _provider;
  String get role => _role;
  String get photoUrl => _photoUrl;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _role == 'admin';

  List<String> get interests => List.unmodifiable(_interests);
  String get preferredLevel => _preferredLevel;
  String get learningGoal => _learningGoal;
  int get dailyMinutesGoal => _dailyMinutesGoal;
  bool get onboardingCompleted => _onboardingCompleted;

  String get initials {
    final cleanName = _name.trim();
    if (cleanName.isEmpty) return 'U';

    final parts = cleanName.split(' ').where((e) => e.isNotEmpty).toList();

    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void syncFromAuth({
    required String uid,
    required String email,
    required String name,
    required String provider,
    String photoUrl = '',
  }) {
    _uid = uid;
    _email = email.trim().isEmpty ? 'usuario@microlearn.com' : email.trim();
    _name = name.trim().isEmpty ? 'Usuario' : name.trim();
    _provider = provider.trim().isEmpty ? 'local' : provider.trim();
    _photoUrl = photoUrl.trim();
    _isLoggedIn = true;
    notifyListeners();
  }

  void syncProfile({
    required List<String> interests,
    required String preferredLevel,
    required String learningGoal,
    required int dailyMinutesGoal,
    required bool onboardingCompleted,
    String role = 'user',
    String photoUrl = '',
  }) {
    _interests = interests
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    _preferredLevel = preferredLevel.trim().isEmpty
        ? 'Básico'
        : preferredLevel.trim();

    _learningGoal = learningGoal.trim().isEmpty
        ? 'Aprender desde cero'
        : learningGoal.trim();

    _dailyMinutesGoal = dailyMinutesGoal <= 0 ? 10 : dailyMinutesGoal;
    _onboardingCompleted = onboardingCompleted;
    _role = role.trim().isEmpty ? 'user' : role.trim();

    if (photoUrl.trim().isNotEmpty) {
      _photoUrl = photoUrl.trim();
    }

    notifyListeners();
  }

  void setLearningPreferences({
    required List<String> interests,
    required String preferredLevel,
    required String learningGoal,
    required int dailyMinutesGoal,
  }) {
    _interests = interests
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    _preferredLevel = preferredLevel.trim().isEmpty
        ? 'Básico'
        : preferredLevel.trim();

    _learningGoal = learningGoal.trim().isEmpty
        ? 'Aprender desde cero'
        : learningGoal.trim();

    _dailyMinutesGoal = dailyMinutesGoal <= 0 ? 10 : dailyMinutesGoal;
    _onboardingCompleted = true;

    notifyListeners();
  }

  void updateProfile({required String name, required String email}) {
    _name = name.trim().isEmpty ? 'Usuario' : name.trim();
    _email = email.trim().isEmpty ? 'usuario@microlearn.com' : email.trim();
    notifyListeners();
  }

  void updatePhoto(String photoUrl) {
    _photoUrl = photoUrl.trim();
    notifyListeners();
  }

  bool hasInterest(String value) {
    final normalized = value.toLowerCase().trim();
    return _interests.any(
      (interest) => interest.toLowerCase().trim() == normalized,
    );
  }

  void clearSession() {
    _uid = '';
    _name = 'Usuario';
    _email = 'usuario@microlearn.com';
    _provider = 'local';
    _role = 'user';
    _photoUrl = '';
    _isLoggedIn = false;
    _interests = [];
    _preferredLevel = 'Básico';
    _learningGoal = 'Aprender desde cero';
    _dailyMinutesGoal = 10;
    _onboardingCompleted = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    clearSession();
  }
}
