import 'package:flutter/material.dart';

/// "Tron of Water Rowing" color palette from docs/design_system.md.
abstract final class AppColors {
  /// Primary canvas / deep water background.
  static const Color abyssalVoid = Color(0xFF05070D);

  /// Elevated HUD panels, translucent cards.
  static const Color gridSlate = Color(0xFF0B1020);

  /// Primary boat trail, target pace line, active focus.
  static const Color electricCyan = Color(0xFF00F0FF);

  /// Water grid perspective lines, secondary telemetry.
  static const Color hydroTeal = Color(0xFF00A3FF);

  /// Sprint zones, rival/ghost craft, peak effort.
  static const Color neonMagenta = Color(0xFFFF007A);

  /// Threshold warnings, streak multipliers, PR alerts.
  static const Color solarAmber = Color(0xFFFFB800);

  /// Target zone lock-in, recovery phase, completion.
  static const Color emeraldPulse = Color(0xFF00FF9D);

  /// Primary numeric readouts and headlines.
  static const Color frostWhite = Color(0xFFF0F6FF);

  /// Units, secondary labels, inactive grid lines.
  static const Color mutedSteel = Color(0xFF6B7A99);
}
