import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_typography.dart';

/// Root dark theme for Open Oar ("Tron of Water Rowing").
abstract final class AppTheme {
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      surface: AppColors.abyssalVoid,
      surfaceContainerHighest: AppColors.gridSlate,
      primary: AppColors.electricCyan,
      secondary: AppColors.hydroTeal,
      tertiary: AppColors.neonMagenta,
      error: AppColors.neonMagenta,
      onSurface: AppColors.frostWhite,
      onPrimary: AppColors.abyssalVoid,
      onSecondary: AppColors.abyssalVoid,
      outline: AppColors.mutedSteel,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.abyssalVoid,
      cardColor: AppColors.gridSlate,
      textTheme: const TextTheme(
        displayLarge: AppTypography.displayHero,
        headlineLarge: AppTypography.headlineLarge,
        titleMedium: AppTypography.titleMedium,
        bodyMedium: AppTypography.bodyMedium,
        labelMedium: AppTypography.labelMuted,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.gridSlate,
        contentTextStyle: AppTypography.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.electricCyan, width: 1),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
