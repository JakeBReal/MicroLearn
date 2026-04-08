import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class TermsServiceScreen extends StatelessWidget {
  const TermsServiceScreen({super.key});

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
          texts.isEnglish ? 'Terms of service' : 'Términos del servicio',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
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
By using MicroLearn+, you agree to use the app responsibly and lawfully.

You agree:
- Not to misuse the platform
- Not to attempt unauthorized access
- Not to interfere with the app’s normal operation
- To provide truthful account information

MicroLearn+ may update features, content, and policies over time.

We reserve the right to suspend access in cases of misuse or abuse.

The app is provided as-is for educational purposes.

By continuing to use MicroLearn+, you accept these terms.
'''
                : '''
Al usar MicroLearn+, aceptas utilizar la aplicación de forma responsable y legal.

Aceptas:
- No hacer un uso indebido de la plataforma
- No intentar accesos no autorizados
- No interferir con el funcionamiento normal de la app
- Proporcionar información verídica en tu cuenta

MicroLearn+ puede actualizar funciones, contenido y políticas con el tiempo.

Nos reservamos el derecho de suspender el acceso en casos de uso indebido o abuso.

La aplicación se ofrece tal como está con fines educativos.

Al continuar usando MicroLearn+, aceptas estos términos.
''',
            style: TextStyle(color: textSecondary, fontSize: 15, height: 1.55),
          ),
        ),
      ),
    );
  }
}
