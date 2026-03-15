import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/achievements_manager.dart';
import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/progress_manager.dart';
import '../../core/settings_manager.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressManager>();
    final achievementsManager = context.watch<AchievementsManager>();
    final settings = context.watch<SettingsManager>();
    final texts = AppTexts(settings.language);

    final achievements = achievementsManager.achievements;

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final cardSecondary = AppThemeHelper.cardBgSecondary(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          texts.progressTitle,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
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
                Text(
                  texts.generalProgress,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  texts.generalProgressSubtitle,
                  style: TextStyle(color: textSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  context,
                  title: texts.level,
                  value: '${progress.level}',
                  icon: Icons.trending_up,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  context,
                  title: texts.completedLessons,
                  value: '${progress.completedLessons}',
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  context,
                  title: texts.streak,
                  value: '${progress.streak}',
                  icon: Icons.local_fire_department_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  context,
                  title: texts.xp,
                  value: '${progress.xp}',
                  icon: Icons.bolt_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            texts.learningSummary,
            style: TextStyle(
              color: textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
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
                _summaryRow(
                  context,
                  texts.completedLessons,
                  '${progress.completedLessons}',
                ),
                const SizedBox(height: 10),
                _summaryRow(context, texts.level, '${progress.level}'),
                const SizedBox(height: 10),
                _summaryRow(context, texts.streak, '${progress.streak}'),
                const SizedBox(height: 10),
                _summaryRow(context, texts.xp, '${progress.xp}'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            texts.achievements,
            style: TextStyle(
              color: textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...achievements.map((achievement) {
            final unlocked = achievement.unlocked;
            final progressValue = achievementsManager
                .progressLabelForAchievement(
                  achievement,
                  progress,
                  isEnglish: texts.isEnglish,
                );
            final progressPercent = achievementsManager
                .progressPercentForAchievement(achievement, progress);

            final achievementBg = unlocked ? AppThemeHelper.accent : cardColor;

            final achievementTitleColor = unlocked ? Colors.white : textPrimary;

            final achievementDescriptionColor = unlocked
                ? Colors.white.withOpacity(0.88)
                : textSecondary;

            final achievementStatusColor = unlocked
                ? Colors.white.withOpacity(0.78)
                : (isDark ? Colors.white70 : Colors.black54);

            final achievementIconBg = unlocked
                ? Colors.white.withOpacity(0.16)
                : (isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.06));

            final achievementIconColor = unlocked
                ? Colors.white
                : textSecondary;

            final progressBg = unlocked
                ? Colors.white.withOpacity(0.15)
                : (isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.08));

            final progressValueColor = unlocked
                ? Colors.white
                : AppThemeHelper.accent;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: achievementBg,
                borderRadius: BorderRadius.circular(22),
                border: unlocked
                    ? null
                    : Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.black.withOpacity(0.08),
                      ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: achievementIconBg,
                    child: Icon(
                      unlocked ? achievement.icon : Icons.lock_outline,
                      color: achievementIconColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          achievement.title(texts.isEnglish),
                          style: TextStyle(
                            color: achievementTitleColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          achievement.description(texts.isEnglish),
                          style: TextStyle(
                            color: achievementDescriptionColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progressPercent,
                            minHeight: 8,
                            backgroundColor: progressBg,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progressValueColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          progressValue,
                          style: TextStyle(
                            color: achievementStatusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          unlocked
                              ? (texts.isEnglish ? 'Unlocked' : 'Desbloqueado')
                              : (texts.isEnglish ? 'Locked' : 'Bloqueado'),
                          style: TextStyle(
                            color: achievementStatusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppThemeHelper.accent, size: 26),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value) {
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: textSecondary, fontSize: 14),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
