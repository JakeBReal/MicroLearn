import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.isEnglish ? 'Privacy policy' : 'Política de privacidad',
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
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            texts.isEnglish
                ? '''
MicroLearn+ collects basic account and learning preference data to personalize your experience.

We may store:
- Name
- Email
- Learning interests
- Preferred level
- Daily learning goal
- Progress inside the app

Your information is used only to improve your learning experience and app functionality.

We do not intentionally share your personal data with third parties without your consent, except when required for essential services such as Firebase Authentication and Firestore.

You can update your profile information inside the app.

By using MicroLearn+, you accept this privacy policy.
'''
                : '''
MicroLearn+ recopila datos básicos de cuenta y preferencias de aprendizaje para personalizar tu experiencia.

Podemos almacenar:
- Nombre
- Correo electrónico
- Intereses de aprendizaje
- Nivel preferido
- Meta diaria de estudio
- Progreso dentro de la aplicación

Tu información se utiliza únicamente para mejorar tu experiencia de aprendizaje y el funcionamiento de la app.

No compartimos intencionalmente tus datos personales con terceros sin tu consentimiento, excepto cuando sea necesario para servicios esenciales como Firebase Authentication y Firestore.

Puedes actualizar tu información de perfil dentro de la app.

Al usar MicroLearn+, aceptas esta política de privacidad.
''',
            style: TextStyle(
              color: textSecondary,
              fontSize: 15,
              height: 1.55,
            ),
          ),
        ),
      ),
    );
  }
}