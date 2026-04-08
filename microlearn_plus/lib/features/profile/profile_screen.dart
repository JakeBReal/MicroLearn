import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';
import '../../core/topic_helper.dart';
import '../../core/user_manager.dart';
import '../../core/user_profile_service.dart';
import '../../services/profile_image_service.dart';
import '../auth/auth_gate.dart';
import 'edit_profile_screen.dart';
import 'help_support_screen.dart';
import 'learning_preferences_screen.dart';
import 'security_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changeProfilePhoto(BuildContext context) async {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'No authenticated user found'
                : 'No se encontró un usuario autenticado',
          ),
        ),
      );
      return;
    }

    try {
      final imageService = ProfileImageService();
      final pickedFile = await imageService.pickImageFromGallery();

      if (pickedFile == null) return;

      final photoUrl = await imageService.uploadProfileImage(
        user: firebaseUser,
        imageFile: pickedFile,
      );

      await UserProfileService().updatePhotoUrl(
        uid: firebaseUser.uid,
        photoUrl: photoUrl,
      );

      if (!context.mounted) return;

      context.read<UserManager>().updatePhoto(photoUrl);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Profile photo updated'
                : 'Foto de perfil actualizada',
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Could not update photo'
                : 'No se pudo actualizar la foto',
          ),
        ),
      );
    }
  }

  void _logout(BuildContext context) {
    final texts = AppTexts(context.read<SettingsManager>().language);

    showDialog(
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
            texts.logout,
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            texts.isEnglish
                ? 'Are you sure you want to log out?'
                : '¿Seguro que deseas cerrar sesión?',
            style: TextStyle(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                texts.isEnglish ? 'Cancel' : 'Cancelar',
                style: TextStyle(color: textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                await context.read<UserManager>().logout();

                if (!context.mounted) return;

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthGate()),
                  (_) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(texts.isEnglish ? 'Log out' : 'Salir'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserManager>();
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final displayName = user.name.trim().isEmpty ? 'Usuario' : user.name;
    final displayEmail = user.email.trim().isEmpty
        ? 'usuario@microlearn.com'
        : user.email;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          texts.profileTitle,
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: AppThemeHelper.accent,
                        backgroundImage: user.photoUrl.trim().isNotEmpty
                            ? NetworkImage(user.photoUrl)
                            : null,
                        child: user.photoUrl.trim().isEmpty
                            ? Text(
                                user.initials,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: InkWell(
                          onTap: () => _changeProfilePhoto(context),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppThemeHelper.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: cardColor,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    displayName,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayEmail,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (user.interests.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: user.interests.map((interest) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            TopicHelper.withEmoji(interest),
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                    label: Text(texts.editProfile),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemeHelper.accent,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildOptionCard(
              context: context,
              icon: Icons.person_outline,
              title: texts.personalInfo,
              subtitle: texts.isEnglish
                  ? 'Name, email and basic details'
                  : 'Nombre, correo y datos básicos',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildOptionCard(
              context: context,
              icon: Icons.school_outlined,
              title: texts.learningPreferences,
              subtitle: texts.isEnglish
                  ? 'Topics, level, goal and daily time'
                  : 'Temas, nivel, objetivo y tiempo diario',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LearningPreferencesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildOptionCard(
              context: context,
              icon: Icons.settings_outlined,
              title: texts.settingsTitle,
              subtitle: texts.isEnglish
                  ? 'Notifications, language and appearance'
                  : 'Notificaciones, idioma y apariencia',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildOptionCard(
              context: context,
              icon: Icons.lock_outline,
              title: texts.security,
              subtitle: texts.isEnglish
                  ? 'Password and account access'
                  : 'Contraseña y acceso de la cuenta',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SecurityScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildOptionCard(
              context: context,
              icon: Icons.help_outline,
              title: texts.helpSupport,
              subtitle: texts.isEnglish
                  ? 'Frequently asked questions and support'
                  : 'Preguntas frecuentes y asistencia',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HelpSupportScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: Text(
                  texts.logout,
                  style: const TextStyle(color: Colors.redAccent),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppThemeHelper.inputBg(context),
          child: Icon(icon, color: textPrimary),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: textSecondary),
        ),
        trailing: Icon(Icons.chevron_right, color: textSecondary),
      ),
    );
  }
}