import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';
import 'admin_create_quiz_screen.dart';
import 'admin_edit_quiz_screen.dart';

class AdminManageQuizzesScreen extends StatelessWidget {
  final String lessonId;
  final String lessonTitle;

  const AdminManageQuizzesScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  Future<void> _deleteQuiz(BuildContext context, String quizId) async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    try {
      await FirebaseFirestore.instance
          .collection('quizzes')
          .doc(quizId)
          .delete();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(texts.isEnglish ? 'Quiz deleted' : 'Quiz eliminado'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not delete the quiz: $e'
                : 'No se pudo eliminar el quiz: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Manage quizzes' : 'Gestionar quizzes',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppThemeHelper.accent,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminCreateQuizScreen(
                preselectedLessonId: lessonId,
                preselectedLessonTitle: lessonTitle,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(texts.isEnglish ? 'New quiz' : 'Nuevo quiz'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('quizzes')
            .where('lessonId', isEqualTo: lessonId)
            .snapshots(),
        builder: (context, snapshot) {
          final isFirstLoad =
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;

          if (isFirstLoad) {
            return Center(
              child: CircularProgressIndicator(color: AppThemeHelper.accent),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: TextStyle(color: textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Text(
                texts.isEnglish
                    ? 'No quizzes created for this course'
                    : 'No hay quizzes creados para este curso',
                style: TextStyle(color: textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final title = (data['title'] ?? '').toString();

              final rawQuestions = data['questions'];
              final questionsCount = rawQuestions is List
                  ? rawQuestions.length
                  : 0;

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty
                          ? (texts.isEnglish
                                ? 'Untitled quiz'
                                : 'Quiz sin título')
                          : title,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      texts.isEnglish
                          ? '$questionsCount questions'
                          : '$questionsCount preguntas',
                      style: TextStyle(color: textSecondary),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AdminEditQuizScreen(
                                  quizId: doc.id,
                                  initialData: data,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(texts.isEnglish ? 'Edit' : 'Editar'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _deleteQuiz(context, doc.id),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(texts.isEnglish ? 'Delete' : 'Eliminar'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
