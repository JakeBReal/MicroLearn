import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/user_manager.dart';
import '../onboarding/onboarding_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _termsError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(email);
  }

  void _validateName() {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _nameError = 'Ingresa tu nombre completo';
    } else if (name.length < 3) {
      _nameError = 'El nombre debe tener al menos 3 caracteres';
    } else {
      _nameError = null;
    }
  }

  void _validateEmail() {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _emailError = 'Ingresa tu correo electrónico';
    } else if (!_isValidEmail(email)) {
      _emailError = 'Correo electrónico no válido';
    } else {
      _emailError = null;
    }
  }

  void _validatePassword() {
    final password = _passwordController.text;

    if (password.isEmpty) {
      _passwordError = 'Ingresa una contraseña';
    } else if (password.length < 6) {
      _passwordError = 'La contraseña debe tener mínimo 6 caracteres';
    } else {
      _passwordError = null;
    }
  }

  void _validateConfirmPassword() {
    final confirmPassword = _confirmPasswordController.text;

    if (confirmPassword.isEmpty) {
      _confirmPasswordError = 'Confirma tu contraseña';
    } else if (confirmPassword != _passwordController.text) {
      _confirmPasswordError = 'Las contraseñas no coinciden';
    } else {
      _confirmPasswordError = null;
    }
  }

  void _validateTerms() {
    _termsError = _acceptedTerms ? null : 'Debes aceptar los términos';
  }

  bool _validateForm() {
    _validateName();
    _validateEmail();
    _validatePassword();
    _validateConfirmPassword();
    _validateTerms();

    setState(() {});

    return _nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmPasswordError == null &&
        _termsError == null;
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    context.read<UserManager>().register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  void _goToLogin() {
    Navigator.pop(context);
  }

  void _showComingSoon(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Registro con $provider próximamente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color bgColor = Color(0xFF081B4B);
    const Color cardColor = Color(0xFF1D2A44);
    const Color accentColor = Color(0xFF6C63FF);
    const Color accentColor2 = Color(0xFF8B5CF6);
    const Color textPrimary = Colors.white;
    const Color textSecondary = Color(0xFFB8C1D1);
    const Color inputColor = Color(0xFF253250);
    const Color borderColor = Color(0xFF32415F);
    const Color errorColor = Color(0xFFFF6B6B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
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
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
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
                          Icons.person_add_alt_1_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Create Account',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Crea tu cuenta para comenzar a aprender',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textSecondary, fontSize: 15),
                      ),
                      const SizedBox(height: 30),

                      _buildValidatedField(
                        controller: _nameController,
                        hintText: 'Full name',
                        icon: Icons.person_outline,
                        errorText: _nameError,
                        onChanged: (_) {
                          setState(_validateName);
                        },
                      ),
                      const SizedBox(height: 18),

                      _buildValidatedField(
                        controller: _emailController,
                        hintText: 'Email',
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
                        hintText: 'Password',
                        icon: Icons.lock_outline,
                        errorText: _passwordError,
                        obscureText: _obscurePassword,
                        onChanged: (_) {
                          setState(() {
                            _validatePassword();
                            _validateConfirmPassword();
                          });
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
                      const SizedBox(height: 18),

                      _buildValidatedField(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm password',
                        icon: Icons.lock_reset_outlined,
                        errorText: _confirmPasswordError,
                        obscureText: _obscureConfirmPassword,
                        onChanged: (_) {
                          setState(_validateConfirmPassword);
                        },
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: textSecondary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: _acceptedTerms,
                                  activeColor: accentColor,
                                  checkColor: Colors.white,
                                  side: const BorderSide(color: textSecondary),
                                  onChanged: (value) {
                                    setState(() {
                                      _acceptedTerms = value ?? false;
                                      _validateTerms();
                                    });
                                  },
                                ),
                                const Expanded(
                                  child: Text(
                                    'Acepto los términos y condiciones',
                                    style: TextStyle(
                                      color: textSecondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_termsError != null)
                              const Padding(
                                padding: EdgeInsets.only(left: 12, top: 2),
                                child: Text(
                                  'Debes aceptar los términos',
                                  style: TextStyle(
                                    color: errorColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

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
                            onPressed: _isLoading ? null : _register,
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
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    'Create account',
                                    style: TextStyle(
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
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'or sign up with',
                              style: TextStyle(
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
                        label: 'Register with Google',
                        icon: Icons.g_mobiledata_rounded,
                        onTap: () => _showComingSoon('Google'),
                      ),
                      const SizedBox(height: 12),

                      _buildSocialButton(
                        label: 'Register with Facebook',
                        icon: Icons.facebook,
                        onTap: () => _showComingSoon('Facebook'),
                      ),
                      const SizedBox(height: 12),

                      _buildSocialButton(
                        label: 'Register with GitHub',
                        icon: Icons.code,
                        onTap: () => _showComingSoon('GitHub'),
                      ),

                      const SizedBox(height: 26),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 15,
                            ),
                          ),
                          GestureDetector(
                            onTap: _goToLogin,
                            child: const Text(
                              'Back to Login',
                              style: TextStyle(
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
              style: const TextStyle(color: errorColor, fontSize: 12),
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
        onPressed: onTap,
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
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
