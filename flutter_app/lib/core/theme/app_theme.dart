import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_component_themes.dart';
import 'app_typography.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surfaceLight,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,
    textTheme: AppTypography.lightTextTheme,
    elevatedButtonTheme: AppComponentThemes.elevatedButtonTheme,
    inputDecorationTheme: AppComponentThemes.inputDecorationThemeLight,
    bottomNavigationBarTheme: AppComponentThemes.bottomNavigationBarThemeLight,
    appBarTheme: AppComponentThemes.appBarThemeLight,
    dividerColor: AppColors.dividerLight,
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryLight,
      secondary: AppColors.secondary,
      surface: AppColors.surfaceDark,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    textTheme: AppTypography.darkTextTheme,
    elevatedButtonTheme: AppComponentThemes.elevatedButtonTheme,
    inputDecorationTheme: AppComponentThemes.inputDecorationThemeDark,
    bottomNavigationBarTheme: AppComponentThemes.bottomNavigationBarThemeDark,
    appBarTheme: AppComponentThemes.appBarThemeDark,
    dividerColor: AppColors.dividerDark,
  );
}
