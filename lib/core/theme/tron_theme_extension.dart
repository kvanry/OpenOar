import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_typography.dart';

/// Semantic "Tron of Water Rowing" theme extension for custom HUDs and widgets.
///
/// Access via `context.tronTheme` or `TronThemeExtension.of(context)`.
/// Override for a subtree using `Theme(data: theme.copyWith(extensions: [...]))`.
@immutable
class TronThemeExtension extends ThemeExtension<TronThemeExtension> {
  const TronThemeExtension({
    required this.canvasBackground,
    required this.surfacePanel,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.sprintAccent,
    required this.warningAccent,
    required this.successAccent,
    required this.primaryText,
    required this.mutedText,
    required this.metricTabularStyle,
  });

  final Color canvasBackground;
  final Color surfacePanel;
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color sprintAccent;
  final Color warningAccent;
  final Color successAccent;
  final Color primaryText;
  final Color mutedText;
  final TextStyle metricTabularStyle;

  /// Default dark Tron palette.
  static const TronThemeExtension dark = TronThemeExtension(
    canvasBackground: AppColors.abyssalVoid,
    surfacePanel: AppColors.gridSlate,
    primaryAccent: AppColors.electricCyan,
    secondaryAccent: AppColors.hydroTeal,
    sprintAccent: AppColors.neonMagenta,
    warningAccent: AppColors.solarAmber,
    successAccent: AppColors.emeraldPulse,
    primaryText: AppColors.frostWhite,
    mutedText: AppColors.mutedSteel,
    metricTabularStyle: AppTypography.metricTabular,
  );

  /// Returns the nearest [TronThemeExtension], falling back to [dark].
  static TronThemeExtension of(BuildContext context) {
    return Theme.of(context).extension<TronThemeExtension>() ?? dark;
  }

  @override
  TronThemeExtension copyWith({
    Color? canvasBackground,
    Color? surfacePanel,
    Color? primaryAccent,
    Color? secondaryAccent,
    Color? sprintAccent,
    Color? warningAccent,
    Color? successAccent,
    Color? primaryText,
    Color? mutedText,
    TextStyle? metricTabularStyle,
  }) {
    return TronThemeExtension(
      canvasBackground: canvasBackground ?? this.canvasBackground,
      surfacePanel: surfacePanel ?? this.surfacePanel,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      sprintAccent: sprintAccent ?? this.sprintAccent,
      warningAccent: warningAccent ?? this.warningAccent,
      successAccent: successAccent ?? this.successAccent,
      primaryText: primaryText ?? this.primaryText,
      mutedText: mutedText ?? this.mutedText,
      metricTabularStyle: metricTabularStyle ?? this.metricTabularStyle,
    );
  }

  @override
  TronThemeExtension lerp(
    covariant ThemeExtension<TronThemeExtension>? other,
    double t,
  ) {
    if (other is! TronThemeExtension) return this;
    return TronThemeExtension(
      canvasBackground:
          Color.lerp(canvasBackground, other.canvasBackground, t) ??
          canvasBackground,
      surfacePanel:
          Color.lerp(surfacePanel, other.surfacePanel, t) ?? surfacePanel,
      primaryAccent:
          Color.lerp(primaryAccent, other.primaryAccent, t) ?? primaryAccent,
      secondaryAccent:
          Color.lerp(secondaryAccent, other.secondaryAccent, t) ??
          secondaryAccent,
      sprintAccent:
          Color.lerp(sprintAccent, other.sprintAccent, t) ?? sprintAccent,
      warningAccent:
          Color.lerp(warningAccent, other.warningAccent, t) ?? warningAccent,
      successAccent:
          Color.lerp(successAccent, other.successAccent, t) ?? successAccent,
      primaryText: Color.lerp(primaryText, other.primaryText, t) ?? primaryText,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      metricTabularStyle:
          TextStyle.lerp(metricTabularStyle, other.metricTabularStyle, t) ??
          metricTabularStyle,
    );
  }
}
