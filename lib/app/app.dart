import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/app/di/service_locator.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/application/auth_state.dart';
import 'package:open_oar/features/auth/presentation/pages/profile_login_page.dart';
import 'package:open_oar/features/auth/presentation/pages/profile_setup_page.dart';
import 'package:open_oar/features/dashboard/application/dashboard_cubit.dart';
import 'package:open_oar/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:open_oar/features/rower_connection/application/rower_connection_cubit.dart';

/// Root widget for Open Oar.
class OpenOarApp extends StatefulWidget {
  const OpenOarApp({
    super.key,
    required this.serviceLocator,
  });

  final ServiceLocator serviceLocator;

  @override
  State<OpenOarApp> createState() => _OpenOarAppState();
}

class _OpenOarAppState extends State<OpenOarApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => widget.serviceLocator.createAuthCubit()..initialize(),
        ),
        BlocProvider<RowerConnectionCubit>(
          create: (_) => widget.serviceLocator.createRowerConnectionCubit(),
        ),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: _AuthGate(serviceLocator: widget.serviceLocator),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.serviceLocator});

  final ServiceLocator serviceLocator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final Widget page = switch (state) {
          AuthAuthenticated(:final activeProfile) =>
            BlocProvider<DashboardCubit>(
              key: ValueKey('dashboard-${activeProfile.id}'),
              create: (_) => serviceLocator.createDashboardCubit()
                ..loadDashboard(activeProfile.id),
              child: DashboardPage(profile: activeProfile),
            ),
          AuthProfileSetupRequired(
            :final pendingProfile,
            :final errorMessage,
          ) =>
            ProfileSetupPage(
              key: ValueKey('setup-${pendingProfile.id}'),
              pendingProfile: pendingProfile,
              errorMessage: errorMessage,
            ),
          _ => const ProfileLoginPage(
              key: ValueKey('login'),
            ),
        };

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slide = Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: page,
        );
      },
    );
  }
}
