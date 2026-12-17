import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/app_colors.dart';

/// Typography styles tuned for high-contrast glanceability while rowing.
abstract final class AppTypography {
  static const TextStyle displayHero = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: 4.0,
    color: AppColors.frostWhite,
    height: 1.1,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.0,
    color: AppColors.frostWhite,
    height: 1.2,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: AppColors.frostWhite,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.frostWhite,
    height: 1.4,
  );

  static const TextStyle labelMuted = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.6,
    color: AppColors.mutedSteel,
  );

  /// Tabular numeric readout style to prevent horizontal jitter during live updates.
  static const TextStyle metricTabular = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.frostWhite,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
