import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/theme/app_colors.dart';
import 'package:open_oar/core/theme/app_typography.dart';
import 'package:open_oar/core/widgets/flowing_tron_river.dart';
import 'package:open_oar/core/widgets/neon_button.dart';
import 'package:open_oar/core/widgets/tron_card.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

/// Simple name-setup screen shown after a user signs in with Google for the first time.
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({
    super.key,
    required this.pendingProfile,
    this.errorMessage,
  });

  final RowerProfile pendingProfile;
  final String? errorMessage;

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.pendingProfile.displayName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().completeProfileSetup(_nameController.text);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.pendingProfile;
    final initial = profile.displayName.trim().isNotEmpty
        ? profile.displayName.trim()[0].toUpperCase()
        : (profile.email.isNotEmpty ? profile.email[0].toUpperCase() : 'R');

    return Scaffold(
      body: FlowingTronRiver(
        speedMultiplier: 0.75,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: TronCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor:
                              AppColors.electricCyan.withValues(alpha: 0.2),
                          foregroundImage: profile.photoUrl != null
                              ? NetworkImage(profile.photoUrl!)
                              : null,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: AppColors.electricCyan,
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'SETUP PROFILE',
                        textAlign: TextAlign.center,
                        style: AppTypography.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profile.email,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.mutedSteel,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (widget.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.neonMagenta.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color:
                                  AppColors.neonMagenta.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            widget.errorMessage!,
                            style:
                                AppTypography.bodyMedium.copyWith(fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      const Text(
                        'YOUR NAME',
                        style: AppTypography.labelMuted,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        style: const TextStyle(
                          color: AppColors.frostWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter your rower name',
                          hintStyle: const TextStyle(
                            color: AppColors.mutedSteel,
                          ),
                          filled: true,
                          fillColor:
                              AppColors.abyssalVoid.withValues(alpha: 0.75),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color:
                                  AppColors.hydroTeal.withValues(alpha: 0.55),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.electricCyan,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      NeonButton(
                        label: 'SAVE & CONTINUE',
                        icon: const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: AppColors.electricCyan,
                        ),
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () =>
                            context.read<AuthCubit>().cancelProfileSetup(),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(
                            color: AppColors.mutedSteel,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
