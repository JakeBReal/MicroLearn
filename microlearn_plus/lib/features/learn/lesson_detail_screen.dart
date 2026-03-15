import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/daily_lessons_manager.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';
import 'quiz_screen.dart';

class LessonDetailScreen extends StatelessWidget {
  final String lessonId;

  const LessonDetailScreen({super.key, required this.lessonId});

  Future<void> _startQuiz(
    BuildContext context,
    DailyLesson lesson,
    AppTexts texts,
  ) async {
    if (lesson.completed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(texts.lessonAlreadyCompletedToday)),
      );
      return;
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => QuizScreen(lessonId: lesson.id)),
    );

    if (result == true && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final settings = context.watch<SettingsManager>();
    final lessonsManager = context.watch<DailyLessonsManager>();
    final texts = AppTexts(settings.language);

    final lesson = lessonsManager.getLessonById(user, lessonId);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final cardSecondary = AppThemeHelper.cardBgSecondary(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    const warningColor = Color(0xFFF59E0B);

    if (lesson == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimary),
          title: Text(
            texts.lessonDetail,
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          ),
        ),
        body: Center(
          child: Text(
            texts.lessonNotFound,
            style: TextStyle(color: textPrimary),
          ),
        ),
      );
    }

    final localizedTitle = lessonsManager.localizedTitle(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final localizedDescription = lessonsManager.localizedDescription(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final localizedContent = lessonsManager.localizedContent(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final localizedDifficulty = lessonsManager.localizedDifficulty(
      texts.isEnglish ? lesson.difficultyEn : lesson.difficultyEs,
      isEnglish: texts.isEnglish,
    );

    final localizedCategory = lessonsManager.localizedCategory(
      texts.isEnglish ? lesson.categoryEn : lesson.categoryEs,
      isEnglish: texts.isEnglish,
    );

    final localizedEstimatedDuration = lessonsManager
        .localizedEstimatedDuration(lesson, isEnglish: texts.isEnglish);

    final localizedVideoTitle = lessonsManager.localizedVideoTitle(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final localizedVideoDuration = lessonsManager.localizedVideoDuration(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final localizedVideoSummary = lessonsManager.localizedVideoSummary(
      lesson,
      isEnglish: texts.isEnglish,
    );

    final localizedQuizQuestions = lessonsManager.localizedQuizQuestions(
      lesson,
      isEnglish: texts.isEnglish,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        context.read<DailyLessonsManager>().markLessonOpened(user, lessonId);
      }
    });

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          texts.lessonDetail,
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
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: lesson.completed
                        ? Colors.green.withOpacity(0.20)
                        : lesson.started
                        ? warningColor.withOpacity(0.20)
                        : AppThemeHelper.accent.withOpacity(0.22),
                    child: Icon(
                      lesson.completed
                          ? Icons.check
                          : lesson.started
                          ? Icons.play_arrow
                          : lesson.icon,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    localizedTitle,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizedDescription,
                    style: TextStyle(color: textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTag(context, localizedCategory),
                      _buildTag(context, localizedDifficulty),
                      _buildTag(
                        context,
                        texts.estimatedDurationLabel(
                          localizedEstimatedDuration,
                        ),
                      ),
                      _buildTag(
                        context,
                        lesson.completed
                            ? texts.completed
                            : lesson.started
                            ? texts.inProgress
                            : texts.pending,
                      ),
                      _buildTag(context, '+${lesson.xp} XP'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                texts.lessonDurationHelp,
                style: TextStyle(color: textSecondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              texts.miniVideo,
              style: TextStyle(
                color: textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: Image.network(
                        lesson.videoThumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            color: cardColor,
                            child: const Center(
                              child: Icon(
                                Icons.ondemand_video_outlined,
                                color: Colors.white54,
                                size: 48,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.45),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 14,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizedVideoTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$localizedVideoDuration • $localizedVideoSummary',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              texts.illustrations,
              style: TextStyle(
                color: textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: lesson.imageUrls.isEmpty
                  ? Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          texts.noIllustrations,
                          style: TextStyle(color: textSecondary),
                        ),
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: lesson.imageUrls.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            width: 280,
                            child: Image.network(
                              lesson.imageUrls[index],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                  color: cardColor,
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Colors.white54,
                                      size: 40,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 24),
            Text(
              texts.lessonContent,
              style: TextStyle(
                color: textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                localizedContent,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              texts.requiredMiniChallenge,
              style: TextStyle(
                color: textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.requiredMiniChallengeDescription,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.quizRequirements(localizedQuizQuestions.length),
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: lesson.completed
                      ? const LinearGradient(
                          colors: [Colors.green, Colors.teal],
                        )
                      : lesson.started
                      ? const LinearGradient(
                          colors: [warningColor, Color(0xFFD97706)],
                        )
                      : LinearGradient(
                          colors: [
                            AppThemeHelper.accent,
                            AppThemeHelper.accent2,
                          ],
                        ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ElevatedButton.icon(
                  onPressed: lesson.completed
                      ? null
                      : () => _startQuiz(context, lesson, texts),
                  icon: Icon(
                    lesson.completed
                        ? Icons.check_circle
                        : lesson.started
                        ? Icons.play_arrow
                        : Icons.quiz_outlined,
                  ),
                  label: Text(
                    lesson.completed
                        ? texts.lessonCompletedToday
                        : lesson.started
                        ? texts.continueMiniChallenge
                        : texts.solveMiniChallenge,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.transparent,
                    disabledForegroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text) {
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
