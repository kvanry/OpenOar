import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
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
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;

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
                  l10n.welcomeUser(profile.displayName),
                  textAlign: TextAlign.center,
                  style: textTheme.displayLarge?.copyWith(
                    letterSpacing: 2.0,
                    shadows: [
                      Shadow(
                        color: tron.primaryAccent.withValues(alpha: 0.75),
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
    final l10n = context.l10n;
    final tron = context.tronTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: tron.surfacePanel.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: tron.primaryAccent.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.logout_rounded,
                size: 17,
                color: tron.primaryAccent,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.exitProfile,
                style: TextStyle(
                  color: tron.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 12,
                backgroundColor: tron.primaryAccent.withValues(alpha: 0.2),
                foregroundImage: profile.photoUrl != null
                    ? NetworkImage(profile.photoUrl!)
                    : null,
                child: Text(
                  profile.displayName.isNotEmpty
                      ? profile.displayName[0].toUpperCase()
                      : l10n.defaultRowerInitial,
                  style: TextStyle(
                    color: tron.primaryAccent,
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
