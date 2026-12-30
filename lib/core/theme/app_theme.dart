import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF19344A);
  static const teal = Color(0xFF126B73);
  static const canvas = Color(0xFFF1F5F8);
  static const line = Color(0xFFD9E3EA);
  static const positive = Color(0xFFBA6925);
  static const negative = Color(0xFF277892);
}

ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.teal);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AppColors.line),
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      minimumSize: const Size(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    )),
  );
}
