import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF0B4F6C);
  static const alert = Color(0xFFC1121F);
  static const safe = Color(0xFF2A9D8F);
  static const caution = Color(0xFFE9C46A);
  static const warning = Color(0xFFF4A261);
  static const ink = Color(0xFF17212B);
  static const canvas = Color(0xFFF7FAFC);
}

abstract final class AppTheme {
  /// Offline-first theme — avoids Google Fonts network fetch (common white-screen cause on web).
  static ThemeData get light {
    const baseFamily = 'Segoe UI';
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      error: AppColors.alert,
      brightness: Brightness.light,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: baseFamily,
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: baseFamily),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.ink,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD7E0E5)),
        ),
      ),
    );
  }
}
