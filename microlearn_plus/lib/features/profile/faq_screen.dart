import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final faqs = [
      {
        'questionEs': '¿Cómo cambio mi contraseña?',
        'answerEs':
            'Ve a Perfil > Seguridad > Cambiar contraseña. Debes escribir tu contraseña actual y luego la nueva.',
        'questionEn': 'How do I change my password?',
        'answerEn':
            'Go to Profile > Security > Change password. You need your current password and the new one.',
      },
      {
        'questionEs': '¿Cómo recupero mi cuenta si olvidé la clave?',
        'answerEs':
            'En Perfil > Seguridad puedes enviar un correo de recuperación a tu email asociado.',
        'questionEn': 'How do I recover my account if I forgot my password?',
        'answerEn':
            'In Profile > Security you can send a recovery email to your associated email address.',
      },
      {
        'questionEs': '¿Cómo cambio mis intereses o nivel?',
        'answerEs':
            'Ve a Perfil > Preferencias de aprendizaje para actualizar temas, nivel, objetivo y tiempo diario.',
        'questionEn': 'How do I change my interests or level?',
        'answerEn':
            'Go to Profile > Learning preferences to update topics, level, goal, and daily time.',
      },
      {
        'questionEs': '¿Necesito internet para usar MicroLearn+?',
        'answerEs':
            'Por ahora sí. La aplicación usa Firebase para autenticación y almacenamiento de datos.',
        'questionEn': 'Do I need internet to use MicroLearn+?',
        'answerEn':
            'For now, yes. The app uses Firebase for authentication and data storage.',
      },
      {
        'questionEs': '¿Por qué me aparece el onboarding?',
        'answerEs':
            'El onboarding aparece cuando el perfil aún no tiene guardadas las preferencias o no se ha completado correctamente.',
        'questionEn': 'Why does onboarding appear again?',
        'answerEn':
            'Onboarding appears when your preferences have not been saved yet or the process was not completed correctly.',
      },
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish
              ? 'Frequently asked questions'
              : 'Preguntas frecuentes',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        itemCount: faqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final faq = faqs[index];

          return Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: ExpansionTile(
              iconColor: textPrimary,
              collapsedIconColor: textSecondary,
              title: Text(
                texts.isEnglish ? faq['questionEn']! : faq['questionEs']!,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    texts.isEnglish ? faq['answerEn']! : faq['answerEs']!,
                    style: TextStyle(color: textSecondary, height: 1.4),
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
