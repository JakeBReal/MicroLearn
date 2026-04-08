import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class AdminEditQuizScreen extends StatefulWidget {
  final String quizId;
  final Map<String, dynamic> initialData;

  const AdminEditQuizScreen({
    super.key,
    required this.quizId,
    required this.initialData,
  });

  @override
  State<AdminEditQuizScreen> createState() => _AdminEditQuizScreenState();
}

class _AdminEditQuizScreenState extends State<AdminEditQuizScreen> {
  late String _quizTitle;
  bool _isSaving = false;
  late List<Map<String, dynamic>> _questions;

  @override
  void initState() {
    super.initState();
    _quizTitle = (widget.initialData['title'] ?? '').toString();
    _questions = ((widget.initialData['questions'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList());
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

  Future<void> _saveChanges() async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('quizzes').doc(widget.quizId).update({
        'title': _quizTitle.trim(),
        'questions': _questions,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish ? 'Quiz updated' : 'Quiz actualizado',
          ),
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not update quiz'
                : 'No se pudo actualizar el quiz',
          ),
        ),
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
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Edit Quiz' : 'Editar Quiz',
          style: TextStyle(color: textPrimary),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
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

              final options = (q['options'] as List).map((e) => e.toString()).toList();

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
                      controller: TextEditingController(text: q['question'] ?? ''),
                      decoration: InputDecoration(
                        labelText:
                            texts.isEnglish ? 'Question' : 'Pregunta',
                      ),
                      onChanged: (v) => q['question'] = v,
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(4, (i) {
                      return TextField(
                        controller: TextEditingController(text: options[i]),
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
                      value: ((q['correctIndex'] ?? 0) as num).toInt(),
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
                      controller:
                          TextEditingController(text: q['explanation'] ?? ''),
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
              onPressed: _isSaving ? null : _saveChanges,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : Text(
                      texts.isEnglish ? 'Save changes' : 'Guardar cambios',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}