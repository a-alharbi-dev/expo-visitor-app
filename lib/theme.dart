import 'package:flutter/material.dart';

class AppColors {
  static const dark = Color(0xFF064E2B);
  static const cream = Color(0xFFF4F2E8);
  static const green = Color(0xFF2BAE66);
  static const sand = Color(0xFFE2D5B5);
  static const mint = Color(0xFFD5E8DC);
  static const ink = Color(0xFF0F2A1D);
  static const muted = Color(0xFF6B7A70);
  static const line = Color(0xFFDAD7C8);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.dark,
      primary: AppColors.dark,
      surface: AppColors.cream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      elevation: 0,
    ),
  );
}
