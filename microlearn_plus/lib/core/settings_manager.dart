import 'package:flutter/material.dart';

class SettingsManager extends ChangeNotifier {
  bool _notificationsEnabled = false;

  bool _useSystemTheme = true;
  bool _darkModeEnabled = false;

  bool _useSystemLanguage = true;
  String _language = 'Español';

  bool get notificationsEnabled => _notificationsEnabled;

  bool get useSystemTheme => _useSystemTheme;
  bool get darkModeEnabled => _darkModeEnabled;

  bool get useSystemLanguage => _useSystemLanguage;
  String get language => _language;

  ThemeMode get themeMode {
    if (_useSystemTheme) return ThemeMode.system;
    return _darkModeEnabled ? ThemeMode.dark : ThemeMode.light;
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _useSystemTheme = false;
    _darkModeEnabled = value;
    notifyListeners();
  }

  void setUseSystemTheme(bool value) {
    _useSystemTheme = value;
    notifyListeners();
  }

  void setLanguage(String value) {
    _useSystemLanguage = false;
    _language = value;
    notifyListeners();
  }

  void setUseSystemLanguage(bool value, {Locale? locale}) {
    _useSystemLanguage = value;

    if (value && locale != null) {
      final code = locale.languageCode.toLowerCase();
      _language = code.startsWith('en') ? 'English' : 'Español';
    }

    notifyListeners();
  }

  void applySystemDefaults(Locale locale, Brightness brightness) {
    if (_useSystemLanguage) {
      final code = locale.languageCode.toLowerCase();
      _language = code.startsWith('en') ? 'English' : 'Español';
    }

    if (_useSystemTheme) {
      _darkModeEnabled = brightness == Brightness.dark;
    }

    notifyListeners();
  }
}