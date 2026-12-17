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
import 'package:open_oar/features/welcome/presentation/pages/welcome_page.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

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

  setUp(() {
    repository = _MockAuthRepository();
  });

  testWidgets(
    'Google Sign-In -> Profile Setup -> auto-loads Welcome -> Exit Profile shows saved profile',
    (tester) async {
      var savedProfiles = <RowerProfile>[];

      when(() => repository.loadSavedProfiles())
          .thenAnswer((_) async => savedProfiles);
      when(() => repository.getActiveProfile())
          .thenAnswer((_) async => null);
      when(() => repository.signInWithGoogle())
          .thenAnswer((_) async => pendingProfile);
      when(
        () => repository.completeProfileSetup(
          profileId: 'uid-1',
          displayName: 'Kody',
        ),
      ).thenAnswer((_) async {
        savedProfiles = [completedProfile];
        return completedProfile;
      });
      when(() => repository.signOutActiveProfile())
          .thenAnswer((_) async {});
      when(() => repository.switchProfile('uid-1'))
          .thenAnswer((_) async => completedProfile);

      final cubit = AuthCubit(authRepository: repository);
      await cubit.initialize();

      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocBuilder<AuthCubit, AuthState>(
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
            ),
          ),
        ),
      );

      await tester.pump();

      // 1. Tap Sign in with Google.
      await tester.tap(find.text('SIGN IN WITH GOOGLE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 2. Profile setup screen appears; enter custom name and save.
      expect(find.text('SETUP PROFILE'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Kody');
      await tester.tap(find.text('SAVE & CONTINUE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 3. Auto-loads WelcomePage with "Welcome Kody" and "Exit Profile".
      expect(find.text('Welcome Kody'), findsOneWidget);
      expect(find.text('Exit Profile'), findsOneWidget);

      // 4. Tap Exit Profile -> returns to ProfileLoginPage with Kody listed.
      await tester.tap(find.text('Exit Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('SAVED PROFILES'), findsOneWidget);
      expect(find.text('Kody'), findsOneWidget);

      // 5. Tap saved profile -> logs back in without Google Sign-In.
      await tester.tap(find.text('Kody'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Welcome Kody'), findsOneWidget);
      verify(() => repository.signInWithGoogle()).called(1);

      await cubit.close();
    },
  );
}
