import 'package:cloud_firestore/cloud_firestore.dart';

class LessonService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _lessons =>
      _firestore.collection('lessons');

  Future<void> createLesson({
    required String title,
    required String description,
    required String topic,
    required String level,
    required int durationMinutes,
    required String content,
    required bool isPublished,
    String thumbnailUrl = '',
    String videoUrl = '',
  }) async {
    await _lessons.add({
      'title': title.trim(),
      'description': description.trim(),
      'topic': topic.trim(),
      'level': level.trim(),
      'durationMinutes': durationMinutes,
      'content': content.trim(),
      'thumbnailUrl': thumbnailUrl.trim(),
      'videoUrl': videoUrl.trim(),
      'isPublished': isPublished,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getLessons() {
    return _lessons.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateLesson({
    required String lessonId,
    required String title,
    required String description,
    required String topic,
    required String level,
    required int durationMinutes,
    required String content,
    required bool isPublished,
    String thumbnailUrl = '',
    String videoUrl = '',
  }) async {
    await _lessons.doc(lessonId).update({
      'title': title.trim(),
      'description': description.trim(),
      'topic': topic.trim(),
      'level': level.trim(),
      'durationMinutes': durationMinutes,
      'content': content.trim(),
      'thumbnailUrl': thumbnailUrl.trim(),
      'videoUrl': videoUrl.trim(),
      'isPublished': isPublished,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setLessonPublished({
    required String lessonId,
    required bool isPublished,
  }) async {
    await _lessons.doc(lessonId).update({
      'isPublished': isPublished,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteLesson(String lessonId) async {
    await _lessons.doc(lessonId).delete();
  }
}