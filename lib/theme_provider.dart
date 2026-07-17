import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;

  static const Color primaryLight = Color(0xFF1A6FA8);
  static const Color primaryDark = Color(0xFF5BAEE8);

  static const Color bgLight = Color(0xFFF0F7FF);
  static const Color bgDark = Color(0xFF121212);

  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E1E1E);

  static const Color borderLight = Color(0xFFD0E4F5);
  static const Color borderDark = Color(0xFF2A2A2A);

  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);

  static const Color textSecondaryLight = Color(0xFF666677);
  static const Color textSecondaryDark = Color(0xFFCCCCCC);

  static const Color iconBgLight = Color(0xFFE6F1FB);
  static const Color iconBgDark = Color(0xFF0C3A5C);

  static const Color headerLight = Color(0xFF1A6FA8);
  static const Color headerDark = Color(0xFF121212);

  Color get primary => _isDark ? primaryDark : primaryLight;
  Color get bg => _isDark ? bgDark : bgLight;
  Color get card => _isDark ? cardDark : cardLight;
  Color get border => _isDark ? borderDark : borderLight;
  Color get textPrimary =>
      _isDark ? textPrimaryDark : textPrimaryLight;
  Color get textSecondary =>
      _isDark ? textSecondaryDark : textSecondaryLight;
  Color get iconBg => _isDark ? iconBgDark : iconBgLight;
  Color get header => _isDark ? headerDark : headerLight;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('isDark') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _isDark);
    notifyListeners();
  }
}