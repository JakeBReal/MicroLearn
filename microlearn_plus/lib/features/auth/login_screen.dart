import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_texts.dart';
import '../../core/auth_service.dart';
import '../../core/settings_manager.dart';
import 'auth_gate.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(email);
  }

  void _validateEmail() {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _emailError = texts.isEnglish
          ? 'Enter your email'
          : 'Ingresa tu correo electrónico';
    } else if (!_isValidEmail(email)) {
      _emailError = texts.isEnglish
          ? 'Invalid email address'
          : 'Correo electrónico no válido';
    } else {
      _emailError = null;
    }
  }

  void _validatePassword() {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final password = _passwordController.text;

    if (password.isEmpty) {
      _passwordError = texts.isEnglish
          ? 'Enter your password'
          : 'Ingresa tu contraseña';
    } else if (password.length < 6) {
      _passwordError = texts.isEnglish
          ? 'Password must be at least 6 characters'
          : 'La contraseña debe tener mínimo 6 caracteres';
    } else {
      _passwordError = null;
    }
  }

  bool _validateForm() {
    _validateEmail();
    _validatePassword();

    setState(() {});

    return _emailError == null && _passwordError == null;
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      _goToAuthGate();
    } on FirebaseAuthException catch (e) {
      _showAuthError(e);
    } catch (_) {
      _showGenericError();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _forgotPassword() async {
    final texts = AppTexts(context.read<SettingsManager>().language);
    final email = _emailController.text.trim();

    if (!_isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Enter a valid email first'
                : 'Primero escribe un correo válido',
          ),
        ),
      );
      return;
    }

    try {
      await _authService.sendPasswordResetEmail(email);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            texts.isEnglish
                ? 'Password reset email sent'
                : 'Correo de recuperación enviado',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      _showAuthError(e);
    } catch (_) {
      _showGenericError();
    }
  }

  Future<void> _signInWithGoogle() async {
    await _runProvider(() => _authService.signInWithGoogle());
  }

  Future<void> _signInWithFacebook() async {
    await _runProvider(() => _authService.signInWithFacebook());
  }

  Future<void> _signInWithGithub() async {
    await _runProvider(() => _authService.signInWithGithub());
  }

  Future<void> _runProvider(Future<UserCredential> Function() action) async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      await action();

      if (!mounted) return;
      _goToAuthGate();
    } on FirebaseAuthException catch (e) {
      _showAuthError(e);
    } catch (_) {
      _showGenericError();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _goToAuthGate() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (_) => false,
    );
  }

  void _showAuthError(FirebaseAuthException e) {
    final texts = AppTexts(context.read<SettingsManager>().language);

    String message;
    switch (e.code) {
      case 'user-not-found':
        message = texts.isEnglish
            ? 'No user found with that email'
            : 'No existe un usuario con ese correo';
        break;
      case 'wrong-password':
      case 'invalid-credential':
        message = texts.isEnglish
            ? 'Incorrect email or password'
            : 'Correo o contraseña incorrectos';
        break;
      case 'invalid-email':
        message = texts.isEnglish
            ? 'Invalid email address'
            : 'Correo electrónico no válido';
        break;
      case 'popup-closed-by-user':
        message = texts.isEnglish
            ? 'Login popup was closed'
            : 'La ventana de inicio de sesión fue cerrada';
        break;
      case 'account-exists-with-different-credential':
        message = texts.isEnglish
            ? 'This email already exists with another login method'
            : 'Este correo ya existe con otro método de acceso';
        break;
      default:
        message = e.message ??
            (texts.isEnglish
                ? 'Authentication error'
                : 'Error de autenticación');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showGenericError() {
    final texts = AppTexts(context.read<SettingsManager>().language);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          texts.isEnglish ? 'Unexpected error' : 'Error inesperado',
        ),
      ),
    );
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts(context.watch<SettingsManager>().language);

    const Color bgColor = Color(0xFF081B4B);
    const Color cardColor = Color(0xFF1D2A44);
    const Color accentColor = Color(0xFF6C63FF);
    const Color accentColor2 = Color(0xFF8B5CF6);
    const Color textPrimary = Colors.white;
    const Color textSecondary = Color(0xFFB8C1D1);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          Positioned(
            top: 120,
            left: 80,
            child: _buildGlowCircle(120, accentColor.withOpacity(0.08)),
          ),
          Positioned(
            top: 220,
            right: 120,
            child: _buildGlowCircle(180, accentColor2.withOpacity(0.08)),
          ),
          Positioned(
            bottom: 120,
            left: 180,
            child: _buildGlowCircle(150, Colors.blue.withOpacity(0.06)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 760),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 36,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.22),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [accentColor, accentColor2],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        texts.appName,
                        style: const TextStyle(
                          color: textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        texts.isEnglish
                            ? 'Sign in to continue learning'
                            : 'Inicia sesión para continuar aprendiendo',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: textSecondary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildValidatedField(
                        controller: _emailController,
                        hintText: texts.email,
                        icon: Icons.email_outlined,
                        errorText: _emailError,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (_) {
                          setState(_validateEmail);
                        },
                      ),
                      const SizedBox(height: 18),
                      _buildValidatedField(
                        controller: _passwordController,
                        hintText: texts.isEnglish ? 'Password' : 'Contraseña',
                        icon: Icons.lock_outline,
                        errorText: _passwordError,
                        obscureText: _obscurePassword,
                        onChanged: (_) {
                          setState(_validatePassword);
                        },
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          child: Text(
                            texts.isEnglish
                                ? 'Forgot password?'
                                : '¿Olvidaste tu contraseña?',
                            style: const TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [accentColor, accentColor2],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.28),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.transparent,
                              disabledForegroundColor: Colors.white70,
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    texts.isEnglish
                                        ? 'Login'
                                        : 'Iniciar sesión',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Colors.white.withOpacity(0.16),
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              texts.isEnglish
                                  ? 'or continue with'
                                  : 'o continúa con',
                              style: const TextStyle(
                                color: textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Colors.white.withOpacity(0.16),
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _buildSocialButton(
                        label: texts.isEnglish
                            ? 'Sign in with Google'
                            : 'Continuar con Google',
                        icon: Icons.g_mobiledata_rounded,
                        onTap: _signInWithGoogle,
                      ),
                      const SizedBox(height: 12),
                      _buildSocialButton(
                        label: texts.isEnglish
                            ? 'Continue with Facebook'
                            : 'Continuar con Facebook',
                        icon: Icons.facebook,
                        onTap: _signInWithFacebook,
                      ),
                      const SizedBox(height: 12),
                      _buildSocialButton(
                        label: texts.isEnglish
                            ? 'Continue with GitHub'
                            : 'Continuar con GitHub',
                        icon: Icons.code,
                        onTap: _signInWithGithub,
                      ),
                      const SizedBox(height: 26),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            texts.isEnglish
                                ? "Don't have an account? "
                                : '¿No tienes cuenta? ',
                            style: const TextStyle(
                              color: textSecondary,
                              fontSize: 15,
                            ),
                          ),
                          GestureDetector(
                            onTap: _goToRegister,
                            child: Text(
                              texts.isEnglish ? 'Register' : 'Regístrate',
                              style: const TextStyle(
                                color: accentColor2,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidatedField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required String? errorText,
    required ValueChanged<String> onChanged,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    const Color textPrimary = Colors.white;
    const Color textSecondary = Color(0xFFB8C1D1);
    const Color inputColor = Color(0xFF253250);
    const Color borderColor = Color(0xFF32415F);
    const Color accentColor = Color(0xFF6C63FF);
    const Color errorColor = Color(0xFFFF6B6B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: const TextStyle(color: textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: textSecondary),
            prefixIcon: Icon(icon, color: textSecondary),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: inputColor,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 18,
              horizontal: 18,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: errorText == null ? borderColor : errorColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: errorText == null ? accentColor : errorColor,
                width: 1.4,
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 8),
            child: Text(
              errorText,
              style: const TextStyle(
                color: errorColor,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSocialButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _isLoading ? null : onTap,
        icon: Icon(icon, color: Colors.white),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.white.withOpacity(0.14)),
          backgroundColor: const Color(0xFF1A2742),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildGlowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}