import 'package:flutter/material.dart';

class UserManager extends ChangeNotifier {
  String _name = 'Usuario';
  String _email = 'usuario@microlearn.com';
  bool _isLoggedIn = false;

  List<String> _interests = [];
  String _preferredLevel = 'Básico';
  String _learningGoal = 'Aprender desde cero';
  int _dailyMinutesGoal = 10;
  bool _onboardingCompleted = false;

  String get name => _name;
  String get email => _email;
  bool get isLoggedIn => _isLoggedIn;

  List<String> get interests => List.unmodifiable(_interests);
  String get preferredLevel => _preferredLevel;
  String get learningGoal => _learningGoal;
  int get dailyMinutesGoal => _dailyMinutesGoal;
  bool get onboardingCompleted => _onboardingCompleted;

  String get initials {
    final parts = _name.trim().split(' ').where((e) => e.isNotEmpty).toList();

    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void login({required String email, String? name}) {
    _email = email.trim();
    if (name != null && name.trim().isNotEmpty) {
      _name = name.trim();
    }
    _isLoggedIn = true;
    notifyListeners();
  }

  void register({required String name, required String email}) {
    _name = name.trim();
    _email = email.trim();
    _isLoggedIn = true;
    _onboardingCompleted = false;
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
    _preferredLevel = preferredLevel.trim();
    _learningGoal = learningGoal.trim();
    _dailyMinutesGoal = dailyMinutesGoal;
    _onboardingCompleted = true;
    notifyListeners();
  }

  void updateLearningPreferences({
    List<String>? interests,
    String? preferredLevel,
    String? learningGoal,
    int? dailyMinutesGoal,
  }) {
    if (interests != null) {
      _interests = interests
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    if (preferredLevel != null && preferredLevel.trim().isNotEmpty) {
      _preferredLevel = preferredLevel.trim();
    }

    if (learningGoal != null && learningGoal.trim().isNotEmpty) {
      _learningGoal = learningGoal.trim();
    }

    if (dailyMinutesGoal != null && dailyMinutesGoal > 0) {
      _dailyMinutesGoal = dailyMinutesGoal;
    }

    notifyListeners();
  }

  void updateProfile({required String name, required String email}) {
    _name = name.trim();
    _email = email.trim();
    notifyListeners();
  }

  bool hasInterest(String value) {
    final normalized = value.toLowerCase().trim();
    return _interests.any(
      (interest) => interest.toLowerCase().trim() == normalized,
    );
  }

  void logout() {
    _name = 'Usuario';
    _email = 'usuario@microlearn.com';
    _isLoggedIn = false;
    _interests = [];
    _preferredLevel = 'Básico';
    _learningGoal = 'Aprender desde cero';
    _dailyMinutesGoal = 10;
    _onboardingCompleted = false;
    notifyListeners();
  }
}
