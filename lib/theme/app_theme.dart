import 'package:flutter/material.dart';

class AppColors {
  final bool isDark;
  final Color scaffold;
  final Color card;
  final Color muted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color actionBg;
  final Color actionFg;

  const AppColors._({
    required this.isDark,
    required this.scaffold,
    required this.card,
    required this.muted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.actionBg,
    required this.actionFg,
  });

  static AppColors of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const AppColors._(
        isDark: true,
        scaffold: Color(0xFF0E0E11),
        card: Color(0xFF18181D),
        muted: Color(0xFF23232A),
        border: Color(0xFF2E2E37),
        textPrimary: Color(0xFFF5F5F7),
        textSecondary: Color(0xFFA1A1AA),
        actionBg: Color(0xFFF5F5F7),
        actionFg: Color(0xFF111114),
      );
    }
    return const AppColors._(
      isDark: false,
      scaffold: Colors.white,
      card: Colors.white,
      muted: Color(0xFFF5F5F7),
      border: Color(0xFFE5E5EA),
      textPrimary: Color(0xFF111114),
      textSecondary: Color(0xFF6E6E73),
      actionBg: Color(0xFF111114),
      actionFg: Colors.white,
    );
  }
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF111114),
          brightness: Brightness.light,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          foregroundColor: Color(0xFF111114),
          elevation: 0,
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0E11),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF5F5F7),
          brightness: Brightness.dark,
          surface: const Color(0xFF18181D),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E0E11),
          surfaceTintColor: Color(0xFF0E0E11),
          foregroundColor: Color(0xFFF5F5F7),
          elevation: 0,
        ),
      );
}
