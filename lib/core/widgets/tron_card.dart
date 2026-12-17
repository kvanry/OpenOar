import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/theme_x.dart';

/// Translucent dark-slate HUD card with crisp Tron neon border.
///
/// Styled by [TronCardTheme] from `Theme.of(context)` with optional per-instance
/// overrides.
class TronCard extends StatelessWidget {
  const TronCard({
    super.key,
    required this.child,
    this.borderColor,
    this.backgroundColor,
    this.padding,
    this.borderRadius,
  });

  final Widget child;
  final Color? borderColor;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final cardTheme = context.tronCardTheme;
    final resolvedBorderColor = borderColor ?? cardTheme.borderColor;
    final resolvedBackgroundColor = backgroundColor ?? cardTheme.backgroundColor;
    final resolvedRadius = borderRadius ?? cardTheme.borderRadius;
    final resolvedPadding = padding ?? cardTheme.padding;

    return Container(
      padding: resolvedPadding,
      decoration: BoxDecoration(
        color: resolvedBackgroundColor,
        borderRadius: BorderRadius.circular(resolvedRadius),
        border: Border.all(
          color: resolvedBorderColor.withValues(alpha: 0.55),
          width: cardTheme.borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: resolvedBorderColor.withValues(alpha: 0.14),
            blurRadius: cardTheme.glowBlurRadius,
            spreadRadius: cardTheme.glowSpreadRadius,
          ),
        ],
      ),
      child: child,
    );
  }
}
