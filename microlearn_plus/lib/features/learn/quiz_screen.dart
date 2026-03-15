import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/achievements_manager.dart';
import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/daily_lessons_manager.dart';
import '../../core/progress_manager.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';

class QuizScreen extends StatefulWidget {
  final String lessonId;

  const QuizScreen({super.key, required this.lessonId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<int, int> _selectedAnswers = {};
  bool _submitted = false;

  void _submitQuiz(
    DailyLesson lesson,
    UserManager user,
    DailyLessonsManager dailyLessons,
    AppTexts texts,
  ) {
    final questions = dailyLessons.localizedQuizQuestions(
      lesson,
      isEnglish: texts.isEnglish,
    );

    if (_selectedAnswers.length != questions.length) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(texts.answerAllQuestions)));
      return;
    }

    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_selectedAnswers[i] == questions[i].correctIndex) {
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

      final completedNow = dailyLessons.completeLesson(user, lesson.id);

      if (completedNow) {
        progress.completeLesson(xpReward: lesson.xp);
        achievements.checkAchievements(progress);
      }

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
              style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
            ),
            content: Text(
              texts.challengePassedMessage(score, questions.length, lesson.xp),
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
    final user = context.watch<UserManager>();
    final settings = context.watch<SettingsManager>();
    final dailyLessons = context.watch<DailyLessonsManager>();
    final texts = AppTexts(settings.language);

    final lesson = dailyLessons.getLessonById(user, widget.lessonId);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    if (lesson == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimary),
        ),
        body: Center(
          child: Text(texts.quizNotFound, style: TextStyle(color: textPrimary)),
        ),
      );
    }

    final localizedTitle = dailyLessons.localizedTitle(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final questions = dailyLessons.localizedQuizQuestions(
      lesson,
      isEnglish: texts.isEnglish,
    );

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
      body: SingleChildScrollView(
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
                    localizedTitle,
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
                      question.question,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(question.options.length, (optionIndex) {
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
                          question.options[optionIndex],
                          style: TextStyle(color: textPrimary),
                        ),
                      );
                    }),
                    if (_submitted)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          question.explanation,
                          style: TextStyle(color: textSecondary, fontSize: 13),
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
                onPressed: () => _submitQuiz(lesson, user, dailyLessons, texts),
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
      ),
    );
  }
}
