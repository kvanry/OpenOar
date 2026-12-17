import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_oar/core/l10n/l10n_x.dart';
import 'package:open_oar/core/theme/app_theme.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/application/auth_state.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/auth/domain/repositories/auth_repository.dart';
import 'package:open_oar/features/auth/presentation/pages/profile_login_page.dart';
import 'package:open_oar/features/auth/presentation/pages/profile_setup_page.dart';
import 'package:open_oar/features/dashboard/application/dashboard_cubit.dart';
import 'package:open_oar/features/dashboard/domain/entities/daily_plan_item.dart';
import 'package:open_oar/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:open_oar/features/dashboard/domain/entities/rowing_goal.dart';
import 'package:open_oar/features/dashboard/domain/entities/workout_session.dart';
import 'package:open_oar/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:open_oar/features/dashboard/presentation/pages/dashboard_page.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late _MockAuthRepository authRepository;
  late _MockDashboardRepository dashboardRepository;

  final pendingProfile = RowerProfile(
    id: 'uid-1',
    displayName: 'Google User',
    email: 'kody@example.com',
    lastActiveAt: DateTime(2026, 12, 17, 14, 0),
    hasCompletedSetup: false,
  );

  final completedProfile = RowerProfile(
    id: 'uid-1',
    displayName: 'Kody',
    email: 'kody@example.com',
    lastActiveAt: DateTime(2026, 12, 17, 14, 1),
    hasCompletedSetup: true,
  );

  final sampleSnapshot = DashboardSnapshot(
    recentSessions: [
      WorkoutSession(
        id: 's1',
        performedAt: DateTime.now(),
        distanceMeters: 4200,
        calories: 310,
        durationSeconds: 1080,
        averageSplitSeconds: 116.0,
        averageSpm: 26,
        workoutType: WorkoutType.pulse,
      ),
    ],
    todaysPlans: const [
      DailyPlanItem(
        id: 'p1',
        title: 'Hydro Pulse Warmup',
        subtitle: 'Zone 2 steady catch',
        targetDistanceMeters: 2000,
        targetDurationMinutes: 10,
        workoutType: WorkoutType.pulse,
      ),
    ],
    goals: const [
      RowingGoal(
        id: 'g1',
        title: 'Weekly Distance',
        targetValue: 10000,
        currentValue: 4200,
        metric: GoalMetric.meters,
      ),
    ],
  );

  setUp(() {
    authRepository = _MockAuthRepository();
    dashboardRepository = _MockDashboardRepository();
    when(() => dashboardRepository.loadDashboard(any()))
        .thenAnswer((_) async => sampleSnapshot);
    when(
      () => dashboardRepository.setPlanCompleted(
        any(),
        any(),
        isCompleted: any(named: 'isCompleted'),
      ),
    ).thenAnswer((_) async {});
  });

  testWidgets(
    'Google Sign-In -> Profile Setup -> smooth transition to Dashboard -> Exit Profile',
    (tester) async {
      var savedProfiles = <RowerProfile>[];

      when(() => authRepository.loadSavedProfiles())
          .thenAnswer((_) async => savedProfiles);
      when(() => authRepository.getActiveProfile())
          .thenAnswer((_) async => null);
      when(() => authRepository.signInWithGoogle())
          .thenAnswer((_) async => pendingProfile);
      when(
        () => authRepository.completeProfileSetup(
          profileId: 'uid-1',
          displayName: 'Kody',
        ),
      ).thenAnswer((_) async {
        savedProfiles = [completedProfile];
        return completedProfile;
      });
      when(() => authRepository.signOutActiveProfile())
          .thenAnswer((_) async {});
      when(() => authRepository.switchProfile('uid-1'))
          .thenAnswer((_) async => completedProfile);

      final authCubit = AuthCubit(authRepository: authRepository);
      await authCubit.initialize();

      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final Widget page = switch (state) {
                  AuthAuthenticated(:final activeProfile) =>
                    BlocProvider<DashboardCubit>(
                      key: ValueKey('dashboard-${activeProfile.id}'),
                      create: (_) => DashboardCubit(
                        dashboardRepository: dashboardRepository,
                      )..loadDashboard(activeProfile.id),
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
                  _ => const ProfileLoginPage(key: ValueKey('login')),
                };

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: page,
                );
              },
            ),
          ),
        ),
      );

      await tester.pump();

      // 1. Tap Sign in with Google.
      await tester.tap(find.text('SIGN IN WITH GOOGLE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // 2. Profile setup screen appears; enter custom name and save.
      expect(find.text('SETUP PROFILE'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Kody');
      await tester.tap(find.text('SAVE & CONTINUE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // 3. Auto-loads DashboardPage with plans, goals, graph, and dummy buttons.
      expect(find.text('COMMAND DECK • KODY'), findsOneWidget);
      expect(find.text('START GAME'), findsOneWidget);
      expect(find.text('FREE ROW'), findsOneWidget);
      expect(find.text("TODAY'S PLANS"), findsOneWidget);
      expect(find.text('7-DAY TELEMETRY'), findsOneWidget);
      expect(find.text('ACTIVE GOALS'), findsOneWidget);

      // 4. Tap Exit Profile -> returns to ProfileLoginPage with Kody listed.
      await tester.tap(find.text('Exit Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('SAVED PROFILES'), findsOneWidget);
      expect(find.text('Kody'), findsOneWidget);

      // 5. Tap saved profile -> transitions back to Dashboard without Google Sign-In.
      await tester.tap(find.text('Kody'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('COMMAND DECK • KODY'), findsOneWidget);
      verify(() => authRepository.signInWithGoogle()).called(1);

      await authCubit.close();
    },
  );
}
