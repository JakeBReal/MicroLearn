import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/daily_lessons_manager.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  String _search = '';
  String _selectedCategory = 'all';
  String _selectedLevel = 'all';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final settings = context.watch<SettingsManager>();
    final dailyLessons = context.watch<DailyLessonsManager>();
    final texts = AppTexts(settings.language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final lessons = dailyLessons.getTodayLessons(user);

    final categories = <String>{
      'all',
      ...lessons.map(
        (lesson) => dailyLessons.localizedCategory(
          texts.isEnglish ? lesson.categoryEn : lesson.categoryEs,
          isEnglish: texts.isEnglish,
        ),
      ),
    }.toList();

    final levels = <String>{
      'all',
      ...lessons.map(
        (lesson) => dailyLessons.localizedDifficulty(
          texts.isEnglish ? lesson.difficultyEn : lesson.difficultyEs,
          isEnglish: texts.isEnglish,
        ),
      ),
    }.toList();

    final filtered = lessons.where((lesson) {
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
      final level = dailyLessons.localizedDifficulty(
        texts.isEnglish ? lesson.difficultyEn : lesson.difficultyEs,
        isEnglish: texts.isEnglish,
      );

      final matchesSearch =
          _search.trim().isEmpty ||
          title.toLowerCase().contains(_search.toLowerCase()) ||
          description.toLowerCase().contains(_search.toLowerCase()) ||
          category.toLowerCase().contains(_search.toLowerCase());

      final matchesCategory =
          _selectedCategory == 'all' || category == _selectedCategory;

      final matchesLevel = _selectedLevel == 'all' || level == _selectedLevel;

      return matchesSearch && matchesCategory && matchesLevel;
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          texts.learnScreenTitle,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _search = '';
                _selectedCategory = 'all';
                _selectedLevel = 'all';
              });
            },
            icon: Icon(Icons.refresh, color: textPrimary),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          TextField(
            onChanged: (value) {
              setState(() {
                _search = value;
              });
            },
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              hintText: texts.searchLessons,
              hintStyle: TextStyle(color: textSecondary),
              prefixIcon: Icon(Icons.search, color: textSecondary),
              filled: true,
              fillColor: cardColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            texts.filterByTopic,
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: categories.map((category) {
              final selected = _selectedCategory == category;
              final label = category == 'all'
                  ? (texts.isEnglish ? 'All' : 'Todos')
                  : category;

              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Text(
            texts.filterByLevel,
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: levels.map((level) {
              final selected = _selectedLevel == level;
              final label = level == 'all'
                  ? (texts.isEnglish ? 'All' : 'Todos')
                  : level;

              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _selectedLevel = level;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          Text(
            texts.lessonsOfDay,
            style: TextStyle(
              color: textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                texts.noLessonsFound,
                style: TextStyle(color: textSecondary),
              ),
            ),
          ...filtered.map((lesson) {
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
            final duration = dailyLessons.localizedEstimatedDuration(
              lesson,
              isEnglish: texts.isEnglish,
            );

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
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
                          0.15,
                        ),
                        child: Icon(lesson.icon, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      description,
                      style: TextStyle(color: textSecondary, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _tag(context, category),
                      _tag(context, difficulty),
                      _tag(context, duration),
                      _tag(
                        context,
                        lesson.completed
                            ? texts.completed
                            : lesson.started
                            ? texts.inProgress
                            : texts.pending,
                      ),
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
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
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
    );
  }

  Widget _tag(BuildContext context, String text) {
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
