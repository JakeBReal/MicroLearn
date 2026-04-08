import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/lesson_service.dart';
import '../../core/settings_manager.dart';
import 'admin_manage_quizzes_screen.dart';
import 'edit_course_screen.dart';

class AdminCoursesScreen extends StatelessWidget {
  const AdminCoursesScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, String lessonId) async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final cardColor = AppThemeHelper.cardBg(context);
        final textPrimary = AppThemeHelper.textPrimary(context);
        final textSecondary = AppThemeHelper.textSecondary(context);

        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            texts.isEnglish ? 'Delete course' : 'Eliminar curso',
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          ),
          content: Text(
            texts.isEnglish
                ? 'Are you sure you want to delete this course?'
                : '¿Seguro que deseas eliminar este curso?',
            style: TextStyle(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(texts.isEnglish ? 'Cancel' : 'Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(texts.isEnglish ? 'Delete' : 'Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await LessonService().deleteLesson(lessonId);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(texts.isEnglish ? 'Course deleted' : 'Curso eliminado'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not delete the course: $e'
                : 'No se pudo eliminar el curso: $e',
          ),
        ),
      );
    }
  }

  Future<void> _togglePublished(
    BuildContext context,
    String lessonId,
    bool currentValue,
  ) async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    try {
      await LessonService().setLessonPublished(
        lessonId: lessonId,
        isPublished: !currentValue,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !currentValue
                ? (texts.isEnglish ? 'Course published' : 'Curso publicado')
                : (texts.isEnglish ? 'Course hidden' : 'Curso ocultado'),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not update the course: $e'
                : 'No se pudo actualizar el curso: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);
    final cardColor = AppThemeHelper.cardBg(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Manage courses' : 'Gestionar cursos',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppThemeHelper.accent,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateCourseScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(texts.isEnglish ? 'New course' : 'Nuevo curso'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('lessons').snapshots(),
        builder: (context, snapshot) {
          final isFirstLoad =
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData;

          if (isFirstLoad) {
            return Center(
              child: CircularProgressIndicator(color: AppThemeHelper.accent),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error: ${snapshot.error}',
                  style: TextStyle(color: textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final docs = [...(snapshot.data?.docs ?? [])];

          docs.sort((a, b) {
            final aTs = a.data()['createdAt'];
            final bTs = b.data()['createdAt'];

            if (aTs is Timestamp && bTs is Timestamp) {
              return bTs.compareTo(aTs);
            }
            if (aTs is Timestamp) return -1;
            if (bTs is Timestamp) return 1;
            return 0;
          });

          if (docs.isEmpty) {
            return Center(
              child: Text(
                texts.isEnglish
                    ? 'No courses created yet'
                    : 'Aún no hay cursos creados',
                style: TextStyle(color: textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              final title = (data['title'] ?? '').toString();
              final description = (data['description'] ?? '').toString();
              final topic = (data['topic'] ?? '').toString();
              final level = (data['level'] ?? '').toString();

              final rawDuration = data['durationMinutes'];
              final durationMinutes = rawDuration is num
                  ? rawDuration.toInt()
                  : int.tryParse(rawDuration?.toString() ?? '') ?? 0;

              final isPublished = (data['isPublished'] ?? false) == true;
              final thumbnailUrl = (data['thumbnailUrl'] ?? '').toString();

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (thumbnailUrl.trim().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          thumbnailUrl,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              width: double.infinity,
                              height: 180,
                              color: cardColor,
                              alignment: Alignment.center,
                              child: CircularProgressIndicator(
                                color: AppThemeHelper.accent,
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) {
                            return Container(
                              width: double.infinity,
                              height: 180,
                              color: cardColor,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: textSecondary,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ),
                    if (thumbnailUrl.trim().isNotEmpty)
                      const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title.isEmpty
                              ? (texts.isEnglish
                                    ? 'Untitled course'
                                    : 'Curso sin título')
                              : title,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isPublished
                                ? Colors.green.withOpacity(0.15)
                                : Colors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isPublished
                                ? (texts.isEnglish ? 'Published' : 'Publicado')
                                : (texts.isEnglish ? 'Hidden' : 'Oculto'),
                            style: TextStyle(
                              color: isPublished ? Colors.green : Colors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: TextStyle(color: textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (topic.trim().isNotEmpty) _chip(context, topic),
                        if (level.trim().isNotEmpty) _chip(context, level),
                        if (durationMinutes > 0)
                          _chip(context, '$durationMinutes min'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditCourseScreen(
                                  lessonId: doc.id,
                                  initialData: data,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(texts.isEnglish ? 'Edit' : 'Editar'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _togglePublished(context, doc.id, isPublished),
                          icon: Icon(
                            isPublished
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          label: Text(
                            isPublished
                                ? (texts.isEnglish ? 'Hide' : 'Ocultar')
                                : (texts.isEnglish ? 'Publish' : 'Publicar'),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AdminManageQuizzesScreen(
                                  lessonId: doc.id,
                                  lessonTitle: title,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.quiz_outlined),
                          label: Text(texts.isEnglish ? 'Quizzes' : 'Quizzes'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _confirmDelete(context, doc.id),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(texts.isEnglish ? 'Delete' : 'Eliminar'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _chip(BuildContext context, String label) {
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(0.08)
            : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class CreateCourseScreen extends StatefulWidget {
  const CreateCourseScreen({super.key});

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _topicController = TextEditingController();
  final _durationController = TextEditingController();
  final _thumbnailController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _contentController = TextEditingController();

  String _selectedLevel = 'Básico';
  bool _isPublished = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _topicController.dispose();
    _durationController.dispose();
    _thumbnailController.dispose();
    _videoUrlController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final texts = AppTexts(context.read<SettingsManager>().language);

    setState(() {
      _isSaving = true;
    });

    try {
      final durationMinutes = int.parse(_durationController.text.trim());

      await LessonService().createLesson(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        topic: _topicController.text.trim(),
        level: _selectedLevel,
        durationMinutes: durationMinutes,
        content: _contentController.text.trim(),
        isPublished: _isPublished,
        thumbnailUrl: _thumbnailController.text.trim(),
        videoUrl: _videoUrlController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Course created successfully'
                : 'Curso creado correctamente',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not create the course: $e'
                : 'No se pudo crear el curso: $e',
          ),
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

  InputDecoration _inputDecoration(
    BuildContext context,
    String label,
    IconData icon,
  ) {
    final textSecondary = AppThemeHelper.textSecondary(context);

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: textSecondary),
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final levels = texts.isEnglish
        ? const ['Basic', 'Intermediate', 'Advanced']
        : const ['Básico', 'Intermedio', 'Avanzado'];

    if (!levels.contains(_selectedLevel)) {
      _selectedLevel = levels.first;
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Create course' : 'Crear curso',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish ? 'Course title' : 'Título del curso',
                        Icons.title,
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return texts.isEnglish
                              ? 'Please enter a title'
                              : 'Por favor escribe un título';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      textInputAction: TextInputAction.newline,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish ? 'Description' : 'Descripción',
                        Icons.description_outlined,
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return texts.isEnglish
                              ? 'Please enter a description'
                              : 'Por favor escribe una descripción';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _topicController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish ? 'Topic' : 'Tema',
                        Icons.category_outlined,
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return texts.isEnglish
                              ? 'Please enter a topic'
                              : 'Por favor escribe un tema';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: _selectedLevel,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish ? 'Level' : 'Nivel',
                        Icons.school_outlined,
                      ),
                      items: levels
                          .map(
                            (level) => DropdownMenuItem<String>(
                              value: level,
                              child: Text(level),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedLevel = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish
                            ? 'Duration in minutes'
                            : 'Duración en minutos',
                        Icons.timer_outlined,
                      ),
                      validator: (value) {
                        final raw = (value ?? '').trim();
                        if (raw.isEmpty) {
                          return texts.isEnglish
                              ? 'Please enter the duration'
                              : 'Por favor escribe la duración';
                        }

                        final parsed = int.tryParse(raw);
                        if (parsed == null || parsed <= 0) {
                          return texts.isEnglish
                              ? 'Enter a valid number'
                              : 'Escribe un número válido';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _thumbnailController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish
                            ? 'Thumbnail URL (optional)'
                            : 'URL de miniatura (opcional)',
                        Icons.image_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _videoUrlController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish
                            ? 'Video URL (optional)'
                            : 'URL del video (opcional)',
                        Icons.ondemand_video_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _contentController,
                      maxLines: 8,
                      textInputAction: TextInputAction.newline,
                      decoration: _inputDecoration(
                        context,
                        texts.isEnglish
                            ? 'Lesson content'
                            : 'Contenido de la lección',
                        Icons.article_outlined,
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return texts.isEnglish
                              ? 'Please enter the lesson content'
                              : 'Por favor escribe el contenido de la lección';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    SwitchListTile(
                      value: _isPublished,
                      onChanged: (value) {
                        setState(() {
                          _isPublished = value;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppThemeHelper.accent,
                      title: Text(
                        texts.isEnglish
                            ? 'Publish immediately'
                            : 'Publicar inmediatamente',
                        style: TextStyle(
                          color: textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        texts.isEnglish
                            ? 'If disabled, the course will remain hidden.'
                            : 'Si está desactivado, el curso quedará oculto.',
                        style: TextStyle(color: textSecondary),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveCourse,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppThemeHelper.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving
                              ? (texts.isEnglish ? 'Saving...' : 'Guardando...')
                              : (texts.isEnglish
                                    ? 'Create course'
                                    : 'Crear curso'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
