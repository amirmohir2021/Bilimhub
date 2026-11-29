
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF3468F5);
  static const Color background = Color(0xFFF6F8FC);
  static const Color card = Colors.white;
  static const Color selectedIndicator = Color(0xFFE5EDFF);
}

class AppTheme {
  AppTheme._();

  static final ValueNotifier<ThemeMode> themeModeNotifier =
  ValueNotifier<ThemeMode>(ThemeMode.system);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: Color(0xFF172033),
        elevation: 0,
      ),
      fontFamily: 'Roboto',
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF101522),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        surface: const Color(0xFF1B2433),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF101522),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF1B2433),
      ),
      fontFamily: 'Roboto',
    );
  }

  static Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString('appTheme') ?? 'Tizim bo‘yicha';

    themeModeNotifier.value = _convertTheme(savedTheme);
  }

  static Future<void> updateTheme(String value) async {
    themeModeNotifier.value = _convertTheme(value);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appTheme', value);
  }

  static ThemeMode _convertTheme(String value) {
    switch (value) {
      case 'Yorug‘':
        return ThemeMode.light;
      case 'Qorong‘i':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
