import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/achievements_manager.dart';
import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final achievementsManager = context.watch<AchievementsManager>();
    final settings = context.watch<SettingsManager>();
    final texts = AppTexts(settings.language);

    final achievements = achievementsManager.achievements;

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          texts.achievements,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${achievementsManager.unlockedCount()}/${achievementsManager.totalCount()} ${texts.unlockedAchievements.toLowerCase()}',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: achievements.isEmpty
                ? Center(
                    child: Text(
                      texts.noAchievementsYet,
                      style: TextStyle(color: textSecondary, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: achievements.length,
                    itemBuilder: (context, index) {
                      final achievement = achievements[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: achievement.unlocked
                              ? AppThemeHelper.accent
                              : cardColor,
                          border: achievement.unlocked
                              ? null
                              : Border.all(
                                  color: Colors.grey.withOpacity(0.15),
                                ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: achievement.unlocked
                                  ? Colors.white.withOpacity(0.18)
                                  : Colors.grey.withOpacity(0.15),
                              child: Icon(
                                achievement.unlocked
                                    ? achievement.icon
                                    : Icons.lock_outline,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    achievement.title(texts.isEnglish),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    achievement.description(texts.isEnglish),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.82),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    achievement.unlocked
                                        ? (texts.isEnglish
                                              ? 'Unlocked'
                                              : 'Desbloqueado')
                                        : (texts.isEnglish
                                              ? 'Locked'
                                              : 'Bloqueado'),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.75),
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
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
