import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class AdminCreateQuizScreen extends StatefulWidget {
  final String? preselectedLessonId;
  final String? preselectedLessonTitle;

  const AdminCreateQuizScreen({
    super.key,
    this.preselectedLessonId,
    this.preselectedLessonTitle,
  });

  @override
  State<AdminCreateQuizScreen> createState() => _AdminCreateQuizScreenState();
}

class _AdminCreateQuizScreenState extends State<AdminCreateQuizScreen> {
  String? _selectedLessonId;
  String _quizTitle = '';
  bool _isSaving = false;

  final List<Map<String, dynamic>> _questions = [];

  @override
  void initState() {
    super.initState();
    _selectedLessonId = widget.preselectedLessonId;
    if (widget.preselectedLessonTitle != null) {
      _quizTitle = widget.preselectedLessonTitle!;
    }
  }

  void _addQuestion() {
    setState(() {
      _questions.add({
        'question': '',
        'options': ['', '', '', ''],
        'correctIndex': 0,
        'explanation': '',
      });
    });
  }

  Future<void> _saveQuiz() async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    if (_selectedLessonId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish ? 'Select a course' : 'Selecciona un curso',
          ),
        ),
      );
      return;
    }

    if (_quizTitle.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish ? 'Enter quiz title' : 'Ingresa el título del quiz',
          ),
        ),
      );
      return;
    }

    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Add at least one question'
                : 'Agrega al menos una pregunta',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('quizzes').add({
        'lessonId': _selectedLessonId,
        'title': _quizTitle.trim(),
        'questions': _questions,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Quiz created successfully'
                : 'Quiz creado correctamente',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          texts.isEnglish ? 'Create Quiz' : 'Crear Quiz',
          style: TextStyle(color: textPrimary),
        ),
        backgroundColor: bgColor,
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('lessons').snapshots(),
        builder: (context, snapshot) {
          final lessons = snapshot.data?.docs ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedLessonId,
                  hint: Text(
                    texts.isEnglish ? 'Select course' : 'Selecciona curso',
                  ),
                  items: lessons.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text((data['title'] ?? '').toString()),
                    );
                  }).toList(),
                  onChanged: widget.preselectedLessonId != null
                      ? null
                      : (value) {
                          setState(() => _selectedLessonId = value);
                        },
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: TextEditingController(text: _quizTitle)
                    ..selection = TextSelection.collapsed(offset: _quizTitle.length),
                  decoration: InputDecoration(
                    labelText: texts.isEnglish ? 'Quiz title' : 'Título del quiz',
                  ),
                  onChanged: (value) => _quizTitle = value,
                ),
                const SizedBox(height: 20),
                ..._questions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final q = entry.value;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          decoration: InputDecoration(
                            labelText: texts.isEnglish
                                ? 'Question'
                                : 'Pregunta',
                          ),
                          onChanged: (v) => q['question'] = v,
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(4, (i) {
                          return TextField(
                            decoration: InputDecoration(
                              labelText: texts.isEnglish
                                  ? 'Option ${i + 1}'
                                  : 'Opción ${i + 1}',
                            ),
                            onChanged: (v) => q['options'][i] = v,
                          );
                        }),
                        const SizedBox(height: 10),
                        DropdownButton<int>(
                          value: q['correctIndex'],
                          items: List.generate(
                            4,
                            (i) => DropdownMenuItem(
                              value: i,
                              child: Text(
                                texts.isEnglish
                                    ? 'Correct: ${i + 1}'
                                    : 'Correcta: ${i + 1}',
                              ),
                            ),
                          ),
                          onChanged: (v) {
                            setState(() => q['correctIndex'] = v ?? 0);
                          },
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: texts.isEnglish
                                ? 'Explanation'
                                : 'Explicación',
                          ),
                          onChanged: (v) => q['explanation'] = v,
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _questions.removeAt(index);
                              });
                            },
                            icon: const Icon(Icons.delete_outline),
                            label: Text(
                              texts.isEnglish ? 'Remove' : 'Quitar',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add),
                  label: Text(
                    texts.isEnglish ? 'Add question' : 'Agregar pregunta',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveQuiz,
                  child: _isSaving
                      ? const CircularProgressIndicator()
                      : Text(
                          texts.isEnglish ? 'Save Quiz' : 'Guardar Quiz',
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