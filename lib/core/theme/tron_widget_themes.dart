import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/app_colors.dart';

/// Theme extension for [TronCard] styling.
@immutable
class TronCardTheme extends ThemeExtension<TronCardTheme> {
  const TronCardTheme({
    required this.backgroundColor,
    required this.borderColor,
    required this.borderRadius,
    required this.borderWidth,
    required this.glowBlurRadius,
    required this.glowSpreadRadius,
    required this.padding,
  });

  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final double borderWidth;
  final double glowBlurRadius;
  final double glowSpreadRadius;
  final EdgeInsetsGeometry padding;

  static const TronCardTheme dark = TronCardTheme(
    backgroundColor: Color(0xDB0B1020), // gridSlate @ 0.86 alpha
    borderColor: AppColors.electricCyan,
    borderRadius: 16,
    borderWidth: 1.2,
    glowBlurRadius: 18,
    glowSpreadRadius: 1,
    padding: EdgeInsets.all(20),
  );

  /// Returns the nearest [TronCardTheme], falling back to [dark].
  static TronCardTheme of(BuildContext context) {
    return Theme.of(context).extension<TronCardTheme>() ?? dark;
  }

  @override
  TronCardTheme copyWith({
    Color? backgroundColor,
    Color? borderColor,
    double? borderRadius,
    double? borderWidth,
    double? glowBlurRadius,
    double? glowSpreadRadius,
    EdgeInsetsGeometry? padding,
  }) {
    return TronCardTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      glowBlurRadius: glowBlurRadius ?? this.glowBlurRadius,
      glowSpreadRadius: glowSpreadRadius ?? this.glowSpreadRadius,
      padding: padding ?? this.padding,
    );
  }

  @override
  TronCardTheme lerp(
    covariant ThemeExtension<TronCardTheme>? other,
    double t,
  ) {
    if (other is! TronCardTheme) return this;
    return TronCardTheme(
      backgroundColor:
          Color.lerp(backgroundColor, other.backgroundColor, t) ??
          backgroundColor,
      borderColor: Color.lerp(borderColor, other.borderColor, t) ?? borderColor,
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t) ?? borderRadius,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      glowBlurRadius:
          lerpDouble(glowBlurRadius, other.glowBlurRadius, t) ?? glowBlurRadius,
      glowSpreadRadius:
          lerpDouble(glowSpreadRadius, other.glowSpreadRadius, t) ??
          glowSpreadRadius,
      padding: EdgeInsetsGeometry.lerp(padding, other.padding, t) ?? padding,
    );
  }
}

/// Theme extension for [NeonButton] styling.
@immutable
class NeonButtonTheme extends ThemeExtension<NeonButtonTheme> {
  const NeonButtonTheme({
    required this.accentColor,
    required this.foregroundColor,
    required this.disabledBackgroundColor,
    required this.disabledForegroundColor,
    required this.borderRadius,
    required this.borderWidth,
    required this.glowBlurRadius,
    required this.padding,
    required this.labelStyle,
  });

  final Color accentColor;
  final Color foregroundColor;
  final Color disabledBackgroundColor;
  final Color disabledForegroundColor;
  final double borderRadius;
  final double borderWidth;
  final double glowBlurRadius;
  final EdgeInsetsGeometry padding;
  final TextStyle labelStyle;

  static const NeonButtonTheme dark = NeonButtonTheme(
    accentColor: AppColors.electricCyan,
    foregroundColor: AppColors.frostWhite,
    disabledBackgroundColor: AppColors.gridSlate,
    disabledForegroundColor: AppColors.mutedSteel,
    borderRadius: 12,
    borderWidth: 1.4,
    glowBlurRadius: 16,
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    labelStyle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    ),
  );

  /// Returns the nearest [NeonButtonTheme], falling back to [dark].
  static NeonButtonTheme of(BuildContext context) {
    return Theme.of(context).extension<NeonButtonTheme>() ?? dark;
  }

  @override
  NeonButtonTheme copyWith({
    Color? accentColor,
    Color? foregroundColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
    double? borderRadius,
    double? borderWidth,
    double? glowBlurRadius,
    EdgeInsetsGeometry? padding,
    TextStyle? labelStyle,
  }) {
    return NeonButtonTheme(
      accentColor: accentColor ?? this.accentColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      disabledBackgroundColor:
          disabledBackgroundColor ?? this.disabledBackgroundColor,
      disabledForegroundColor:
          disabledForegroundColor ?? this.disabledForegroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      glowBlurRadius: glowBlurRadius ?? this.glowBlurRadius,
      padding: padding ?? this.padding,
      labelStyle: labelStyle ?? this.labelStyle,
    );
  }

  @override
  NeonButtonTheme lerp(
    covariant ThemeExtension<NeonButtonTheme>? other,
    double t,
  ) {
    if (other is! NeonButtonTheme) return this;
    return NeonButtonTheme(
      accentColor: Color.lerp(accentColor, other.accentColor, t) ?? accentColor,
      foregroundColor:
          Color.lerp(foregroundColor, other.foregroundColor, t) ??
          foregroundColor,
      disabledBackgroundColor:
          Color.lerp(
            disabledBackgroundColor,
            other.disabledBackgroundColor,
            t,
          ) ??
          disabledBackgroundColor,
      disabledForegroundColor:
          Color.lerp(
            disabledForegroundColor,
            other.disabledForegroundColor,
            t,
          ) ??
          disabledForegroundColor,
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t) ?? borderRadius,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      glowBlurRadius:
          lerpDouble(glowBlurRadius, other.glowBlurRadius, t) ?? glowBlurRadius,
      padding: EdgeInsetsGeometry.lerp(padding, other.padding, t) ?? padding,
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t) ?? labelStyle,
    );
  }
}

