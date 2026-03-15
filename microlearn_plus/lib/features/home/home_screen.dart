import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/daily_lessons_manager.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final settings = context.watch<SettingsManager>();
    final dailyLessons = context.watch<DailyLessonsManager>();
    final texts = AppTexts(settings.language);

    final recommended = dailyLessons.getRecommendedLessons(user, limit: 3);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final cardSecondary = AppThemeHelper.cardBgSecondary(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final greeting = texts.greetingByHour(DateTime.now().hour);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppThemeHelper.accent.withOpacity(0.18),
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting, style: TextStyle(color: textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        user.name,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cardColor, cardSecondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.continueLearning,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.personalizedLessons,
                    style: TextStyle(color: textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    texts.basedOn(
                      user.interests.isEmpty
                          ? (texts.isEnglish
                                ? 'general topics'
                                : 'temas generales')
                          : user.interests.join(', '),
                      user.preferredLevel,
                    ),
                    style: TextStyle(color: textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: AppThemeHelper.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          texts.dailyGoal,
                          style: TextStyle(
                            color: textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dailyLessons.dailyGoalMessage(
                            user,
                            isEnglish: texts.isEnglish,
                          ),
                          style: TextStyle(color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              texts.recommendedForYou,
              style: TextStyle(
                color: textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            ...recommended.map((lesson) {
              final title = dailyLessons.localizedTitle(
                lesson,
                isEnglish: texts.isEnglish,
              );
              final description = dailyLessons.localizedDescription(
                lesson,
                isEnglish: texts.isEnglish,
              );
              final category = dailyLessons.localizedCategory(
                texts.isEnglish ? lesson.categoryEn : lesson.categoryEs,
                isEnglish: texts.isEnglish,
              );
              final difficulty = dailyLessons.localizedDifficulty(
                texts.isEnglish ? lesson.difficultyEn : lesson.difficultyEs,
                isEnglish: texts.isEnglish,
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppThemeHelper.accent.withOpacity(
                            0.16,
                          ),
                          child: Icon(lesson.icon, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                description,
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _chip(context, category),
                        const SizedBox(width: 8),
                        _chip(context, difficulty),
                        const SizedBox(width: 8),
                        _chip(context, '+${lesson.xp} XP'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/lesson-detail',
                            arguments: lesson.id,
                          );
                        },
                        icon: Icon(
                          lesson.completed
                              ? Icons.check_circle
                              : lesson.started
                              ? Icons.play_arrow
                              : Icons.arrow_forward,
                        ),
                        label: Text(
                          lesson.completed
                              ? texts.lessonCompleted
                              : lesson.started
                              ? texts.continueLesson
                              : texts.openLesson,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lesson.completed
                              ? Colors.green
                              : lesson.started
                              ? Colors.orange
                              : AppThemeHelper.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, String text) {
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(0.08)
            : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
