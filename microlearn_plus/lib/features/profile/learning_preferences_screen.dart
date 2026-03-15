import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme_helper.dart';
import '../../core/topic_helper.dart';
import '../../core/user_manager.dart';

class LearningPreferencesScreen extends StatefulWidget {
  const LearningPreferencesScreen({super.key});

  @override
  State<LearningPreferencesScreen> createState() =>
      _LearningPreferencesScreenState();
}

class _LearningPreferencesScreenState extends State<LearningPreferencesScreen> {
  late List<String> _selectedTopics;
  late String _selectedLevel;
  late String _selectedGoal;
  late int _selectedMinutes;

  final List<String> _topics = const [
    'Programación',
    'Carros',
    'Medicina',
    'Idiomas',
  ];

  final List<String> _levels = const ['Básico', 'Intermedio', 'Avanzado'];

  final List<String> _goals = const [
    'Aprender desde cero',
    'Mejorar mis conocimientos',
    'Prepararme para estudios o exámenes',
    'Aprender por curiosidad',
  ];

  final List<int> _minutesOptions = const [5, 10, 15, 20];

  @override
  void initState() {
    super.initState();
    final user = context.read<UserManager>();

    _selectedTopics = List<String>.from(user.interests);
    _selectedLevel = user.preferredLevel;
    _selectedGoal = user.learningGoal;
    _selectedMinutes = user.dailyMinutesGoal;
  }

  void _toggleTopic(String topic) {
    setState(() {
      if (_selectedTopics.contains(topic)) {
        _selectedTopics.remove(topic);
      } else {
        _selectedTopics.add(topic);
      }
    });
  }

  void _savePreferences() {
    if (_selectedTopics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un tema de interés')),
      );
      return;
    }

    context.read<UserManager>().setLearningPreferences(
      interests: _selectedTopics,
      preferredLevel: _selectedLevel,
      learningGoal: _selectedGoal,
      dailyMinutesGoal: _selectedMinutes,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preferencias de aprendizaje actualizadas')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'Preferencias',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          child: Center(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 760),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppThemeHelper.accent, AppThemeHelper.accent2],
                      ),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Personaliza tu aprendizaje',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cambia tus temas favoritos, nivel, objetivo y tiempo diario.',
                    style: TextStyle(color: textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Temas de interés',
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
                    'Nivel preferido',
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
                    children: _levels.map((level) {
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
                    'Objetivo principal',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._goals.map((goal) {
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
                    'Tiempo diario',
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
                      onPressed: _savePreferences,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Guardar preferencias'),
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