/// Theme extension for [FlowingTronRiver] canvas palette.
@immutable
class TronRiverTheme extends ThemeExtension<TronRiverTheme> {
  const TronRiverTheme({
    required this.voidColor,
    required this.midDepthColor,
    required this.slateColor,
    required this.primaryGlowColor,
    required this.secondaryGridColor,
  });

  final Color voidColor;
  final Color midDepthColor;
  final Color slateColor;
  final Color primaryGlowColor;
  final Color secondaryGridColor;

  static const TronRiverTheme dark = TronRiverTheme(
    voidColor: AppColors.abyssalVoid,
    midDepthColor: Color(0xFF070C18),
    slateColor: AppColors.gridSlate,
    primaryGlowColor: AppColors.electricCyan,
    secondaryGridColor: AppColors.hydroTeal,
  );

  /// Returns the nearest [TronRiverTheme], falling back to [dark].
  static TronRiverTheme of(BuildContext context) {
    return Theme.of(context).extension<TronRiverTheme>() ?? dark;
  }

  @override
  TronRiverTheme copyWith({
    Color? voidColor,
    Color? midDepthColor,
    Color? slateColor,
    Color? primaryGlowColor,
    Color? secondaryGridColor,
  }) {
    return TronRiverTheme(
      voidColor: voidColor ?? this.voidColor,
      midDepthColor: midDepthColor ?? this.midDepthColor,
      slateColor: slateColor ?? this.slateColor,
      primaryGlowColor: primaryGlowColor ?? this.primaryGlowColor,
      secondaryGridColor: secondaryGridColor ?? this.secondaryGridColor,
    );
  }

  @override
  TronRiverTheme lerp(
    covariant ThemeExtension<TronRiverTheme>? other,
    double t,
  ) {
    if (other is! TronRiverTheme) return this;
    return TronRiverTheme(
      voidColor: Color.lerp(voidColor, other.voidColor, t) ?? voidColor,
      midDepthColor:
          Color.lerp(midDepthColor, other.midDepthColor, t) ?? midDepthColor,
      slateColor: Color.lerp(slateColor, other.slateColor, t) ?? slateColor,
      primaryGlowColor:
          Color.lerp(primaryGlowColor, other.primaryGlowColor, t) ??
          primaryGlowColor,
      secondaryGridColor:
          Color.lerp(secondaryGridColor, other.secondaryGridColor, t) ??
          secondaryGridColor,
    );
  }
}

/// Theme extension for [TronWorkoutGraph] multi-metric chart styling.
@immutable
class TronWorkoutGraphTheme extends ThemeExtension<TronWorkoutGraphTheme> {
  const TronWorkoutGraphTheme({
    required this.gridLineColor,
    required this.distanceLineColor,
    required this.caloriesLineColor,
    required this.durationLineColor,
    required this.axisLabelColor,
    required this.strokeWidth,
    required this.glowBlurRadius,
  });

  final Color gridLineColor;
  final Color distanceLineColor;
  final Color caloriesLineColor;
  final Color durationLineColor;
  final Color axisLabelColor;
  final double strokeWidth;
  final double glowBlurRadius;

  static const TronWorkoutGraphTheme dark = TronWorkoutGraphTheme(
    gridLineColor: AppColors.hydroTeal,
    distanceLineColor: AppColors.electricCyan,
    caloriesLineColor: AppColors.neonMagenta,
    durationLineColor: AppColors.emeraldPulse,
    axisLabelColor: AppColors.mutedSteel,
    strokeWidth: 2.4,
    glowBlurRadius: 10,
  );

  /// Returns the nearest [TronWorkoutGraphTheme], falling back to [dark].
  static TronWorkoutGraphTheme of(BuildContext context) {
    return Theme.of(context).extension<TronWorkoutGraphTheme>() ?? dark;
  }

  @override
  TronWorkoutGraphTheme copyWith({
    Color? gridLineColor,
    Color? distanceLineColor,
    Color? caloriesLineColor,
    Color? durationLineColor,
    Color? axisLabelColor,
    double? strokeWidth,
    double? glowBlurRadius,
  }) {
    return TronWorkoutGraphTheme(
      gridLineColor: gridLineColor ?? this.gridLineColor,
      distanceLineColor: distanceLineColor ?? this.distanceLineColor,
      caloriesLineColor: caloriesLineColor ?? this.caloriesLineColor,
      durationLineColor: durationLineColor ?? this.durationLineColor,
      axisLabelColor: axisLabelColor ?? this.axisLabelColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      glowBlurRadius: glowBlurRadius ?? this.glowBlurRadius,
    );
  }

  @override
  TronWorkoutGraphTheme lerp(
    covariant ThemeExtension<TronWorkoutGraphTheme>? other,
    double t,
  ) {
    if (other is! TronWorkoutGraphTheme) return this;
    return TronWorkoutGraphTheme(
      gridLineColor:
          Color.lerp(gridLineColor, other.gridLineColor, t) ?? gridLineColor,
      distanceLineColor:
          Color.lerp(distanceLineColor, other.distanceLineColor, t) ??
          distanceLineColor,
      caloriesLineColor:
          Color.lerp(caloriesLineColor, other.caloriesLineColor, t) ??
          caloriesLineColor,
      durationLineColor:
          Color.lerp(durationLineColor, other.durationLineColor, t) ??
          durationLineColor,
      axisLabelColor:
          Color.lerp(axisLabelColor, other.axisLabelColor, t) ??
          axisLabelColor,
      strokeWidth: lerpDouble(strokeWidth, other.strokeWidth, t) ?? strokeWidth,
      glowBlurRadius:
          lerpDouble(glowBlurRadius, other.glowBlurRadius, t) ?? glowBlurRadius,
    );
  }
}
