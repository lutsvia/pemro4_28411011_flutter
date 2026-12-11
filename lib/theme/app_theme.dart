import 'package:flutter/material.dart';

class AppColors {
  static const black = Color(0xFF0D0D0D);
  static const darkGray = Color(0xFF1E1E1E);
  static const gray = Color(0xFFBDBDBD);
  static const yellow = Color(0xFFFFEE00);
  static const amber = Color(0xFFFFB800);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.black,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.yellow,
      onPrimary: AppColors.black,
      secondary: AppColors.amber,
      surface: AppColors.darkGray,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.black,
      foregroundColor: AppColors.yellow,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppColors.yellow,
        fontSize: 20,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        letterSpacing: 1.2,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.amber,
      contentTextStyle: TextStyle(
        color: AppColors.black,
        fontWeight: FontWeight.bold,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.darkGray,
      indicatorColor: AppColors.yellow,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.yellow),
    ),
  );

  /// Gaya input seragam untuk semua form.
  static InputDecoration input(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.amber),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.darkGray,
      labelStyle: const TextStyle(color: AppColors.gray),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: AppColors.gray),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: AppColors.gray),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: AppColors.yellow, width: 2),
      ),
    );
  }
}
