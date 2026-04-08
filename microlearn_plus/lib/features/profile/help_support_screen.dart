import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';
import 'contact_support_screen.dart';
import 'faq_screen.dart';
import 'privacy_policy_screen.dart';
import 'report_problem_screen.dart';
import 'terms_service_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.helpSupport,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          children: [
            _buildCard(
              context: context,
              icon: Icons.help_outline,
              title: texts.isEnglish
                  ? 'Frequently asked questions'
                  : 'Preguntas frecuentes',
              subtitle: texts.isEnglish
                  ? 'Answers to the most common questions'
                  : 'Respuestas a dudas comunes',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FaqScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              icon: Icons.bug_report_outlined,
              title: texts.isEnglish
                  ? 'Report a problem'
                  : 'Reportar un problema',
              subtitle: texts.isEnglish
                  ? 'Tell us about bugs or issues'
                  : 'Informa errores o fallos de la app',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportProblemScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              icon: Icons.email_outlined,
              title: texts.isEnglish ? 'Contact support' : 'Contactar soporte',
              subtitle: 'support@microlearn.app',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ContactSupportScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              icon: Icons.privacy_tip_outlined,
              title: texts.isEnglish
                  ? 'Privacy policy'
                  : 'Política de privacidad',
              subtitle: texts.isEnglish
                  ? 'How your information is used'
                  : 'Cómo se usa tu información',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              icon: Icons.description_outlined,
              title: texts.isEnglish
                  ? 'Terms of service'
                  : 'Términos del servicio',
              subtitle: texts.isEnglish
                  ? 'Rules and conditions of use'
                  : 'Reglas y condiciones de uso',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TermsServiceScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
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
}
