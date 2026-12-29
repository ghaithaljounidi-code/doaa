import 'package:flutter/material.dart';

abstract final class AppColors {
  static const teal = Color(0xFF1E4640);
  static const gold = Color(0xFFC9AD6A);
  static const cream = Color(0xFFFAF7EF);
  static const night = Color(0xFF0F1D1B);
  static const nightCard = Color(0xFF182B28);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    brightness: brightness,
  ).copyWith(
    primary: dark ? AppColors.gold : AppColors.teal,
    onPrimary: dark ? AppColors.night : Colors.white,
    surface: dark ? AppColors.night : AppColors.cream,
  );
  final card = dark ? AppColors.nightCard : const Color(0xFFFFFDF8);
  final border = AppColors.gold.withValues(alpha: dark ? 0.25 : 0.35);

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Almarai',
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        textStyle: const TextStyle(fontFamily: 'Almarai', fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 56)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: card,
      indicatorColor: AppColors.gold.withValues(alpha: 0.3),
    ),
  );
}
