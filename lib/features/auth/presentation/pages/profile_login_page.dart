import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_typography.dart';
import 'package:open_oar/core/widgets/flowing_tron_river.dart';
import 'package:open_oar/core/widgets/neon_button.dart';
import 'package:open_oar/core/widgets/tron_card.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/application/auth_state.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/auth/presentation/widgets/saved_profile_tile.dart';

/// Multi-profile login screen with saved profile switching and Google Sign-In.
class ProfileLoginPage extends StatelessWidget {
  const ProfileLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FlowingTronRiver(
        speedMultiplier: 0.75,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;
                    final savedProfiles = switch (state) {
                      AuthInitial() => const <RowerProfile>[],
                      AuthLoading(:final savedProfiles) => savedProfiles,
                      AuthUnauthenticated(:final savedProfiles) => savedProfiles,
                      AuthProfileSetupRequired(:final savedProfiles) =>
                        savedProfiles,
                      AuthAuthenticated(:final savedProfiles) => savedProfiles,
                    };
                    final errorMessage = state is AuthUnauthenticated
                        ? state.errorMessage
                        : null;

                    return TronCard(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'OPEN OAR',
                            textAlign: TextAlign.center,
                            style: AppTypography.displayHero.copyWith(
                              shadows: [
                                Shadow(
                                  color: AppColors.electricCyan.withValues(alpha: 0.65),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'SELECT ROWER PROFILE',
                            textAlign: TextAlign.center,
                            style: AppTypography.labelMuted.copyWith(
                              color: AppColors.electricCyan.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 28),
                          if (errorMessage != null) ...[
                            _ErrorBanner(
                              message: errorMessage,
                              onDismiss: () =>
                                  context.read<AuthCubit>().clearError(),
                            ),
                            const SizedBox(height: 20),
                          ],
                          if (savedProfiles.isNotEmpty) ...[
                            const Text(
                              'SAVED PROFILES',
                              style: AppTypography.labelMuted,
                            ),
                            const SizedBox(height: 12),
                            for (final profile in savedProfiles) ...[
                              SavedProfileTile(
                                profile: profile,
                                onTap: () => context
                                    .read<AuthCubit>()
                                    .switchProfile(profile.id),
                                onRemove: () => _confirmRemove(
                                  context,
                                  profile,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            const SizedBox(height: 14),
                          ],
                          NeonButton(
                            label: savedProfiles.isEmpty
                                ? 'SIGN IN WITH GOOGLE'
                                : 'ADD PROFILE WITH GOOGLE',
                            icon: const Icon(
                              Icons.login_rounded,
                              size: 20,
                              color: AppColors.electricCyan,
                            ),
                            isLoading: isLoading,
                            onPressed: () =>
                                context.read<AuthCubit>().signInWithGoogle(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    RowerProfile profile,
  ) async {
    final cubit = context.read<AuthCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.gridSlate,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.neonMagenta, width: 1),
          ),
          title: const Text(
            'Remove Profile?',
            style: AppTypography.titleMedium,
          ),
          content: Text(
            'Remove ${profile.displayName} from saved profiles on this device?',
            style: AppTypography.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'CANCEL',
                style: TextStyle(color: AppColors.mutedSteel),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'REMOVE',
                style: TextStyle(color: AppColors.neonMagenta),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await cubit.removeProfile(profile.id);
    }
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.neonMagenta.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.neonMagenta.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.warning_amber_rounded,
              color: AppColors.neonMagenta,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              message,
              style: AppTypography.bodyMedium.copyWith(fontSize: 13),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss error',
            onPressed: onDismiss,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.mutedSteel,
            ),
          ),
        ],
      ),
    );
  }
}
