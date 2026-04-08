import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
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

  Stream<QuerySnapshot<Map<String, dynamic>>> _lessonsStream() {
    return FirebaseFirestore.instance
        .collection('lessons')
        .where('isPublished', isEqualTo: true)
        .snapshots();
  }

  Future<Set<String>> _getCompletedLessons(String uid) async {
    if (uid.trim().isEmpty) return <String>{};

    final snapshot = await FirebaseFirestore.instance
        .collection('user_progress')
        .where('uid', isEqualTo: uid)
        .where('completed', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => (doc.data()['lessonId'] ?? '').toString())
        .where((id) => id.trim().isNotEmpty)
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final settings = context.watch<SettingsManager>();
    final texts = AppTexts(settings.language);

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
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _lessonsStream(),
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
                      ? 'Error loading lessons:\n${snapshot.error}'
                      : 'Error cargando lecciones:\n${snapshot.error}',
                  style: TextStyle(color: textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          final categories = <String>{
            'all',
            ...docs
                .map((doc) => (doc.data()['topic'] ?? '').toString())
                .where((value) => value.trim().isNotEmpty),
          }.toList();

          final levels = <String>{
            'all',
            ...docs
                .map((doc) => (doc.data()['level'] ?? '').toString())
                .where((value) => value.trim().isNotEmpty),
          }.toList();

          final filtered = docs.where((doc) {
            final data = doc.data();

            final title = (data['title'] ?? '').toString();
            final description = (data['description'] ?? '').toString();
            final category = (data['topic'] ?? '').toString();
            final level = (data['level'] ?? '').toString();

            final query = _search.trim().toLowerCase();

            final matchesSearch =
                query.isEmpty ||
                title.toLowerCase().contains(query) ||
                description.toLowerCase().contains(query) ||
                category.toLowerCase().contains(query) ||
                level.toLowerCase().contains(query);

            final matchesCategory =
                _selectedCategory == 'all' || category == _selectedCategory;

            final matchesLevel =
                _selectedLevel == 'all' || level == _selectedLevel;

            return matchesSearch && matchesCategory && matchesLevel;
          }).toList();

          return FutureBuilder<Set<String>>(
            future: _getCompletedLessons(user.uid),
            builder: (context, progressSnapshot) {
              final completedLessons = progressSnapshot.data ?? <String>{};

              return ListView(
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
                    texts.isEnglish
                        ? 'Available lessons'
                        : 'Lecciones disponibles',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (docs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        texts.isEnglish
                            ? 'There are no published lessons yet.'
                            : 'Todavía no hay lecciones publicadas.',
                        style: TextStyle(color: textSecondary),
                      ),
                    )
                  else if (filtered.isEmpty)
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
                  ...filtered.map((doc) {
                    final data = doc.data();

                    final title = (data['title'] ?? '').toString();
                    final description = (data['description'] ?? '').toString();
                    final category = (data['topic'] ?? '').toString();
                    final level = (data['level'] ?? '').toString();

                    final rawDuration = data['durationMinutes'];
                    final durationMinutes = rawDuration is num
                        ? rawDuration.toInt()
                        : int.tryParse(rawDuration?.toString() ?? '') ?? 0;

                    final thumbnailUrl = (data['thumbnailUrl'] ?? '')
                        .toString();
                    final videoUrl = (data['videoUrl'] ?? '').toString();

                    final isCompleted = completedLessons.contains(doc.id);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (thumbnailUrl.trim().isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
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
                                    height: 180,
                                    color: cardColor,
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
                          if (thumbnailUrl.trim().isNotEmpty)
                            const SizedBox(height: 14),
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppThemeHelper.accent
                                    .withOpacity(0.15),
                                child: const Icon(
                                  Icons.menu_book,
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
                          const SizedBox(height: 12),
                          Text(
                            description,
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
                              if (category.trim().isNotEmpty)
                                _tag(context, category),
                              if (level.trim().isNotEmpty) _tag(context, level),
                              if (durationMinutes > 0)
                                _tag(context, '$durationMinutes min'),
                              if (videoUrl.trim().isNotEmpty)
                                _tag(context, 'Video'),
                              if (isCompleted)
                                _tag(
                                  context,
                                  texts.isEnglish
                                      ? '✔ Completed'
                                      : '✔ Completado',
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: isCompleted
                                  ? null
                                  : () {
                                      Navigator.pushNamed(
                                        context,
                                        '/lesson-detail',
                                        arguments: doc.id,
                                      );
                                    },
                              icon: Icon(
                                isCompleted
                                    ? Icons.check_circle
                                    : Icons.arrow_forward,
                              ),
                              label: Text(
                                isCompleted
                                    ? (texts.isEnglish
                                          ? 'Completed'
                                          : 'Completado')
                                    : (texts.isEnglish
                                          ? 'Open lesson'
                                          : 'Abrir lección'),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isCompleted
                                    ? Colors.green
                                    : AppThemeHelper.accent,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.green
                                    .withOpacity(0.7),
                                disabledForegroundColor: Colors.white,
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
                  }),
                ],
              );
            },
          );
        },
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
