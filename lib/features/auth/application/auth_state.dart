import 'package:equatable/equatable.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

/// Immutable state hierarchy for multi-profile authentication.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before saved profiles are loaded from local storage.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Transitional state while loading profiles or authenticating with Google.
final class AuthLoading extends AuthState {
  const AuthLoading({
    this.savedProfiles = const [],
    this.message,
  });

  final List<RowerProfile> savedProfiles;
  final String? message;

  @override
  List<Object?> get props => [savedProfiles, message];
}

/// No active profile selected; displays saved profiles and Google Sign-In.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({
    this.savedProfiles = const [],
    this.errorMessage,
  });

  final List<RowerProfile> savedProfiles;
  final String? errorMessage;

  @override
  List<Object?> get props => [savedProfiles, errorMessage];
}

/// User signed in with Google and needs to confirm or enter their profile name.
final class AuthProfileSetupRequired extends AuthState {
  const AuthProfileSetupRequired({
    required this.pendingProfile,
    this.savedProfiles = const [],
    this.errorMessage,
  });

  final RowerProfile pendingProfile;
  final List<RowerProfile> savedProfiles;
  final String? errorMessage;

  @override
  List<Object?> get props => [pendingProfile, savedProfiles, errorMessage];
}

/// A rower profile is active and ready for the welcome/home experience.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.activeProfile,
    required this.savedProfiles,
  });

  final RowerProfile activeProfile;
  final List<RowerProfile> savedProfiles;

  @override
  List<Object?> get props => [activeProfile, savedProfiles];
}
