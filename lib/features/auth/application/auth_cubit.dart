import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_oar/features/auth/application/auth_state.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/auth/domain/failures/auth_exception.dart';
import 'package:open_oar/features/auth/domain/repositories/auth_repository.dart';

/// Coordinates multi-profile authentication and instant profile switching.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this._authRepository}) : super(const AuthInitial());

  final AuthRepository _authRepository;

  List<RowerProfile> get _currentProfiles {
    return switch (state) {
      AuthInitial() => const [],
      AuthLoading(:final savedProfiles) => savedProfiles,
      AuthUnauthenticated(:final savedProfiles) => savedProfiles,
      AuthProfileSetupRequired(:final savedProfiles) => savedProfiles,
      AuthAuthenticated(:final savedProfiles) => savedProfiles,
    };
  }

  /// Loads saved profiles and restores the last active profile if any.
  Future<void> initialize() async {
    emit(const AuthLoading(message: 'Loading profiles...'));
    try {
      final profiles = await _authRepository.loadSavedProfiles();
      final active = await _authRepository.getActiveProfile();

      if (active != null && active.hasCompletedSetup) {
        emit(AuthAuthenticated(
          activeProfile: active,
          savedProfiles: profiles,
        ));
      } else if (active != null && !active.hasCompletedSetup) {
        emit(AuthProfileSetupRequired(
          pendingProfile: active,
          savedProfiles: profiles,
        ));
      } else {
        emit(AuthUnauthenticated(savedProfiles: profiles));
      }
    } catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.toString()));
    }
  }

  /// Triggers Google Sign-In + Firebase Auth to add or refresh a profile.
  Future<void> signInWithGoogle() async {
    debugPrint('[OpenOar AuthCubit] signInWithGoogle() started');
    final previousProfiles = _currentProfiles;
    emit(AuthLoading(
      savedProfiles: previousProfiles,
      message: 'Connecting to Google...',
    ));

    try {
      final profile = await _authRepository.signInWithGoogle();
      final profiles = await _authRepository.loadSavedProfiles();
      debugPrint(
        '[OpenOar AuthCubit] signInWithGoogle() succeeded: '
        'uid=${profile.id}, hasCompletedSetup=${profile.hasCompletedSetup}',
      );

      if (!profile.hasCompletedSetup) {
        emit(AuthProfileSetupRequired(
          pendingProfile: profile,
          savedProfiles: profiles,
        ));
      } else {
        emit(AuthAuthenticated(
          activeProfile: profile,
          savedProfiles: profiles,
        ));
      }
    } on AuthException catch (e) {
      debugPrint(
        '[OpenOar AuthCubit] signInWithGoogle() AuthException: '
        '${e.code} - ${e.message}',
      );
      final profiles = await _safeLoadProfiles(previousProfiles);
      emit(AuthUnauthenticated(
        savedProfiles: profiles,
        errorMessage: e.code == AuthErrorCode.cancelled ? null : e.message,
      ));
    } catch (e) {
      debugPrint('[OpenOar AuthCubit] signInWithGoogle() error: $e');
      final profiles = await _safeLoadProfiles(previousProfiles);
      emit(AuthUnauthenticated(
        savedProfiles: profiles,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Saves the new profile's display name and auto-loads into the home screen.
  Future<void> completeProfileSetup(String displayName) async {
    final current = state;
    if (current is! AuthProfileSetupRequired) return;

    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      emit(AuthProfileSetupRequired(
        pendingProfile: current.pendingProfile,
        savedProfiles: current.savedProfiles,
        errorMessage: 'Please enter a name for your profile.',
      ));
      return;
    }

    emit(AuthLoading(
      savedProfiles: current.savedProfiles,
      message: 'Saving profile...',
    ));

    try {
      final completed = await _authRepository.completeProfileSetup(
        profileId: current.pendingProfile.id,
        displayName: trimmed,
      );
      final profiles = await _authRepository.loadSavedProfiles();
      emit(AuthAuthenticated(
        activeProfile: completed,
        savedProfiles: profiles,
      ));
    } on AuthException catch (e) {
      emit(AuthProfileSetupRequired(
        pendingProfile: current.pendingProfile,
        savedProfiles: current.savedProfiles,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(AuthProfileSetupRequired(
        pendingProfile: current.pendingProfile,
        savedProfiles: current.savedProfiles,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Cancels profile setup and returns to the profile selector.
  Future<void> cancelProfileSetup() async {
    final profiles = await _safeLoadProfiles(_currentProfiles);
    emit(AuthUnauthenticated(savedProfiles: profiles));
  }

  /// Instantly switches to a saved profile without repeating Google Sign-In.
  Future<void> switchProfile(String profileId) async {
    final previousProfiles = _currentProfiles;
    emit(AuthLoading(
      savedProfiles: previousProfiles,
      message: 'Switching profile...',
    ));

    try {
      final active = await _authRepository.switchProfile(profileId);
      final profiles = await _authRepository.loadSavedProfiles();
      emit(AuthAuthenticated(
        activeProfile: active,
        savedProfiles: profiles,
      ));
    } on AuthException catch (e) {
      final profiles = await _safeLoadProfiles(previousProfiles);
      emit(AuthUnauthenticated(
        savedProfiles: profiles,
        errorMessage: e.message,
      ));
    } catch (e) {
      final profiles = await _safeLoadProfiles(previousProfiles);
      emit(AuthUnauthenticated(
        savedProfiles: profiles,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Returns to the profile selector while preserving all saved profiles.
  Future<void> switchUserRequested() async {
    await _authRepository.signOutActiveProfile();
    final profiles = await _safeLoadProfiles(_currentProfiles);
    emit(AuthUnauthenticated(savedProfiles: profiles));
  }

  /// Permanently removes a saved profile from this device.
  Future<void> removeProfile(String profileId) async {
    await _authRepository.removeProfile(profileId);
    final profiles = await _safeLoadProfiles(_currentProfiles);
    emit(AuthUnauthenticated(savedProfiles: profiles));
  }

  /// Clears any visible error banner on the login screen.
  void clearError() {
    final current = state;
    if (current is AuthUnauthenticated && current.errorMessage != null) {
      emit(AuthUnauthenticated(savedProfiles: current.savedProfiles));
    }
  }

  Future<List<RowerProfile>> _safeLoadProfiles(
    List<RowerProfile> fallback,
  ) async {
    try {
      return await _authRepository.loadSavedProfiles();
    } catch (_) {
      return fallback;
    }
  }
}
