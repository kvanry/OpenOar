import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/tron_theme_extension.dart';
import 'package:open_oar/core/theme/tron_widget_themes.dart';

export 'package:open_oar/core/theme/tron_theme_extension.dart';
export 'package:open_oar/core/theme/tron_widget_themes.dart';

/// Convenience getters on [BuildContext] for accessing standard and custom themes.
extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;

  /// Semantic Tron palette & HUD typography extension.
  TronThemeExtension get tronTheme => TronThemeExtension.of(this);

  /// Custom widget theme extensions.
  TronCardTheme get tronCardTheme => TronCardTheme.of(this);
  NeonButtonTheme get neonButtonTheme => NeonButtonTheme.of(this);
  TronRiverTheme get tronRiverTheme => TronRiverTheme.of(this);
  TronWorkoutGraphTheme get tronWorkoutGraphTheme =>
      TronWorkoutGraphTheme.of(this);

  /// Looks up any custom [ThemeExtension], falling back to [fallback] if unregistered.
  T customTheme<T extends ThemeExtension<T>>(T fallback) {
    return theme.extension<T>() ?? fallback;
  }
}
