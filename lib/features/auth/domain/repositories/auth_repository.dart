import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

/// Contract for multi-profile authentication and saved profile switching.
abstract interface class AuthRepository {
  /// Returns all saved profiles on this device, ordered by most recently active.
  Future<List<RowerProfile>> loadSavedProfiles();

  /// Returns the currently active profile if one is logged in, otherwise `null`.
  Future<RowerProfile?> getActiveProfile();

  /// Runs the interactive Google Sign-In + Firebase Auth flow to add or refresh
  /// a profile. New profiles return with `hasCompletedSetup == false` until
  /// [completeProfileSetup] is called.
  Future<RowerProfile> signInWithGoogle();

  /// Saves the user's chosen profile name, marks setup complete, and activates
  /// the profile.
  Future<RowerProfile> completeProfileSetup({
    required String profileId,
    required String displayName,
  });

  /// Switches the active session to a previously saved profile without
  /// requiring the interactive Google Sign-In flow again.
  Future<RowerProfile> switchProfile(String profileId);

  /// Signs out of the active profile view (returning to profile selection)
  /// while keeping all saved profiles intact for instant re-entry.
  Future<void> signOutActiveProfile();

  /// Permanently removes a saved profile from this device.
  Future<void> removeProfile(String profileId);
}
