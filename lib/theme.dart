
import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors
  static const dark = Color(0xFF064E3B);
  static const green = Color(0xFF10A878);
  static const gold = Color(0xFFD6B878);

  // Background colors
  static const cream = Color(0xFFF7F5EF);
  static const white = Color(0xFFFFFFFF);
  static const sand = Color(0xFFE8DFC9);
  static const mint = Color(0xFFE0F0E8);

  // Text colors
  static const ink = Color(0xFF15352A);
  static const muted = Color(0xFF718078);

  // UI colors
  static const line = Color(0xFFE3E5DD);
  static const error = Color(0xFFB94A48);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: AppColors.cream,

    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.dark,
      brightness: Brightness.light,
      primary: AppColors.dark,
      secondary: AppColors.green,
      surface: AppColors.cream,
      error: AppColors.error,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.dark,
        foregroundColor: AppColors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.line,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.line,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.green,
          width: 1.5,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.dark,
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
    ),
  );
}
