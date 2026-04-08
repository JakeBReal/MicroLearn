import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/recommendation_engine.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RecommendationEngine _engine = RecommendationEngine();

  Future<List<RecommendedLesson>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final user = context.read<UserManager>();
    _future ??= _engine.getRecommendations(user: user, limit: 3);
  }

  Future<void> _reloadRecommendations() async {
    final user = context.read<UserManager>();

    setState(() {
      _future = _engine.getRecommendations(user: user, limit: 3);
    });

    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final settings = context.watch<SettingsManager>();
    final texts = AppTexts(settings.language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final cardSecondary = AppThemeHelper.cardBgSecondary(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final greeting = texts.greetingByHour(DateTime.now().hour);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _reloadRecommendations,
          color: AppThemeHelper.accent,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppThemeHelper.accent.withOpacity(0.18),
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(greeting, style: TextStyle(color: textSecondary)),
                        const SizedBox(height: 2),
                        Text(
                          user.name,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _reloadRecommendations,
                    icon: Icon(Icons.refresh, color: textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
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
                    Text(
                      texts.continueLearning,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      texts.isEnglish
                          ? 'These recommendations are generated according to your profile and interests.'
                          : 'Estas recomendaciones se generan según tu perfil y tus intereses.',
                      style: TextStyle(color: textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.interests.isEmpty
                          ? (texts.isEnglish
                              ? 'You can improve your recommendations by selecting interests in your profile.'
                              : 'Puedes mejorar tus recomendaciones seleccionando intereses en tu perfil.')
                          : (texts.isEnglish
                              ? 'Current interests: ${user.interests.join(', ')}'
                              : 'Intereses actuales: ${user.interests.join(', ')}'),
                      style: TextStyle(color: textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, color: AppThemeHelper.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            texts.dailyGoal,
                            style: TextStyle(
                              color: textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            texts.isEnglish
                                ? 'Keep progressing little by little and complete your next lesson.'
                                : 'Sigue avanzando poco a poco y completa tu próxima lección.',
                            style: TextStyle(color: textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                texts.isEnglish
                    ? 'Recommended for you'
                    : 'Recomendadas para ti',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              FutureBuilder<List<RecommendedLesson>>(
                future: _future,
                builder: (context, snapshot) {
                  final isFirstLoad =
                      snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData;

                  if (isFirstLoad) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: CircularProgressIndicator(
                          color: AppThemeHelper.accent,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        texts.isEnglish
                            ? 'Could not load recommendations: ${snapshot.error}'
                            : 'No se pudieron cargar las recomendaciones: ${snapshot.error}',
                        style: TextStyle(color: textSecondary),
                      ),
                    );
                  }

                  final lessons = snapshot.data ?? [];

                  if (lessons.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        texts.isEnglish
                            ? 'There are no recommendations available yet.'
                            : 'Todavía no hay recomendaciones disponibles.',
                        style: TextStyle(color: textSecondary),
                      ),
                    );
                  }

                  return Column(
                    children: lessons.map((lesson) {
                      final data = lesson.data;

                      final title = (data['title'] ?? '').toString().trim();
                      final description =
                          (data['description'] ?? '').toString().trim();
                      final topic = (data['topic'] ?? '').toString().trim();
                      final level = (data['level'] ?? '').toString().trim();

                      final rawDuration = data['durationMinutes'];
                      final durationMinutes = rawDuration is num
                          ? rawDuration.toInt()
                          : int.tryParse(rawDuration?.toString() ?? '') ?? 0;

                      final thumbnailUrl =
                          (data['thumbnailUrl'] ?? '').toString().trim();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (thumbnailUrl.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.network(
                                  thumbnailUrl,
                                  width: double.infinity,
                                  height: 170,
                                  fit: BoxFit.cover,
                                  loadingBuilder:
                                      (context, child, progress) {
                                        if (progress == null) return child;
                                        return Container(
                                          width: double.infinity,
                                          height: 170,
                                          color: cardColor,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppThemeHelper.accent,
                                            ),
                                          ),
                                        );
                                      },
                                  errorBuilder: (_, __, ___) {
                                    return Container(
                                      width: double.infinity,
                                      height: 170,
                                      color: cardColor,
                                      child: Center(
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          color: textSecondary,
                                          size: 40,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            if (thumbnailUrl.isNotEmpty)
                              const SizedBox(height: 14),
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppThemeHelper.accent.withOpacity(0.16),
                                  child: const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    title.isEmpty
                                        ? (texts.isEnglish
                                            ? 'Untitled lesson'
                                            : 'Lección sin título')
                                        : title,
                                    style: TextStyle(
                                      color: textPrimary,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              description.isEmpty
                                  ? (texts.isEnglish
                                      ? 'No description available.'
                                      : 'No hay descripción disponible.')
                                  : description,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (topic.isNotEmpty) _chip(context, topic),
                                if (level.isNotEmpty) _chip(context, level),
                                if (durationMinutes > 0)
                                  _chip(context, '$durationMinutes min'),
                                _chip(context, 'Score ${lesson.score}'),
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
                                icon: const Icon(Icons.arrow_forward),
                                label: Text(
                                  texts.isEnglish
                                      ? 'Open lesson'
                                      : 'Abrir lección',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppThemeHelper.accent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, String text) {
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