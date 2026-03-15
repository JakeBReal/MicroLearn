import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';
import '../../core/topic_helper.dart';
import '../../core/user_manager.dart';
import '../home/dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<String> _selectedTopics = [];
  String _selectedLevel = 'Básico';
  String _selectedGoal = 'Aprender desde cero';
  int _selectedMinutes = 10;

  final List<String> _topics = const [
    'Programación',
    'Carros',
    'Medicina',
    'Idiomas',
  ];

  final List<int> _minutesOptions = const [5, 10, 15, 20];

  void _toggleTopic(String topic) {
    setState(() {
      if (_selectedTopics.contains(topic)) {
        _selectedTopics.remove(topic);
      } else {
        _selectedTopics.add(topic);
      }
    });
  }

  void _finishOnboarding() {
    final texts = AppTexts(context.read<SettingsManager>().language);

    if (_selectedTopics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Select at least one topic of interest'
                : 'Selecciona al menos un tema de interés',
          ),
        ),
      );
      return;
    }

    context.read<UserManager>().setLearningPreferences(
      interests: _selectedTopics,
      preferredLevel: _selectedLevel,
      learningGoal: _selectedGoal,
      dailyMinutesGoal: _selectedMinutes,
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final levels = texts.isEnglish
        ? const ['Basic', 'Intermediate', 'Advanced']
        : const ['Básico', 'Intermedio', 'Avanzado'];

    final goals = texts.isEnglish
        ? const [
            'Learn from scratch',
            'Improve my knowledge',
            'Prepare for studies or exams',
            'Learn out of curiosity',
          ]
        : const [
            'Aprender desde cero',
            'Mejorar mis conocimientos',
            'Prepararme para estudios o exámenes',
            'Aprender por curiosidad',
          ];

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Center(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 760),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppThemeHelper.accent, AppThemeHelper.accent2],
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    texts.onboardingWelcome(user.name),
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.onboardingSubtitle,
                    style: TextStyle(color: textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    texts.interestsQuestion,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _topics.map((topic) {
                      final selected = _selectedTopics.contains(topic);

                      return FilterChip(
                        selected: selected,
                        onSelected: (_) => _toggleTopic(topic),
                        selectedColor: AppThemeHelper.accent,
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.black.withOpacity(0.05),
                        side: BorderSide(
                          color: selected
                              ? AppThemeHelper.accent
                              : Colors.transparent,
                        ),
                        label: Text(
                          TopicHelper.withEmoji(topic),
                          style: TextStyle(
                            color: selected ? Colors.white : textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    texts.levelQuestion,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: levels.map((level) {
                      final selected = _selectedLevel == level;
                      return ChoiceChip(
                        label: Text(level),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedLevel = level;
                          });
                        },
                        selectedColor: AppThemeHelper.accent,
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.black.withOpacity(0.05),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    texts.goalQuestion,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...goals.map((goal) {
                    final selected = _selectedGoal == goal;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppThemeHelper.accent.withOpacity(0.18)
                            : (Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white.withOpacity(0.05)
                                  : Colors.black.withOpacity(0.03)),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? AppThemeHelper.accent
                              : Colors.transparent,
                        ),
                      ),
                      child: RadioListTile<String>(
                        value: goal,
                        groupValue: _selectedGoal,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _selectedGoal = value;
                          });
                        },
                        activeColor: AppThemeHelper.accent,
                        title: Text(goal, style: TextStyle(color: textPrimary)),
                      ),
                    );
                  }),
                  const SizedBox(height: 18),
                  Text(
                    texts.minutesQuestion,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _minutesOptions.map((minutes) {
                      final selected = _selectedMinutes == minutes;
                      return ChoiceChip(
                        label: Text('$minutes min'),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedMinutes = minutes;
                          });
                        },
                        selectedColor: AppThemeHelper.accent,
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.08)
                            : Colors.black.withOpacity(0.05),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _finishOnboarding,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(texts.savePreferencesContinue),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemeHelper.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
