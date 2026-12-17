import 'package:flutter/material.dart';
import 'package:open_oar/core/theme/app_colors.dart';

/// Translucent dark-slate HUD card with crisp Tron neon border.
class TronCard extends StatelessWidget {
  const TronCard({
    super.key,
    required this.child,
    this.borderColor = AppColors.electricCyan,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 16,
  });

  final Widget child;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.gridSlate.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.14),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: child,
    );
  }
}
