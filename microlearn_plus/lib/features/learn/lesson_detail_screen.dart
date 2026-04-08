import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';
import '../../core/user_progress_service.dart';
import '../../shared/widgets/video_player_widget.dart';
import 'quiz_screen.dart';

class LessonDetailScreen extends StatefulWidget {
  final String lessonId;

  const LessonDetailScreen({super.key, required this.lessonId});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  late final Future<DocumentSnapshot<Map<String, dynamic>>> _lessonFuture;

  @override
  void initState() {
    super.initState();

    _lessonFuture = FirebaseFirestore.instance
        .collection('lessons')
        .doc(widget.lessonId)
        .get();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final user = context.read<UserManager>();

      if (user.uid.isNotEmpty) {
        await UserProgressService().markLessonStarted(
          uid: user.uid,
          lessonId: widget.lessonId,
        );
      }
    });
  }

  Future<void> _startQuiz(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => QuizScreen(lessonId: widget.lessonId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsManager>();
    final texts = AppTexts(settings.language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final cardSecondary = AppThemeHelper.cardBgSecondary(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          texts.lessonDetail,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _lessonFuture,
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
                padding: const EdgeInsets.all(24),
                child: Text(
                  texts.isEnglish
                      ? 'Error loading lesson: ${snapshot.error}'
                      : 'Error cargando la lección: ${snapshot.error}',
                  style: TextStyle(color: textPrimary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final doc = snapshot.data;

          if (doc == null || !doc.exists || doc.data() == null) {
            return Center(
              child: Text(
                texts.lessonNotFound,
                style: TextStyle(color: textPrimary),
              ),
            );
          }

          final data = doc.data()!;

          final title = (data['title'] ?? '').toString().trim();
          final description = (data['description'] ?? '').toString().trim();
          final content = (data['content'] ?? '').toString().trim();
          final topic = (data['topic'] ?? '').toString().trim();
          final level = (data['level'] ?? '').toString().trim();

          final rawDuration = data['durationMinutes'];
          final durationMinutes = rawDuration is num
              ? rawDuration.toInt()
              : int.tryParse(rawDuration?.toString() ?? '') ?? 0;

          final thumbnailUrl = (data['thumbnailUrl'] ?? '').toString().trim();
          final videoUrl = (data['videoUrl'] ?? '').toString().trim();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppThemeHelper.accent.withOpacity(
                          0.22,
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        title.isEmpty ? texts.lessonDetail : title,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description.isEmpty
                            ? (texts.isEnglish
                                  ? 'No description available'
                                  : 'No hay descripción disponible')
                            : description,
                        style: TextStyle(color: textSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (topic.isNotEmpty) _buildTag(context, topic),
                          if (level.isNotEmpty) _buildTag(context, level),
                          if (durationMinutes > 0)
                            _buildTag(context, '$durationMinutes min'),
                          if (videoUrl.isNotEmpty)
                            _buildTag(
                              context,
                              texts.isEnglish
                                  ? 'Video included'
                                  : 'Incluye video',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                if (thumbnailUrl.isNotEmpty) ...[
                  Text(
                    texts.isEnglish ? 'Course image' : 'Imagen del curso',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.network(
                        thumbnailUrl,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return SizedBox(
                            height: 220,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppThemeHelper.accent,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) {
                          return SizedBox(
                            height: 220,
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: textSecondary,
                                size: 42,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                if (videoUrl.isNotEmpty) ...[
                  Text(
                    texts.isEnglish ? 'Lesson video' : 'Video de la lección',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: VideoPlayerWidget(videoUrl: videoUrl),
                  ),
                  const SizedBox(height: 24),
                ],

                Text(
                  texts.lessonContent,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    content.isEmpty
                        ? (texts.isEnglish
                              ? 'No lesson content available'
                              : 'No hay contenido disponible para esta lección')
                        : content,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  texts.requiredMiniChallenge,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texts.requiredMiniChallengeDescription,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        texts.isEnglish
                            ? 'Complete the quiz to reinforce what you learned in this lesson.'
                            : 'Completa el quiz para reforzar lo aprendido en esta lección.',
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppThemeHelper.accent, AppThemeHelper.accent2],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () => _startQuiz(context),
                      icon: const Icon(Icons.quiz_outlined),
                      label: Text(texts.solveMiniChallenge),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.transparent,
                        disabledForegroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text) {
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
