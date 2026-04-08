import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';
import '../../core/user_manager.dart';
import '../../features/profile/admin_support_screen.dart';
import 'admin_create_course_screen.dart';
import 'admin_dashboard_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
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
            texts.isEnglish ? 'Sign out' : 'Cerrar sesión',
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          ),
          content: Text(
            texts.isEnglish
                ? 'Do you want to sign out of the admin panel?'
                : '¿Deseas cerrar sesión del panel admin?',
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
              child: Text(texts.isEnglish ? 'Sign out' : 'Salir'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;
    if (!context.mounted) return;

    await context.read<UserManager>().logout();
  }

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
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
          texts.isEnglish ? 'Admin panel' : 'Panel de administración',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
        actions: [
          IconButton(
            tooltip: texts.isEnglish ? 'Sign out' : 'Cerrar sesión',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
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
                      ? 'Welcome to the admin center'
                      : 'Bienvenido al centro de administración',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  texts.isEnglish
                      ? 'Manage the platform from one place.'
                      : 'Gestiona la plataforma desde un solo lugar.',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.08,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _AdminCard(
                title: texts.isEnglish ? 'Dashboard' : 'Dashboard',
                subtitle: texts.isEnglish
                    ? 'View platform metrics'
                    : 'Ver métricas de la plataforma',
                icon: Icons.dashboard_outlined,
                onTap: () => _openScreen(context, const AdminDashboardScreen()),
              ),
              _AdminCard(
                title: texts.isEnglish ? 'Courses' : 'Cursos',
                subtitle: texts.isEnglish
                    ? 'Manage all lessons'
                    : 'Gestionar todas las lecciones',
                icon: Icons.menu_book_outlined,
                onTap: () => _openScreen(context, const AdminCoursesScreen()),
              ),
              _AdminCard(
                title: texts.isEnglish ? 'Create course' : 'Crear curso',
                subtitle: texts.isEnglish
                    ? 'Add a new lesson'
                    : 'Agregar una nueva lección',
                icon: Icons.add_box_outlined,
                onTap: () => _openScreen(context, const CreateCourseScreen()),
              ),
              _AdminCard(
                title: texts.isEnglish ? 'Support' : 'Soporte',
                subtitle: texts.isEnglish
                    ? 'Review user reports'
                    : 'Revisar reportes de usuarios',
                icon: Icons.support_agent_outlined,
                onTap: () => _openScreen(context, const AdminSupportScreen()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            texts.isEnglish ? 'Quick actions' : 'Accesos rápidos',
            style: TextStyle(
              color: textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _QuickActionTile(
            icon: Icons.dashboard_outlined,
            title: texts.isEnglish ? 'Open dashboard' : 'Abrir dashboard',
            subtitle: texts.isEnglish
                ? 'Users, lessons, quizzes, progress and tickets'
                : 'Usuarios, lecciones, quizzes, progreso y tickets',
            onTap: () => _openScreen(context, const AdminDashboardScreen()),
          ),
          const SizedBox(height: 10),
          _QuickActionTile(
            icon: Icons.menu_book_outlined,
            title: texts.isEnglish ? 'Manage courses' : 'Gestionar cursos',
            subtitle: texts.isEnglish
                ? 'Publish, hide, edit or delete lessons'
                : 'Publicar, ocultar, editar o eliminar lecciones',
            onTap: () => _openScreen(context, const AdminCoursesScreen()),
          ),
          const SizedBox(height: 10),
          _QuickActionTile(
            icon: Icons.add_box_outlined,
            title: texts.isEnglish ? 'Create a course' : 'Crear un curso',
            subtitle: texts.isEnglish
                ? 'Open the course creation form'
                : 'Abrir el formulario para crear cursos',
            onTap: () => _openScreen(context, const CreateCourseScreen()),
          ),
          const SizedBox(height: 10),
          _QuickActionTile(
            icon: Icons.support_agent_outlined,
            title: texts.isEnglish
                ? 'Review support tickets'
                : 'Revisar tickets de soporte',
            subtitle: texts.isEnglish
                ? 'Check open, in-progress and closed reports'
                : 'Ver reportes abiertos, en progreso y cerrados',
            onTap: () => _openScreen(context, const AdminSupportScreen()),
          ),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _AdminCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: AppThemeHelper.accent.withOpacity(0.16),
                child: Icon(icon, color: Colors.white),
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppThemeHelper.accent.withOpacity(0.16),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
