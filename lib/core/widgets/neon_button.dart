import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/theme_x.dart';

/// High-contrast Tron-styled button with subtle neon glow.
///
/// Styled by [NeonButtonTheme] from `Theme.of(context)` with optional
/// per-instance overrides.
class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.accentColor,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color? accentColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final buttonTheme = context.neonButtonTheme;
    final resolvedAccent = accentColor ?? buttonTheme.accentColor;
    final enabled = onPressed != null && !isLoading;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(buttonTheme.borderRadius),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: resolvedAccent.withValues(alpha: 0.25),
                  blurRadius: buttonTheme.glowBlurRadius,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: resolvedAccent.withValues(alpha: 0.16),
          foregroundColor: buttonTheme.foregroundColor,
          disabledBackgroundColor: buttonTheme.disabledBackgroundColor,
          disabledForegroundColor: buttonTheme.disabledForegroundColor,
          padding: buttonTheme.padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonTheme.borderRadius),
            side: BorderSide(
              color: enabled
                  ? resolvedAccent
                  : buttonTheme.disabledForegroundColor.withValues(alpha: 0.4),
              width: buttonTheme.borderWidth,
            ),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: resolvedAccent,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: 12),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: buttonTheme.labelStyle,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
