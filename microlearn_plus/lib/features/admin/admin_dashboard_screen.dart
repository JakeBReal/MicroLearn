import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<_AdminDashboardStats> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = _loadStats();
  }

  Future<_AdminDashboardStats> _loadStats() async {
    final firestore = FirebaseFirestore.instance;

    final usersFuture = firestore.collection('users').get();
    final lessonsFuture = firestore
        .collection('lessons')
        .where('isPublished', isEqualTo: true)
        .get();
    final quizzesFuture = firestore.collection('quizzes').get();
    final openTicketsFuture = firestore
        .collection('support_tickets')
        .where('status', isEqualTo: 'open')
        .get();
    final inProgressTicketsFuture = firestore
        .collection('support_tickets')
        .where('status', isEqualTo: 'in_progress')
        .get();
    final closedTicketsFuture = firestore
        .collection('support_tickets')
        .where('status', isEqualTo: 'closed')
        .get();
    final completedLessonsFuture = firestore
        .collection('user_progress')
        .where('completed', isEqualTo: true)
        .get();

    final results = await Future.wait([
      usersFuture,
      lessonsFuture,
      quizzesFuture,
      openTicketsFuture,
      inProgressTicketsFuture,
      closedTicketsFuture,
      completedLessonsFuture,
    ]);

    return _AdminDashboardStats(
      totalUsers: (results[0] as QuerySnapshot).docs.length,
      publishedLessons: (results[1] as QuerySnapshot).docs.length,
      totalQuizzes: (results[2] as QuerySnapshot).docs.length,
      openTickets: (results[3] as QuerySnapshot).docs.length,
      inProgressTickets: (results[4] as QuerySnapshot).docs.length,
      closedTickets: (results[5] as QuerySnapshot).docs.length,
      completedLessons: (results[6] as QuerySnapshot).docs.length,
    );
  }

  Future<void> _refresh() async {
    final future = _loadStats();

    setState(() {
      _statsFuture = future;
    });

    await future;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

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
        title: Text(
          texts.isEnglish ? 'Admin dashboard' : 'Dashboard admin',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: FutureBuilder<_AdminDashboardStats>(
        future: _statsFuture,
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
                      ? 'Could not load dashboard: ${snapshot.error}'
                      : 'No se pudo cargar el dashboard: ${snapshot.error}',
                  style: TextStyle(color: textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final stats = snapshot.data;

          if (stats == null) {
            return Center(
              child: Text(
                texts.isEnglish
                    ? 'No dashboard data available'
                    : 'No hay datos disponibles',
                style: TextStyle(color: textSecondary),
              ),
            );
          }

          final totalTickets =
              stats.openTickets + stats.inProgressTickets + stats.closedTickets;

          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppThemeHelper.accent,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              children: [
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
                        texts.isEnglish
                            ? 'Platform overview'
                            : 'Resumen de la plataforma',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        texts.isEnglish
                            ? 'Monitor users, lessons, quizzes, progress, and support.'
                            : 'Monitorea usuarios, lecciones, quizzes, progreso y soporte.',
                        style: TextStyle(color: textSecondary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StatCard(
                      icon: Icons.people_alt_outlined,
                      title: texts.isEnglish ? 'Users' : 'Usuarios',
                      value: stats.totalUsers.toString(),
                    ),
                    _StatCard(
                      icon: Icons.menu_book_outlined,
                      title: texts.isEnglish
                          ? 'Published lessons'
                          : 'Lecciones publicadas',
                      value: stats.publishedLessons.toString(),
                    ),
                    _StatCard(
                      icon: Icons.quiz_outlined,
                      title: texts.isEnglish ? 'Quizzes' : 'Quizzes',
                      value: stats.totalQuizzes.toString(),
                    ),
                    _StatCard(
                      icon: Icons.check_circle_outline,
                      title: texts.isEnglish
                          ? 'Completed lessons'
                          : 'Lecciones completadas',
                      value: stats.completedLessons.toString(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  texts.isEnglish ? 'Support tickets' : 'Tickets de soporte',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      _TicketRow(
                        label: texts.isEnglish ? 'Open' : 'Abiertos',
                        value: stats.openTickets,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 12),
                      _TicketRow(
                        label: texts.isEnglish ? 'In progress' : 'En progreso',
                        value: stats.inProgressTickets,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _TicketRow(
                        label: texts.isEnglish ? 'Closed' : 'Cerrados',
                        value: stats.closedTickets,
                        color: Colors.green,
                      ),
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            texts.isEnglish ? 'Total tickets' : 'Total tickets',
                            style: TextStyle(
                              color: textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            totalTickets.toString(),
                            style: TextStyle(
                              color: textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  texts.isEnglish ? 'Quick insights' : 'Insights rápidos',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InsightLine(
                        text: texts.isEnglish
                            ? 'There are ${stats.totalUsers} registered users on the platform.'
                            : 'Hay ${stats.totalUsers} usuarios registrados en la plataforma.',
                      ),
                      const SizedBox(height: 10),
                      _InsightLine(
                        text: texts.isEnglish
                            ? '${stats.publishedLessons} lessons are currently published.'
                            : 'Actualmente hay ${stats.publishedLessons} lecciones publicadas.',
                      ),
                      const SizedBox(height: 10),
                      _InsightLine(
                        text: texts.isEnglish
                            ? '${stats.totalQuizzes} quizzes are available for reinforcement.'
                            : 'Hay ${stats.totalQuizzes} quizzes disponibles para refuerzo.',
                      ),
                      const SizedBox(height: 10),
                      _InsightLine(
                        text: texts.isEnglish
                            ? 'Users have completed ${stats.completedLessons} lessons in total.'
                            : 'Los usuarios han completado ${stats.completedLessons} lecciones en total.',
                      ),
                    ],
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

class _AdminDashboardStats {
  final int totalUsers;
  final int publishedLessons;
  final int totalQuizzes;
  final int openTickets;
  final int inProgressTickets;
  final int closedTickets;
  final int completedLessons;

  const _AdminDashboardStats({
    required this.totalUsers,
    required this.publishedLessons,
    required this.totalQuizzes,
    required this.openTickets,
    required this.inProgressTickets,
    required this.closedTickets,
    required this.completedLessons,
  });
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppThemeHelper.accent.withOpacity(0.16),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: TextStyle(
              color: textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 14,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _TicketRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 8,
          backgroundColor: color.withOpacity(0.2),
          child: CircleAvatar(radius: 4, backgroundColor: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: TextStyle(color: textSecondary)),
        ),
        Text(
          value.toString(),
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _InsightLine extends StatelessWidget {
  final String text;

  const _InsightLine({required this.text});

  @override
  Widget build(BuildContext context) {
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.bolt_outlined, size: 18, color: AppThemeHelper.accent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: textSecondary, height: 1.4),
          ),
        ),
      ],
    );
  }
}