import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_typography.dart';
import 'package:open_oar/core/widgets/flowing_tron_river.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

/// Post-login home screen featuring the flowing Tron river and welcome text.
class WelcomePage extends StatelessWidget {
  const WelcomePage({
    super.key,
    required this.profile,
  });

  final RowerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FlowingTronRiver(
        speedMultiplier: 1.0,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: _ExitProfileButton(
                    profile: profile,
                    onPressed: () =>
                        context.read<AuthCubit>().switchUserRequested(),
                  ),
                ),
                const Spacer(),
                Text(
                  'Welcome ${profile.displayName}',
                  textAlign: TextAlign.center,
                  style: AppTypography.displayHero.copyWith(
                    letterSpacing: 2.0,
                    shadows: [
                      Shadow(
                        color: AppColors.electricCyan.withValues(alpha: 0.75),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExitProfileButton extends StatelessWidget {
  const _ExitProfileButton({
    required this.profile,
    required this.onPressed,
  });

  final RowerProfile profile;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.gridSlate.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.electricCyan.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.logout_rounded,
                size: 17,
                color: AppColors.electricCyan,
              ),
              const SizedBox(width: 8),
              const Text(
                'Exit Profile',
                style: TextStyle(
                  color: AppColors.frostWhite,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.electricCyan.withValues(alpha: 0.2),
                foregroundImage: profile.photoUrl != null
                    ? NetworkImage(profile.photoUrl!)
                    : null,
                child: Text(
                  profile.displayName.isNotEmpty
                      ? profile.displayName[0].toUpperCase()
                      : 'R',
                  style: const TextStyle(
                    color: AppColors.electricCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
