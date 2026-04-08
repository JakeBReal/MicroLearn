// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class SecurityScreen extends StatelessWidget {
//   const SecurityScreen({super.key});

//   Future<void> _sendPasswordReset(BuildContext context) async {
//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null || user.email == null || user.email!.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('No hay un correo asociado a esta cuenta'),
//         ),
//       );
//       return;
//     }

//     try {
//       await FirebaseAuth.instance.sendPasswordResetEmail(
//         email: user.email!.trim(),
//       );

//       if (!context.mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Se envió el correo para restablecer la contraseña'),
//         ),
//       );
//     } on FirebaseAuthException catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             e.message ?? 'No se pudo enviar el correo de recuperación',
//           ),
//         ),
//       );
//     } catch (_) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Ocurrió un error inesperado')),
//       );
//     }
//   }

//   String _getProviderLabel(User? user) {
//     if (user == null || user.providerData.isEmpty) {
//       return 'Desconocido';
//     }

//     final providerId = user.providerData.last.providerId;

//     switch (providerId) {
//       case 'password':
//         return 'Correo y contraseña';
//       case 'google.com':
//         return 'Google';
//       case 'facebook.com':
//         return 'Facebook';
//       case 'github.com':
//         return 'GitHub';
//       default:
//         return providerId;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;

