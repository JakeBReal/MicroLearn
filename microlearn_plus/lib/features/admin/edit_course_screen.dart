import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/lesson_service.dart';
import '../../core/settings_manager.dart';
import '../../services/lesson_media_service.dart';

class EditCourseScreen extends StatefulWidget {
  final String lessonId;
  final Map<String, dynamic> initialData;

  const EditCourseScreen({
    super.key,
    required this.lessonId,
    required this.initialData,
  });

  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _durationController;
  late final TextEditingController _contentController;

  late String _selectedTopic;
  late String _selectedLevel;
  late bool _isPublished;

  late String _currentThumbnailUrl;
  late String _currentVideoUrl;

  XFile? _newThumbnailFile;
  XFile? _newVideoFile;

  bool _isSaving = false;

  final List<String> _topics = const [
    'Programación',
    'IA',
    'Diseño',
    'Negocios',
    'Idiomas',
    'Salud',
    'Carros',
    'Finanzas',
    'Productividad',
  ];

  final List<String> _levels = const [
    'Básico',
    'Intermedio',
    'Avanzado',
  ];

  @override
  void initState() {
    super.initState();

    final data = widget.initialData;

    _titleController = TextEditingController(
      text: (data['title'] ?? '').toString(),
    );
    _descriptionController = TextEditingController(
      text: (data['description'] ?? '').toString(),
    );
    _durationController = TextEditingController(
      text: ((data['durationMinutes'] ?? 0) as num).toInt().toString(),
    );
    _contentController = TextEditingController(
      text: (data['content'] ?? '').toString(),
    );

    final topic = (data['topic'] ?? 'Programación').toString();
    final level = (data['level'] ?? 'Básico').toString();

    _selectedTopic = _topics.contains(topic) ? topic : 'Programación';
    _selectedLevel = _levels.contains(level) ? level : 'Básico';
    _isPublished = (data['isPublished'] ?? false) == true;

    _currentThumbnailUrl = (data['thumbnailUrl'] ?? '').toString();
    _currentVideoUrl = (data['videoUrl'] ?? '').toString();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickThumbnail() async {
    final file = await LessonMediaService().pickThumbnailFromGallery();
    if (file == null) return;

    setState(() {
      _newThumbnailFile = file;
    });
  }

  Future<void> _pickVideo() async {
    final file = await LessonMediaService().pickVideoFromGallery();
    if (file == null) return;

    setState(() {
      _newVideoFile = file;
    });
  }

  void _removeCurrentThumbnail() {
    setState(() {
      _currentThumbnailUrl = '';
      _newThumbnailFile = null;
    });
  }

  void _removeCurrentVideo() {
    setState(() {
      _currentVideoUrl = '';
      _newVideoFile = null;
    });
  }

  Future<void> _updateCourse() async {
    final texts = AppTexts(context.read<SettingsManager>().language);

    if (!_formKey.currentState!.validate()) return;

    final durationMinutes = int.tryParse(_durationController.text.trim());

    if (durationMinutes == null || durationMinutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Enter a valid duration in minutes'
                : 'Ingresa una duración válida en minutos',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      String finalThumbnailUrl = _currentThumbnailUrl;
      String finalVideoUrl = _currentVideoUrl;

      final lessonFolder =
          '${widget.lessonId}_${_titleController.text.trim().replaceAll(' ', '_')}';

      if (_newThumbnailFile != null) {
        finalThumbnailUrl = await LessonMediaService().uploadThumbnail(
          lessonFolder: lessonFolder,
          imageFile: _newThumbnailFile!,
        );
      }

      if (_newVideoFile != null) {
        finalVideoUrl = await LessonMediaService().uploadVideo(
          lessonFolder: lessonFolder,
          videoFile: _newVideoFile!,
        );
      }

      await LessonService().updateLesson(
        lessonId: widget.lessonId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        topic: _selectedTopic,
        level: _selectedLevel,
        durationMinutes: durationMinutes,
        content: _contentController.text.trim(),
        isPublished: _isPublished,
        thumbnailUrl: finalThumbnailUrl,
        videoUrl: finalVideoUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Course updated successfully'
                : 'Curso actualizado correctamente',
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
                ? 'Could not update the course'
                : 'No se pudo actualizar el curso',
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

  String? _requiredValidator(BuildContext context, String? value) {
    final texts = AppTexts(context.read<SettingsManager>().language);

    if (value == null || value.trim().isEmpty) {
      return texts.isEnglish
          ? 'This field is required'
          : 'Este campo es obligatorio';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final inputBg = AppThemeHelper.inputBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Edit course' : 'Editar curso',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  texts.isEnglish
                      ? 'Update the lesson information'
                      : 'Actualiza la información de la lección',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                _buildField(
                  context: context,
                  controller: _titleController,
                  label: texts.isEnglish ? 'Title' : 'Título',
                  validator: (value) => _requiredValidator(context, value),
                ),
                const SizedBox(height: 14),
                _buildField(
                  context: context,
                  controller: _descriptionController,
                  label: texts.isEnglish ? 'Description' : 'Descripción',
                  validator: (value) => _requiredValidator(context, value),
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedTopic,
                  dropdownColor: cardColor,
                  style: TextStyle(color: textPrimary),
                  decoration: InputDecoration(
                    labelText: texts.isEnglish ? 'Topic' : 'Tema',
                    labelStyle: TextStyle(color: textSecondary),
                    filled: true,
                    fillColor: inputBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _topics.map((topic) {
                    return DropdownMenuItem(
                      value: topic,
                      child: Text(topic),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedTopic = value;
                    });
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedLevel,
                  dropdownColor: cardColor,
                  style: TextStyle(color: textPrimary),
                  decoration: InputDecoration(
                    labelText: texts.isEnglish ? 'Level' : 'Nivel',
                    labelStyle: TextStyle(color: textSecondary),
                    filled: true,
                    fillColor: inputBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _levels.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(level),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedLevel = value;
                    });
                  },
                ),
                const SizedBox(height: 14),
                _buildField(
                  context: context,
                  controller: _durationController,
                  label: texts.isEnglish
                      ? 'Duration in minutes'
                      : 'Duración en minutos',
                  validator: (value) => _requiredValidator(context, value),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                _buildField(
                  context: context,
                  controller: _contentController,
                  label: texts.isEnglish
                      ? 'Course content'
                      : 'Contenido del curso',
                  validator: (value) => _requiredValidator(context, value),
                  maxLines: 8,
                ),
                const SizedBox(height: 18),
                Text(
                  texts.isEnglish ? 'Course image' : 'Imagen del curso',
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                if (_currentThumbnailUrl.trim().isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          _currentThumbnailUrl,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _removeCurrentThumbnail,
                        icon: const Icon(Icons.delete_outline),
                        label: Text(
                          texts.isEnglish
                              ? 'Remove current image'
                              : 'Quitar imagen actual',
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _pickThumbnail,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(
                      _newThumbnailFile == null
                          ? (texts.isEnglish
                              ? 'Select new image'
                              : 'Seleccionar nueva imagen')
                          : _newThumbnailFile!.name,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  texts.isEnglish ? 'Course video' : 'Video del curso',
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                if (_currentVideoUrl.trim().isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: inputBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          texts.isEnglish
                              ? 'Current video attached'
                              : 'Video actual adjunto',
                          style: TextStyle(color: textSecondary),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _removeCurrentVideo,
                        icon: const Icon(Icons.delete_outline),
                        label: Text(
                          texts.isEnglish
                              ? 'Remove current video'
                              : 'Quitar video actual',
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _pickVideo,
                    icon: const Icon(Icons.video_library_outlined),
                    label: Text(
                      _newVideoFile == null
                          ? (texts.isEnglish
                              ? 'Select new video'
                              : 'Seleccionar nuevo video')
                          : _newVideoFile!.name,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: _isPublished,
                  activeColor: AppThemeHelper.accent,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    texts.isEnglish ? 'Published' : 'Publicado',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    texts.isEnglish
                        ? 'If disabled, the course will stay hidden'
                        : 'Si lo desactivas, el curso quedará oculto',
                    style: TextStyle(color: textSecondary),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _isPublished = value;
                    });
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _updateCourse,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemeHelper.accent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppThemeHelper.accent.withOpacity(0.4),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            texts.isEnglish
                                ? 'Save changes'
                                : 'Guardar cambios',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final inputBg = AppThemeHelper.inputBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: textSecondary),
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}