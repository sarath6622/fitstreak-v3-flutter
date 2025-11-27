import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode {
  light,
  dark,
  night,
}

class ThemeProvider extends ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.dark;
  static const String _themePrefKey = 'theme_mode';

  ThemeProvider() {
    _loadThemeMode();
  }

  AppThemeMode get appThemeMode => _themeMode;
  ThemeMode get themeMode => _themeMode == AppThemeMode.light ? ThemeMode.light : ThemeMode.dark;
  bool get isDarkMode => _themeMode == AppThemeMode.dark || _themeMode == AppThemeMode.night;
  bool get isNightMode => _themeMode == AppThemeMode.night;

  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themePrefKey);
      if (savedTheme != null) {
        _themeMode = AppThemeMode.values.firstWhere(
          (mode) => mode.name == savedTheme,
          orElse: () => AppThemeMode.dark,
        );
        notifyListeners();
      }
    } catch (e) {
      // If loading fails, keep default dark mode
    }
  }

  Future<void> toggleTheme() async {
    switch (_themeMode) {
      case AppThemeMode.light:
        await setThemeMode(AppThemeMode.dark);
        break;
      case AppThemeMode.dark:
        await setThemeMode(AppThemeMode.night);
        break;
      case AppThemeMode.night:
        await setThemeMode(AppThemeMode.light);
        break;
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themePrefKey, mode.name);
    } catch (e) {
      // If saving fails, theme will still work for current session
    }
  }

  String get themeName {
    switch (_themeMode) {
      case AppThemeMode.light:
        return 'Light Mode';
      case AppThemeMode.dark:
        return 'Dark Mode';
      case AppThemeMode.night:
        return 'Night Mode';
    }
  }

  IconData get themeIcon {
    switch (_themeMode) {
      case AppThemeMode.light:
        return Icons.light_mode;
      case AppThemeMode.dark:
        return Icons.dark_mode;
      case AppThemeMode.night:
        return Icons.nightlight_round;
    }
  }
}
