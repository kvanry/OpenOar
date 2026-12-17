import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_oar/features/auth/application/auth_cubit.dart';
import 'package:open_oar/features/auth/application/auth_state.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/auth/domain/failures/auth_exception.dart';
import 'package:open_oar/features/auth/domain/repositories/auth_repository.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

  final profileA = RowerProfile(
    id: 'uid-a',
    displayName: 'Kody',
    email: 'kody@example.com',
    lastActiveAt: DateTime(2026, 12, 17, 12, 0),
  );

  final profileB = RowerProfile(
    id: 'uid-b',
    displayName: 'Sam',
    email: 'sam@example.com',
    lastActiveAt: DateTime(2026, 12, 16, 18, 0),
  );

  final pendingProfile = RowerProfile(
    id: 'uid-new',
    displayName: 'Google Name',
    email: 'new@example.com',
    lastActiveAt: DateTime(2026, 12, 17, 14, 0),
    hasCompletedSetup: false,
  );

  setUp(() {
    repository = _MockAuthRepository();
  });

  group('AuthCubit', () {
    blocTest<AuthCubit, AuthState>(
      'emits AuthUnauthenticated with saved profiles when no active profile',
      build: () {
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileA, profileB]);
        when(() => repository.getActiveProfile())
            .thenAnswer((_) async => null);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.initialize(),
      expect: () => [
        const AuthLoading(message: 'Loading profiles...'),
        AuthUnauthenticated(savedProfiles: [profileA, profileB]),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits AuthAuthenticated on initialize when active profile exists',
      build: () {
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileA, profileB]);
        when(() => repository.getActiveProfile())
            .thenAnswer((_) async => profileA);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.initialize(),
      expect: () => [
        const AuthLoading(message: 'Loading profiles...'),
        AuthAuthenticated(
          activeProfile: profileA,
          savedProfiles: [profileA, profileB],
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'signInWithGoogle emits AuthProfileSetupRequired for a new profile',
      build: () {
        when(() => repository.signInWithGoogle())
            .thenAnswer((_) async => pendingProfile);
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => const []);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signInWithGoogle(),
      expect: () => [
        const AuthLoading(message: 'Connecting to Google...'),
        AuthProfileSetupRequired(pendingProfile: pendingProfile),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'signInWithGoogle auto-loads existing completed profile',
      build: () {
        when(() => repository.signInWithGoogle())
            .thenAnswer((_) async => profileA);
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileA]);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signInWithGoogle(),
      expect: () => [
        const AuthLoading(message: 'Connecting to Google...'),
        AuthAuthenticated(
          activeProfile: profileA,
          savedProfiles: [profileA],
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'completeProfileSetup saves name and auto-loads AuthAuthenticated',
      build: () {
        final completed = pendingProfile.copyWith(
          displayName: 'Captain Kody',
          hasCompletedSetup: true,
        );
        when(
          () => repository.completeProfileSetup(
            profileId: 'uid-new',
            displayName: 'Captain Kody',
          ),
        ).thenAnswer((_) async => completed);
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [completed]);
        return AuthCubit(authRepository: repository);
      },
      seed: () => AuthProfileSetupRequired(pendingProfile: pendingProfile),
      act: (cubit) => cubit.completeProfileSetup('  Captain Kody  '),
      expect: () => [
        const AuthLoading(message: 'Saving profile...'),
        AuthAuthenticated(
          activeProfile: pendingProfile.copyWith(
            displayName: 'Captain Kody',
            hasCompletedSetup: true,
          ),
          savedProfiles: [
            pendingProfile.copyWith(
              displayName: 'Captain Kody',
              hasCompletedSetup: true,
            ),
          ],
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'signInWithGoogle cancellation returns to unauthenticated without error banner',
      build: () {
        when(() => repository.signInWithGoogle()).thenThrow(
          const AuthException(AuthErrorCode.cancelled, 'Cancelled'),
        );
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileB]);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signInWithGoogle(),
      expect: () => [
        const AuthLoading(message: 'Connecting to Google...'),
        AuthUnauthenticated(savedProfiles: [profileB]),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'signInWithGoogle bubbles up non-cancellation errors to UI',
      build: () {
        when(() => repository.signInWithGoogle()).thenThrow(
          const AuthException(
            AuthErrorCode.unknown,
            'Google Sign-In failed (canceled: [16] Account reauth failed.).',
          ),
        );
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileB]);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.signInWithGoogle(),
      expect: () => [
        const AuthLoading(message: 'Connecting to Google...'),
        AuthUnauthenticated(
          savedProfiles: [profileB],
          errorMessage:
              'Google Sign-In failed (canceled: [16] Account reauth failed.).',
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'clearError dismisses visible error message while keeping saved profiles',
      build: () => AuthCubit(authRepository: repository),
      seed: () => AuthUnauthenticated(
        savedProfiles: [profileB],
        errorMessage: 'Some error',
      ),
      act: (cubit) => cubit.clearError(),
      expect: () => [
        AuthUnauthenticated(savedProfiles: [profileB]),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'switchProfile activates saved profile without calling signInWithGoogle',
      build: () {
        when(() => repository.switchProfile('uid-b'))
            .thenAnswer((_) async => profileB);
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileB, profileA]);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.switchProfile('uid-b'),
      expect: () => [
        const AuthLoading(message: 'Switching profile...'),
        AuthAuthenticated(
          activeProfile: profileB,
          savedProfiles: [profileB, profileA],
        ),
      ],
      verify: (_) {
        verifyNever(() => repository.signInWithGoogle());
      },
    );

    blocTest<AuthCubit, AuthState>(
      'switchUserRequested clears active session and preserves saved profiles',
      build: () {
        when(() => repository.signOutActiveProfile())
            .thenAnswer((_) async {});
        when(() => repository.loadSavedProfiles())
            .thenAnswer((_) async => [profileA, profileB]);
        return AuthCubit(authRepository: repository);
      },
      act: (cubit) => cubit.switchUserRequested(),
      expect: () => [
        AuthUnauthenticated(savedProfiles: [profileA, profileB]),
      ],
    );
  });
}
