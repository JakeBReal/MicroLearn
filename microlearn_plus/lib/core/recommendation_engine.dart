import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_manager.dart';

class RecommendedLesson {
  final String id;
  final Map<String, dynamic> data;
  final int score;

  RecommendedLesson({
    required this.id,
    required this.data,
    required this.score,
  });
}

class RecommendationEngine {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<RecommendedLesson>> getRecommendations({
    required UserManager user,
    int limit = 5,
  }) async {
    final lessonsSnapshot = await _firestore
        .collection('lessons')
        .where('isPublished', isEqualTo: true)
        .get();

    final progressSnapshot = await _firestore
        .collection('user_progress')
        .where('uid', isEqualTo: user.uid)
        .where('completed', isEqualTo: true)
        .get();

    final completedLessons = progressSnapshot.docs
        .map((doc) => (doc.data()['lessonId'] ?? '').toString())
        .where((id) => id.trim().isNotEmpty)
        .toSet();

    final interests = user.interests
        .map((e) => e.toLowerCase().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final preferredLevel = user.preferredLevel.toLowerCase().trim();

    final List<RecommendedLesson> scored = [];

    for (final doc in lessonsSnapshot.docs) {
      final data = doc.data();
      final lessonId = doc.id;

      if (completedLessons.contains(lessonId)) {
        continue;
      }

      final topic = (data['topic'] ?? '').toString().toLowerCase();
      final level = (data['level'] ?? '').toString().toLowerCase();
      final title = (data['title'] ?? '').toString().toLowerCase();
      final description = (data['description'] ?? '').toString().toLowerCase();

      int score = 0;

      for (final interest in interests) {
        if (topic.contains(interest) ||
            title.contains(interest) ||
            description.contains(interest)) {
          score += 40;
        }
      }

      if (level == preferredLevel) {
        score += 25;
      }

      final rawDuration = data['durationMinutes'];
      final durationMinutes = rawDuration is num
          ? rawDuration.toInt()
          : int.tryParse(rawDuration?.toString() ?? '') ?? 0;

      if (durationMinutes > 0 && durationMinutes <= 10) {
        score += 5;
      }

      final videoUrl = (data['videoUrl'] ?? '').toString().trim();
      if (videoUrl.isNotEmpty) {
        score += 5;
      }

      scored.add(RecommendedLesson(id: lessonId, data: data, score: score));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));

    return scored.take(limit).toList();
  }
}
