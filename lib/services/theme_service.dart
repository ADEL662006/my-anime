import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-level service for managing and persisting application theme mode.
class ThemeService {
  static const String _themeKey = 'themeMode';

  final SharedPreferences prefs;
  final ValueNotifier<ThemeMode> mode;

  ThemeService(this.prefs)
      : mode = ValueNotifier<ThemeMode>(_loadThemeMode(prefs));

  static ThemeMode _loadThemeMode(SharedPreferences prefs) {
    final rawValue = prefs.getString(_themeKey);
    switch (rawValue) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  /// Updates the current theme mode and persists it to SharedPreferences.
  Future<void> setMode(ThemeMode newMode) async {
    mode.value = newMode;
    switch (newMode) {
      case ThemeMode.light:
        await prefs.setString(_themeKey, 'light');
        break;
      case ThemeMode.dark:
        await prefs.setString(_themeKey, 'dark');
        break;
      case ThemeMode.system:
        await prefs.setString(_themeKey, 'system');
        break;
    }
  }
}
