import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/core/theme/theme_x.dart';
import 'package:open_oar/core/widgets/neon_button.dart';
import 'package:open_oar/core/widgets/tron_card.dart';

void main() {
  group('AppTheme ThemeExtensions', () {
    test('registers all Tron theme extensions on AppTheme.dark', () {
      final theme = AppTheme.dark;

      expect(theme.extension<TronThemeExtension>(), TronThemeExtension.dark);
      expect(theme.extension<TronCardTheme>(), TronCardTheme.dark);
      expect(theme.extension<NeonButtonTheme>(), NeonButtonTheme.dark);
      expect(theme.extension<TronRiverTheme>(), TronRiverTheme.dark);
    });

    test('supports copyWith and lerp on TronThemeExtension', () {
      final custom = TronThemeExtension.dark.copyWith(
        primaryAccent: AppColors.neonMagenta,
      );

      expect(custom.primaryAccent, AppColors.neonMagenta);
      expect(custom.canvasBackground, TronThemeExtension.dark.canvasBackground);

      final midpoint = TronThemeExtension.dark.lerp(custom, 0.5);
      expect(
        midpoint.primaryAccent,
        Color.lerp(AppColors.electricCyan, AppColors.neonMagenta, 0.5),
      );
    });

    testWidgets('TronCard and NeonButton inherit subtree ThemeExtension overrides',
        (tester) async {
      const overrideBorder = Color(0xFFFF007A);
      const overrideRadius = 24.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark.copyWith(
            extensions: <ThemeExtension<dynamic>>[
              TronThemeExtension.dark,
              TronCardTheme.dark.copyWith(
                borderColor: overrideBorder,
                borderRadius: overrideRadius,
              ),
              NeonButtonTheme.dark.copyWith(
                accentColor: overrideBorder,
              ),
              TronRiverTheme.dark,
            ],
          ),
          home: Scaffold(
            body: TronCard(
              child: NeonButton(
                label: 'ROW',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final cardContainer = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(TronCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final cardDecoration = cardContainer.decoration! as BoxDecoration;
      expect(
        cardDecoration.borderRadius,
        BorderRadius.circular(overrideRadius),
      );
      expect(
        (cardDecoration.border! as Border).top.color,
        overrideBorder.withValues(alpha: 0.55),
      );

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      final shape =
          button.style!.shape!.resolve(<WidgetState>{})! as RoundedRectangleBorder;
      expect(shape.side.color, overrideBorder);
    });
  });
}
