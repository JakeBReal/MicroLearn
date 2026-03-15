import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/notification_service.dart';
import '../../core/settings_manager.dart';
import 'learning_preferences_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _handleNotifications(BuildContext context, bool value) async {
    final settings = context.read<SettingsManager>();

    if (value) {
      final granted = await NotificationService.instance.requestPermission();

      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se otorgó permiso para notificaciones'),
            ),
          );
        }
        settings.setNotificationsEnabled(false);
        return;
      }

      await NotificationService.instance.enableDailyReminder();
      settings.setNotificationsEnabled(true);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notificaciones activadas correctamente'),
          ),
        );
      }
    } else {
      await NotificationService.instance.cancelDailyReminder();
      settings.setNotificationsEnabled(false);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notificaciones desactivadas')),
        );
      }
    }
  }

  Future<void> _sendTestNotification(BuildContext context) async {
    await NotificationService.instance.showInstantNotification(
      title: 'MicroLearn+',
      body: 'Esta es una notificación de prueba en tu Android 📱',
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notificación de prueba enviada')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          texts.settingsTitle,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.appPreferences,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.appPreferencesSubtitle,
                    style: TextStyle(color: textSecondary, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              texts.general,
              style: TextStyle(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildSwitchTile(
              context: context,
              icon: Icons.notifications_none,
              title: texts.notifications,
              subtitle: texts.isEnglish
                  ? 'Enable real reminders on your Android'
                  : 'Activa recordatorios reales en tu Android',
              value: settings.notificationsEnabled,
              onChanged: (value) => _handleNotifications(context, value),
            ),
            const SizedBox(height: 12),
            _buildActionTile(
              context: context,
              icon: Icons.notification_important_outlined,
              title: texts.sendTestNotification,
              subtitle: texts.isEnglish
                  ? 'Check right now that it reaches your phone'
                  : 'Comprueba ahora mismo que sí llega al celular',
              onTap: () => _sendTestNotification(context),
            ),
            const SizedBox(height: 12),
            _buildSwitchTile(
              context: context,
              icon: Icons.dark_mode_outlined,
              title: texts.darkMode,
              subtitle: texts.isEnglish
                  ? 'Change the visual theme of the whole app'
                  : 'Cambia el tema visual de toda la app',
              value: settings.darkModeEnabled,
              onChanged: (value) {
                context.read<SettingsManager>().setDarkMode(value);
              },
            ),
            const SizedBox(height: 12),
            _buildActionTile(
              context: context,
              icon: Icons.school_outlined,
              title: texts.learningPreferences,
              subtitle: texts.preferencesLearningSubtitle,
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
            _buildLanguageTile(context, settings.language),
            const SizedBox(height: 24),
            Text(
              texts.isEnglish ? 'Information' : 'Información',
              style: TextStyle(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoTile(
              context: context,
              icon: Icons.info_outline,
              title: texts.appVersion,
              subtitle: 'MicroLearn+ v1.0.0',
            ),
            const SizedBox(height: 12),
            _buildInfoTile(
              context: context,
              icon: Icons.school_outlined,
              title: texts.project,
              subtitle: texts.isEnglish
                  ? 'University project developed in Flutter'
                  : 'Entrega universitaria desarrollada en Flutter',
            ),
            const SizedBox(height: 12),
            _buildInfoTile(
              context: context,
              icon: Icons.code,
              title: texts.technologies,
              subtitle: texts.isEnglish
                  ? 'Flutter, Provider and local notifications'
                  : 'Flutter, Provider y notificaciones locales',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: CircleAvatar(
          backgroundColor: AppThemeHelper.inputBg(context),
          child: Icon(icon, color: textPrimary),
        ),
        title: Text(
          title,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, style: TextStyle(color: textSecondary)),
        activeColor: AppThemeHelper.accent,
      ),
    );
  }

  Widget _buildActionTile({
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
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, style: TextStyle(color: textSecondary)),
        trailing: Icon(Icons.chevron_right, color: textSecondary),
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context, String currentLanguage) {
    final texts = AppTexts(currentLanguage);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final languages = ['Español', 'English'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppThemeHelper.inputBg(context),
            child: Icon(Icons.language, color: textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  texts.languageText,
                  style: TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  texts.isEnglish
                      ? 'Select the app language'
                      : 'Selecciona el idioma de la app',
                  style: TextStyle(color: textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: currentLanguage,
            dropdownColor: cardColor,
            style: TextStyle(color: textPrimary),
            underline: const SizedBox(),
            iconEnabledColor: textPrimary,
            items: languages
                .map(
                  (language) => DropdownMenuItem<String>(
                    value: language,
                    child: Text(language),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                context.read<SettingsManager>().setLanguage(value);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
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
        leading: CircleAvatar(
          backgroundColor: AppThemeHelper.inputBg(context),
          child: Icon(icon, color: textPrimary),
        ),
        title: Text(
          title,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, style: TextStyle(color: textSecondary)),
      ),
    );
  }
}
