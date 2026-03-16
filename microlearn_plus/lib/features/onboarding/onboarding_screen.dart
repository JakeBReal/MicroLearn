import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/app_texts.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';
import '../../core/user_profile_service.dart';
import '../auth/auth_gate.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<String> _selectedInterests = [];
  String _selectedLevel = 'Básico';
  String _selectedGoal = 'Aprender desde cero';
  int _selectedMinutes = 10;
  bool _isSaving = false;

  final List<Map<String, String>> _topics = [
    {'es': 'Programación', 'en': 'Programming'},
    {'es': 'IA', 'en': 'AI'},
    {'es': 'Diseño', 'en': 'Design'},
    {'es': 'Negocios', 'en': 'Business'},
    {'es': 'Idiomas', 'en': 'Languages'},
    {'es': 'Salud', 'en': 'Health'},
    {'es': 'Carros', 'en': 'Cars'},
    {'es': 'Finanzas', 'en': 'Finance'},
    {'es': 'Productividad', 'en': 'Productivity'},
  ];

  Future<void> _savePreferences() async {
  final firebaseUser = FirebaseAuth.instance.currentUser;

  debugPrint('Entró a _savePreferences');

  if (firebaseUser == null) {
    debugPrint('firebaseUser es null');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No se encontró el usuario autenticado'),
      ),
    );
    return;
  }

  debugPrint('UID actual: ${firebaseUser.uid}');

  if (_selectedInterests.isEmpty) {
    debugPrint('No hay intereses seleccionados');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Selecciona al menos un tema'),
      ),
    );
    return;
  }

  setState(() {
    _isSaving = true;
  });

  try {
    debugPrint('Antes de guardar en Firestore');

    await UserProfileService().updateLearningPreferences(
      uid: firebaseUser.uid,
      interests: _selectedInterests,
      preferredLevel: _selectedLevel,
      learningGoal: _selectedGoal,
      dailyMinutesGoal: _selectedMinutes,
    );

    debugPrint('Después de guardar en Firestore');

    if (!mounted) return;

    context.read<UserManager>().setLearningPreferences(
      interests: _selectedInterests,
      preferredLevel: _selectedLevel,
      learningGoal: _selectedGoal,
      dailyMinutesGoal: _selectedMinutes,
    );

    debugPrint('Antes de navegar a AuthGate');

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (_) => false,
    );
  } catch (e, st) {
    debugPrint('ERROR GUARDANDO PREFERENCIAS: $e');
    debugPrint('$st');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error guardando preferencias: $e'),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsManager>();
    final user = context.watch<UserManager>();
    final texts = AppTexts(settings.language);

    const Color bgColor = Color(0xFF081B4B);
    const Color cardColor = Color(0xFF1D2A44);
    const Color accentColor = Color(0xFF6C63FF);
    const Color accentColor2 = Color(0xFF8B5CF6);
    const Color textPrimary = Colors.white;
    const Color textSecondary = Color(0xFFB8C1D1);

    final levelOptions = ['Básico', 'Intermedio', 'Avanzado'];
    final goalOptions = [
      'Aprender desde cero',
      'Mejorar habilidades',
      'Aplicarlo al trabajo',
      'Explorar nuevos temas',
    ];
    final minuteOptions = [10, 15, 20, 30, 45, 60];

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 860),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.92),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.onboardingWelcome(user.name),
                    style: const TextStyle(
                      color: textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.onboardingSubtitle,
                    style: const TextStyle(color: textSecondary, fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    texts.interestsQuestion,
                    style: const TextStyle(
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
                      final label = texts.isEnglish
                          ? topic['en']!
                          : topic['es']!;
                      final selected = _selectedInterests.contains(topic['es']);

                      return FilterChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (value) {
                          setState(() {
                            if (value) {
                              if (!_selectedInterests.contains(topic['es'])) {
                                _selectedInterests.add(topic['es']!);
                              }
                            } else {
                              _selectedInterests.remove(topic['es']);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    texts.levelQuestion,
                    style: const TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: levelOptions.map((level) {
                      final selected = _selectedLevel == level;
                      final label = texts.isEnglish
                          ? (level == 'Básico'
                                ? 'Basic'
                                : level == 'Intermedio'
                                ? 'Intermediate'
                                : 'Advanced')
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
                  const SizedBox(height: 24),
                  Text(
                    texts.goalQuestion,
                    style: const TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: goalOptions.map((goal) {
                      return RadioListTile<String>(
                        value: goal,
                        groupValue: _selectedGoal,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _selectedGoal = value;
                          });
                        },
                        activeColor: accentColor,
                        title: Text(
                          texts.isEnglish ? _translateGoal(goal) : goal,
                          style: const TextStyle(color: textPrimary),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    texts.minutesQuestion,
                    style: const TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: minuteOptions.map((minutes) {
                      final selected = _selectedMinutes == minutes;

                      return ChoiceChip(
                        label: Text('$minutes min'),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedMinutes = minutes;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [accentColor, accentColor2],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _savePreferences,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.transparent,
                          disabledForegroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                texts.savePreferencesContinue,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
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

  String _translateGoal(String goal) {
    switch (goal) {
      case 'Aprender desde cero':
        return 'Learn from scratch';
      case 'Mejorar habilidades':
        return 'Improve skills';
      case 'Aplicarlo al trabajo':
        return 'Apply it to work';
      case 'Explorar nuevos temas':
        return 'Explore new topics';
      default:
        return goal;
    }
  }
}
