// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Dark brown/mocha palette inspired by design
  static const Color background = Color(0xFF1A1208);
  static const Color surface = Color(0xFF2C1F0E);
  static const Color surfaceLight = Color(0xFF3D2C18);
  static const Color card = Color(0xFF2A1E10);

  static const Color primary = Color(0xFFE8C96E);       // gold
  static const Color primaryDark = Color(0xFFB8972A);
  static const Color primaryLight = Color(0xFFF5DFA0);

  static const Color accent = Color(0xFF8B6914);
  static const Color accentLight = Color(0xFFD4A82B);

  static const Color income = Color(0xFF6FCF97);
  static const Color expense = Color(0xFFEB5757);
  static const Color neutral = Color(0xFFE8C96E);

  static const Color textPrimary = Color(0xFFF5EDD8);
  static const Color textSecondary = Color(0xFFA08050);
  static const Color textMuted = Color(0xFF6B4F2A);

  static const Color divider = Color(0xFF3A2A12);
  static const Color border = Color(0xFF4A3520);

  // Gradient
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A3010), Color(0xFF1A0E05)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8C96E), Color(0xFF8B6914)],
  );

  static const LinearGradient balanceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3D2C18), Color(0xFF2A1A08)],
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        background: AppColors.background,
        error: AppColors.expense,
      ),
      textTheme: GoogleFonts.dmSerifDisplayTextTheme(
        ThemeData.dark().textTheme,
      ).copyWith(
        bodyLarge: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 16),
        bodyMedium: GoogleFonts.dmSans(color: AppColors.textSecondary, fontSize: 14),
        bodySmall: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 12),
        titleLarge: GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary, fontSize: 28),
        titleMedium: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.dmSans(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
        headlineLarge: GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary, fontSize: 40),
        headlineMedium: GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary, fontSize: 32),
        labelLarge: GoogleFonts.dmSans(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600),
        labelSmall: GoogleFonts.dmSans(color: AppColors.textMuted, fontSize: 11),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        titleTextStyle: GoogleFonts.dmSerifDisplay(
          color: AppColors.textPrimary,
          fontSize: 22,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        labelStyle: GoogleFonts.dmSans(color: AppColors.textSecondary),
        hintStyle: GoogleFonts.dmSans(color: AppColors.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 15),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
    );
  }
}

class AppConstants {
  static const String appName = 'CashLog';
  static const String baseUrl = 'http://localhost:3000/api';
  static const String dbName = 'cashlog.db';
  static const int dbVersion = 1;
}
