import 'package:flutter/material.dart';

import 'progress_manager.dart';

class Achievement {
  final String id;
  final String titleEs;
  final String titleEn;
  final String descriptionEs;
  final String descriptionEn;
  final IconData icon;
  final bool unlocked;
  final int targetValue;

  const Achievement({
    required this.id,
    required this.titleEs,
    required this.titleEn,
    required this.descriptionEs,
    required this.descriptionEn,
    required this.icon,
    required this.targetValue,
    this.unlocked = false,
  });

  Achievement copyWith({bool? unlocked}) {
    return Achievement(
      id: id,
      titleEs: titleEs,
      titleEn: titleEn,
      descriptionEs: descriptionEs,
      descriptionEn: descriptionEn,
      icon: icon,
      targetValue: targetValue,
      unlocked: unlocked ?? this.unlocked,
    );
  }

  String title(bool isEnglish) => isEnglish ? titleEn : titleEs;

  String description(bool isEnglish) =>
      isEnglish ? descriptionEn : descriptionEs;
}

class AchievementsManager extends ChangeNotifier {
  final List<Achievement> _achievements = [
    const Achievement(
      id: 'first_lesson',
      titleEs: 'Primera lección',
      titleEn: 'First lesson',
      descriptionEs: 'Completa 1 micro-lección.',
      descriptionEn: 'Complete 1 micro-lesson.',
      icon: Icons.flag,
      targetValue: 1,
    ),
    const Achievement(
      id: 'five_lessons',
      titleEs: 'Buen comienzo',
      titleEn: 'Good start',
      descriptionEs: 'Completa 5 lecciones.',
      descriptionEn: 'Complete 5 lessons.',
      icon: Icons.local_fire_department,
      targetValue: 5,
    ),
    const Achievement(
      id: 'ten_lessons',
      titleEs: 'Aprendiz constante',
      titleEn: 'Consistent learner',
      descriptionEs: 'Completa 10 lecciones.',
      descriptionEn: 'Complete 10 lessons.',
      icon: Icons.school,
      targetValue: 10,
    ),
    const Achievement(
      id: 'level_2',
      titleEs: 'Subiste de nivel',
      titleEn: 'Level up',
      descriptionEs: 'Llega al nivel 2.',
      descriptionEn: 'Reach level 2.',
      icon: Icons.trending_up,
      targetValue: 2,
    ),
    const Achievement(
      id: 'level_3',
      titleEs: 'Nuevo nivel',
      titleEn: 'New level',
      descriptionEs: 'Llega al nivel 3.',
      descriptionEn: 'Reach level 3.',
      icon: Icons.workspace_premium,
      targetValue: 3,
    ),
    const Achievement(
      id: 'streak_3',
      titleEs: 'En racha',
      titleEn: 'On a streak',
      descriptionEs: 'Consigue una racha de 3.',
      descriptionEn: 'Reach a streak of 3.',
      icon: Icons.bolt,
      targetValue: 3,
    ),
  ];

  Achievement? _ultimoLogro;

  List<Achievement> get achievements => List.unmodifiable(_achievements);

  List<Achievement> get unlockedAchievements =>
      _achievements.where((a) => a.unlocked).toList();

  List<Achievement> get lockedAchievements =>
      _achievements.where((a) => !a.unlocked).toList();

  Achievement? get ultimoLogro => _ultimoLogro;

  void checkAchievements(ProgressManager progress) {
    _ultimoLogro = null;

    void unlockById(String id) {
      final index = _achievements.indexWhere((a) => a.id == id);
      if (index == -1) return;

      final achievement = _achievements[index];
      if (!achievement.unlocked) {
        final unlockedAchievement = achievement.copyWith(unlocked: true);
        _achievements[index] = unlockedAchievement;
        _ultimoLogro = unlockedAchievement;
      }
    }

    if (progress.completedLessons >= 1) {
      unlockById('first_lesson');
    }

    if (progress.completedLessons >= 5) {
      unlockById('five_lessons');
    }

    if (progress.completedLessons >= 10) {
      unlockById('ten_lessons');
    }

    if (progress.level >= 2) {
      unlockById('level_2');
    }

    if (progress.level >= 3) {
      unlockById('level_3');
    }

    if (progress.streak >= 3) {
      unlockById('streak_3');
    }

    notifyListeners();
  }

  bool isUnlocked(String id) {
    try {
      return _achievements.firstWhere((a) => a.id == id).unlocked;
    } catch (_) {
      return false;
    }
  }

  int unlockedCount() => _achievements.where((a) => a.unlocked).length;

  int totalCount() => _achievements.length;

  int progressValueForAchievement(
    Achievement achievement,
    ProgressManager progress,
  ) {
    switch (achievement.id) {
      case 'first_lesson':
      case 'five_lessons':
      case 'ten_lessons':
        return progress.completedLessons;
      case 'level_2':
      case 'level_3':
        return progress.level;
      case 'streak_3':
        return progress.streak;
      default:
        return 0;
    }
  }

  double progressPercentForAchievement(
    Achievement achievement,
    ProgressManager progress,
  ) {
    final current = progressValueForAchievement(achievement, progress);
    if (achievement.targetValue <= 0) return 0;

    final percent = current / achievement.targetValue;
    return percent.clamp(0, 1).toDouble();
  }

  String progressLabelForAchievement(
    Achievement achievement,
    ProgressManager progress, {
    required bool isEnglish,
  }) {
    final current = progressValueForAchievement(achievement, progress);
    final shownCurrent = current > achievement.targetValue
        ? achievement.targetValue
        : current;

    switch (achievement.id) {
      case 'first_lesson':
      case 'five_lessons':
      case 'ten_lessons':
        return isEnglish
            ? '$shownCurrent/${achievement.targetValue} lessons'
            : '$shownCurrent/${achievement.targetValue} lecciones';
      case 'level_2':
      case 'level_3':
        return isEnglish
            ? '$shownCurrent/${achievement.targetValue} levels'
            : '$shownCurrent/${achievement.targetValue} niveles';
      case 'streak_3':
        return isEnglish
            ? '$shownCurrent/${achievement.targetValue} streak'
            : '$shownCurrent/${achievement.targetValue} de racha';
      default:
        return '$shownCurrent/${achievement.targetValue}';
    }
  }

  void resetAchievements() {
    for (int i = 0; i < _achievements.length; i++) {
      _achievements[i] = _achievements[i].copyWith(unlocked: false);
    }
    _ultimoLogro = null;
    notifyListeners();
  }
}
