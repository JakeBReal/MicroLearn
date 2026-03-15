import 'package:flutter/material.dart';

class AppThemeHelper {
  static Color scaffoldBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF081B4B)
        : const Color(0xFFF5F7FB);
  }

  static Color cardBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1D2A44)
        : Colors.white;
  }

  static Color cardBgSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF22365F)
        : const Color(0xFFE9EEF9);
  }

  static Color textPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF111827);
  }

  static Color textSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB8C1D1)
        : const Color(0xFF6B7280);
  }

  static Color inputBg(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF253250)
        : const Color(0xFFF1F5F9);
  }

  static Color accent = const Color(0xFF6C63FF);
  static Color accent2 = const Color(0xFF8B5CF6);
}
