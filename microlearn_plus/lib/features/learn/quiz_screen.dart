import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/achievements_manager.dart';
import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/progress_manager.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';
import '../../core/user_progress_service.dart';

class QuizScreen extends StatefulWidget {
  final String lessonId;

  const QuizScreen({super.key, required this.lessonId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<int, int> _selectedAnswers = {};
  bool _submitted = false;
  late final Future<QuerySnapshot<Map<String, dynamic>>> _quizFuture;

  @override
  void initState() {
    super.initState();
    _quizFuture = FirebaseFirestore.instance
        .collection('quizzes')
        .where('lessonId', isEqualTo: widget.lessonId)
        .limit(1)
        .get();
  }

  Future<void> _submitQuiz({
    required String lessonTitle,
    required List<Map<String, dynamic>> questions,
    required AppTexts texts,
  }) async {
    if (_selectedAnswers.length != questions.length) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(texts.answerAllQuestions)));
      return;
    }

    int score = 0;

    for (int i = 0; i < questions.length; i++) {
      final rawCorrectIndex = questions[i]['correctIndex'];
      final correctIndex = rawCorrectIndex is num
          ? rawCorrectIndex.toInt()
          : int.tryParse(rawCorrectIndex?.toString() ?? '') ?? -1;

      if (_selectedAnswers[i] == correctIndex) {
        score++;
      }
    }

    final int requiredCorrectAnswers = questions.length >= 3 ? 2 : 1;
    final passed = score >= requiredCorrectAnswers;

    setState(() {
      _submitted = true;
    });

    if (passed) {
      final progress = context.read<ProgressManager>();
      final achievements = context.read<AchievementsManager>();
      final user = context.read<UserManager>();

      try {
        await UserProgressService().markLessonCompleted(
          uid: user.uid,
          lessonId: widget.lessonId,
        );

        progress.completeLesson(xpReward: 20);
        achievements.checkAchievements(progress);

        if (!mounted) return;

        showDialog(
          context: context,
          builder: (dialogContext) {
            final cardColor = AppThemeHelper.cardBg(context);
            final textPrimary = AppThemeHelper.textPrimary(context);
            final textSecondary = AppThemeHelper.textSecondary(context);

            return AlertDialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                texts.challengePassed,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                texts.challengePassedMessage(score, questions.length, 20),
                style: TextStyle(color: textSecondary),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.pop(context, true);
                  },
                  child: Text(texts.continueText),
                ),
              ],
            );
          },
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              texts.isEnglish
                  ? 'Could not save progress: $e'
                  : 'No se pudo guardar el progreso: $e',
            ),
          ),
        );
      }
    } else {
      showDialog(
        context: context,
        builder: (dialogContext) {
          final cardColor = AppThemeHelper.cardBg(context);
          final textPrimary = AppThemeHelper.textPrimary(context);
          final textSecondary = AppThemeHelper.textSecondary(context);

          final failedMessage = texts.isEnglish
              ? 'You got $score/${questions.length} correct answers.\n\nYou need at least $requiredCorrectAnswers correct answers to complete the lesson.'
              : 'Obtuviste $score/${questions.length} respuestas correctas.\n\nNecesitas al menos $requiredCorrectAnswers correctas para completar la lección.';

          return AlertDialog(
            backgroundColor: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              texts.challengeNotPassed,
              style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
            ),
            content: Text(
              failedMessage,
              style: TextStyle(color: textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: Text(texts.retry),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsManager>();
    final texts = AppTexts(settings.language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          texts.miniQuiz,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
        future: _quizFuture,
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
                padding: const EdgeInsets.all(24),
                child: Text(
                  texts.isEnglish
                      ? 'Error loading quiz: ${snapshot.error}'
                      : 'Error cargando el quiz: ${snapshot.error}',
                  style: TextStyle(color: textPrimary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Text(
                texts.quizNotFound,
                style: TextStyle(color: textPrimary),
              ),
            );
          }

          final quizData = docs.first.data();
          final lessonTitle = (quizData['title'] ?? texts.miniQuiz).toString();

          final rawQuestions = quizData['questions'];
          final questions = rawQuestions is List
              ? rawQuestions
                    .whereType<Map>()
                    .map((q) => Map<String, dynamic>.from(q))
                    .toList()
              : <Map<String, dynamic>>[];

          if (questions.isEmpty) {
            return Center(
              child: Text(
                texts.quizNotFound,
                style: TextStyle(color: textPrimary),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lessonTitle,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        texts.miniQuizInstruction,
                        style: TextStyle(color: textSecondary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ...List.generate(questions.length, (index) {
                  final question = questions[index];
                  final questionText = (question['question'] ?? '').toString();
                  final explanation = (question['explanation'] ?? '')
                      .toString();

                  final rawOptions = question['options'];
                  final options = rawOptions is List
                      ? rawOptions.map((e) => e.toString()).toList()
                      : <String>[];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          texts.questionLabel(index + 1),
                          style: TextStyle(color: textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          questionText,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (options.isEmpty)
                          Text(
                            texts.isEnglish
                                ? 'This question has no options.'
                                : 'Esta pregunta no tiene opciones.',
                            style: TextStyle(color: textSecondary),
                          )
                        else
                          ...List.generate(options.length, (optionIndex) {
                            return RadioListTile<int>(
                              value: optionIndex,
                              groupValue: _selectedAnswers[index],
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _selectedAnswers[index] = value;
                                });
                              },
                              activeColor: AppThemeHelper.accent,
                              title: Text(
                                options[optionIndex],
                                style: TextStyle(color: textPrimary),
                              ),
                            );
                          }),
                        if (_submitted && explanation.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              explanation,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _submitQuiz(
                      lessonTitle: lessonTitle,
                      questions: questions,
                      texts: texts,
                    ),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(texts.submitAnswers),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemeHelper.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
