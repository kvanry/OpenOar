import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/app/di/service_locator.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/application/auth_state.dart';
import 'package:open_oar/features/auth/presentation/pages/profile_login_page.dart';
import 'package:open_oar/features/auth/presentation/pages/profile_setup_page.dart';
import 'package:open_oar/features/welcome/presentation/pages/welcome_page.dart';

/// Root widget for Open Oar.
class OpenOarApp extends StatelessWidget {
  const OpenOarApp({
    super.key,
    required this.serviceLocator,
  });

  final ServiceLocator serviceLocator;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => serviceLocator.createAuthCubit()..initialize(),
      child: MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthAuthenticated(:final activeProfile) =>
            WelcomePage(profile: activeProfile),
          AuthProfileSetupRequired(
            :final pendingProfile,
            :final errorMessage,
          ) =>
            ProfileSetupPage(
              pendingProfile: pendingProfile,
              errorMessage: errorMessage,
            ),
          _ => const ProfileLoginPage(),
        };
      },
    );
  }
}
