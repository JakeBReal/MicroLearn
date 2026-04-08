import 'package:cloud_firestore/cloud_firestore.dart';

class UserProgressService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _progress =>
      _firestore.collection('user_progress');

  Future<void> markLessonStarted({
    required String uid,
    required String lessonId,
  }) async {
    final docId = '${uid}_$lessonId';

    await _progress.doc(docId).set({
      'uid': uid,
      'lessonId': lessonId,
      'completed': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> markLessonCompleted({
    required String uid,
    required String lessonId,
  }) async {
    final docId = '${uid}_$lessonId';

    await _progress.doc(docId).set({
      'uid': uid,
      'lessonId': lessonId,
      'completed': true,
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
