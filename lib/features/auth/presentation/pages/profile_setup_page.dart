import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/theme_x.dart';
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
    final l10n = context.l10n;
    final tron = context.tronTheme;
    final textTheme = context.textTheme;
    final profile = widget.pendingProfile;
    final initial = profile.displayName.trim().isNotEmpty
        ? profile.displayName.trim()[0].toUpperCase()
        : (profile.email.isNotEmpty
            ? profile.email[0].toUpperCase()
            : l10n.defaultRowerInitial);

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
                              tron.primaryAccent.withValues(alpha: 0.2),
                          foregroundImage: profile.photoUrl != null
                              ? NetworkImage(profile.photoUrl!)
                              : null,
                          child: Text(
                            initial,
                            style: TextStyle(
                              color: tron.primaryAccent,
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.setupProfileTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profile.email,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tron.mutedText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (widget.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tron.sprintAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: tron.sprintAccent.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            widget.errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        l10n.yourNameLabel,
                        style: textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        style: TextStyle(
                          color: tron.primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.enterRowerNameHint,
                        ),
                      ),
                      const SizedBox(height: 22),
                      NeonButton(
                        label: l10n.saveAndContinue,
                        icon: Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: tron.primaryAccent,
                        ),
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () =>
                            context.read<AuthCubit>().cancelProfileSetup(),
                        child: Text(
                          l10n.cancelButtonUpper,
                          style: TextStyle(
                            color: tron.mutedText,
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
