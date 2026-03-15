import 'package:flutter/material.dart';

import 'achievements_manager.dart';

class ProgressManager extends ChangeNotifier {
  int _xp = 0;
  int _completedLessons = 0;
  int _streak = 0;

  int get xp => _xp;
  int get completedLessons => _completedLessons;
  int get streak => _streak;

  int get level => (_xp ~/ 100) + 1;

  // Alias para compatibilidad con pantallas viejas
  int get currentLevel => level;

  int get xpForNextLevel => level * 100;

  double get progreso {
    final currentBase = (level - 1) * 100;
    final nextBase = level * 100;
    final currentProgress = _xp - currentBase;
    final needed = nextBase - currentBase;

    if (needed <= 0) return 0.0;
    return (currentProgress / needed).clamp(0.0, 1.0);
  }

  // Alias para compatibilidad
  double get progresoTotal => progreso;

  void completeLesson({int xpReward = 10}) {
    _xp += xpReward;
    _completedLessons += 1;
    _streak += 1;
    notifyListeners();
  }

  // Alias para compatibilidad con código anterior
  void completarLeccion(AchievementsManager achievements, {int xpReward = 10}) {
    completeLesson(xpReward: xpReward);
    achievements.checkAchievements(this);
  }

  void resetProgress() {
    _xp = 0;
    _completedLessons = 0;
    _streak = 0;
    notifyListeners();
  }
}
