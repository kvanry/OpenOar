import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_typography.dart';
import 'package:open_oar/core/theme/tron_theme_extension.dart';
import 'package:open_oar/core/theme/tron_widget_themes.dart';

/// Root dark theme for Open Oar ("Tron of Water Rowing").
///
/// Includes [ThemeExtension]s ([TronThemeExtension], [TronCardTheme],
/// [NeonButtonTheme], [TronRiverTheme]) so custom widgets can read and
/// override theme tokens via `Theme.of(context).extension<T>()`.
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
      iconTheme: const IconThemeData(color: AppColors.electricCyan),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.gridSlate,
        titleTextStyle: AppTypography.titleMedium,
        contentTextStyle: AppTypography.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.neonMagenta, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(color: AppColors.mutedSteel),
        filled: true,
        fillColor: AppColors.abyssalVoid.withValues(alpha: 0.75),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.hydroTeal.withValues(alpha: 0.55),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.electricCyan,
            width: 1.5,
          ),
        ),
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
      extensions: const <ThemeExtension<dynamic>>[
        TronThemeExtension.dark,
        TronCardTheme.dark,
        NeonButtonTheme.dark,
        TronRiverTheme.dark,
        TronWorkoutGraphTheme.dark,
      ],
    );
  }
}