//     return Scaffold(
//       appBar: AppBar(title: const Text('Seguridad')),
//       body: ListView(
//         children: [
//           ListTile(
//             leading: const Icon(Icons.email_outlined),
//             title: const Text('Correo'),
//             subtitle: Text(user?.email ?? 'Sin correo'),
//           ),
//           ListTile(
//             leading: const Icon(Icons.login),
//             title: const Text('Método de acceso'),
//             subtitle: Text(_getProviderLabel(user)),
//           ),
//           ListTile(
//             leading: const Icon(Icons.lock_reset_outlined),
//             title: const Text('Restablecer contraseña'),
//             subtitle: const Text('Enviar correo de recuperación'),
//             onTap: () => _sendPasswordReset(context),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/app_theme_helper.dart';
import '../../core/settings_manager.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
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

    final providerIds = user.providerData.map((e) => e.providerId).toList();
    final isPasswordUser = providerIds.contains('password');

    if (!isPasswordUser) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'This account does not use password login'
                : 'Esta cuenta no usa inicio de sesión con contraseña',
          ),
        ),
      );
      return;
    }

    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Complete all fields'
                : 'Completa todos los campos',
          ),
        ),
      );
      return;
    }

    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'New password must be at least 6 characters'
                : 'La nueva contraseña debe tener al menos 6 caracteres',
          ),
        ),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Passwords do not match'
                : 'Las contraseñas no coinciden',
          ),
        ),
      );
      return;
    }

    if (user.email == null || user.email!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'This account has no associated email'
                : 'Esta cuenta no tiene un correo asociado',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!.trim(),
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Password changed successfully'
                : 'Contraseña cambiada correctamente',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          message = texts.isEnglish
              ? 'Current password is incorrect'
              : 'La contraseña actual es incorrecta';
          break;
        case 'weak-password':
          message = texts.isEnglish
              ? 'The new password is too weak'
              : 'La nueva contraseña es muy débil';
          break;
        case 'requires-recent-login':
          message = texts.isEnglish
              ? 'Please sign in again and try once more'
              : 'Vuelve a iniciar sesión e inténtalo otra vez';
          break;
        default:
          message =
              e.message ??
              (texts.isEnglish
                  ? 'Could not change password'
                  : 'No se pudo cambiar la contraseña');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish ? 'Unexpected error' : 'Error inesperado',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _sendRecoveryEmail() async {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.email == null || user.email!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'No associated email found'
                : 'No se encontró un correo asociado',
          ),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: user.email!.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Recovery email sent'
                : 'Correo de recuperación enviado',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ??
                (texts.isEnglish
                    ? 'Could not send recovery email'
                    : 'No se pudo enviar el correo de recuperación'),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish ? 'Unexpected error' : 'Error inesperado',
          ),
        ),
      );
    }
  }

  String _providerLabel(User? user, AppTexts texts) {
    if (user == null || user.providerData.isEmpty) {
      return texts.isEnglish ? 'Unknown' : 'Desconocido';
    }

    final providerId = user.providerData.last.providerId;

    switch (providerId) {
      case 'password':
        return texts.isEnglish ? 'Email and password' : 'Correo y contraseña';
      case 'google.com':
        return 'Google';
      case 'facebook.com':
        return 'Facebook';
      case 'github.com':
        return 'GitHub';
      default:
        return providerId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);
    final user = FirebaseAuth.instance.currentUser;

    final bgColor = AppThemeHelper.scaffoldBg(context);
    final cardColor = AppThemeHelper.cardBg(context);
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    final providerIds =
        user?.providerData.map((e) => e.providerId).toList() ?? [];
    final isPasswordUser = providerIds.contains('password');

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          texts.security,
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.isEnglish ? 'Account access' : 'Acceso de la cuenta',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppThemeHelper.inputBg(context),
                      child: Icon(Icons.email_outlined, color: textPrimary),
                    ),
                    title: Text(
                      user?.email ??
                          (texts.isEnglish ? 'No email' : 'Sin correo'),
                      style: TextStyle(color: textPrimary),
                    ),
                    subtitle: Text(
                      texts.isEnglish ? 'Associated email' : 'Correo asociado',
                      style: TextStyle(color: textSecondary),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppThemeHelper.inputBg(context),
                      child: Icon(Icons.login, color: textPrimary),
                    ),
                    title: Text(
                      _providerLabel(user, texts),
                      style: TextStyle(color: textPrimary),
                    ),
                    subtitle: Text(
                      texts.isEnglish ? 'Login method' : 'Método de acceso',
                      style: TextStyle(color: textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.isEnglish ? 'Change password' : 'Cambiar contraseña',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPasswordUser
                        ? (texts.isEnglish
                              ? 'Change it directly from the app'
                              : 'Cámbiala directamente desde la app')
                        : (texts.isEnglish
                              ? 'Password change is only available for email/password accounts'
                              : 'El cambio de contraseña solo está disponible para cuentas de correo y contraseña'),
                    style: TextStyle(color: textSecondary),
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    context: context,
                    controller: _currentPasswordController,
                    label: texts.isEnglish
                        ? 'Current password'
                        : 'Contraseña actual',
                    obscureText: _obscureCurrent,
                    enabled: isPasswordUser && !_isLoading,
                    onToggle: () {
                      setState(() {
                        _obscureCurrent = !_obscureCurrent;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    context: context,
                    controller: _newPasswordController,
                    label: texts.isEnglish
                        ? 'New password'
                        : 'Nueva contraseña',
                    obscureText: _obscureNew,
                    enabled: isPasswordUser && !_isLoading,
                    onToggle: () {
                      setState(() {
                        _obscureNew = !_obscureNew;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    context: context,
                    controller: _confirmPasswordController,
                    label: texts.isEnglish
                        ? 'Confirm new password'
                        : 'Confirmar nueva contraseña',
                    obscureText: _obscureConfirm,
                    enabled: isPasswordUser && !_isLoading,
                    onToggle: () {
                      setState(() {
                        _obscureConfirm = !_obscureConfirm;
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isPasswordUser && !_isLoading
                          ? _changePassword
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemeHelper.accent,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppThemeHelper.accent
                            .withOpacity(0.4),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              texts.isEnglish
                                  ? 'Update password'
                                  : 'Actualizar contraseña',
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.isEnglish ? 'Recovery' : 'Recuperación',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts.isEnglish
                        ? 'Use this only if you forget your password'
                        : 'Usa esto solo si olvidas tu contraseña',
                    style: TextStyle(color: textSecondary),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _sendRecoveryEmail,
                      icon: const Icon(Icons.email_outlined),
                      label: Text(
                        texts.isEnglish
                            ? 'Send recovery email'
                            : 'Enviar correo de recuperación',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textPrimary,
                        side: BorderSide(
                          color: textSecondary.withOpacity(0.35),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required bool enabled,
    required VoidCallback onToggle,
  }) {
    final textPrimary = AppThemeHelper.textPrimary(context);
    final textSecondary = AppThemeHelper.textSecondary(context);

    return TextField(
      controller: controller,
      obscureText: obscureText,
      enabled: enabled,
      style: TextStyle(color: textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: textSecondary),
        filled: true,
        fillColor: AppThemeHelper.inputBg(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: textSecondary,
          ),
        ),
      ),
    );
  }
}
