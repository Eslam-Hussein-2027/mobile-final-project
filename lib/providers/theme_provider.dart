import 'package:flutter/material.dart';
import '../services/prefs_service.dart';

/// Theme provider for managing app theme state
class ThemeProvider extends ChangeNotifier {
  final PrefsService _prefsService;
  bool _isDarkMode = false;

  ThemeProvider(this._prefsService);

  /// Current theme mode
  bool get isDarkMode => _isDarkMode;

  /// Current theme mode enum
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  /// Load theme from storage
  Future<void> loadTheme() async {
    _isDarkMode = _prefsService.loadTheme();
    notifyListeners();
  }

  /// Toggle theme mode
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _prefsService.saveTheme(_isDarkMode);
    notifyListeners();
  }

  /// Set specific theme mode
  Future<void> setTheme(bool isDark) async {
    if (_isDarkMode != isDark) {
      _isDarkMode = isDark;
      await _prefsService.saveTheme(_isDarkMode);
      notifyListeners();
    }
  }
}
