import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:open_oar/features/auth/data/datasources/profile_local_store.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:open_oar/features/auth/domain/failures/auth_exception.dart';
import 'package:open_oar/features/auth/domain/repositories/auth_repository.dart';

/// Firebase + Google Sign-In implementation of [AuthRepository] with
/// multi-profile persistence for instant profile switching.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this._localStore,
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuthOverride = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final ProfileLocalStore _localStore;
  final FirebaseAuth? _firebaseAuthOverride;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  bool get _isFirebaseReady =>
      _firebaseAuthOverride != null || Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => _firebaseAuthOverride ?? FirebaseAuth.instance;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  @override
  Future<List<RowerProfile>> loadSavedProfiles() async {
    final profiles = await _localStore.readProfiles();
    return profiles.where((p) => p.hasCompletedSetup).toList();
  }

  @override
  Future<RowerProfile?> getActiveProfile() async {
    final activeId = await _localStore.readActiveProfileId();
    if (activeId == null) return null;

    final profiles = await _localStore.readProfiles();
    for (final profile in profiles) {
      if (profile.id == activeId) return profile;
    }
    return null;
  }

  @override
  Future<RowerProfile> signInWithGoogle() async {
    if (!_isFirebaseReady) {
      throw const AuthException(
        AuthErrorCode.firebaseNotConfigured,
        'Firebase is not configured yet. Run "flutterfire configure" and '
        'initialize Firebase in main.dart.',
      );
    }

    try {
      debugPrint('[OpenOar Auth] Initializing GoogleSignIn...');
      await _ensureGoogleInitialized();
      debugPrint('[OpenOar Auth] GoogleSignIn initialized.');

      // Sign out of Google's current cached session first so the account picker
      // always lets the user choose any Google account for a new profile.
      debugPrint('[OpenOar Auth] Calling GoogleSignIn.signOut()...');
      await _googleSignIn.signOut();

      debugPrint('[OpenOar Auth] Calling GoogleSignIn.authenticate()...');
      final googleUser = await _googleSignIn.authenticate();
      debugPrint(
        '[OpenOar Auth] Google account selected: ${googleUser.email} '
        '(name: ${googleUser.displayName})',
      );

      final idToken = googleUser.authentication.idToken;
      debugPrint(
        '[OpenOar Auth] Google idToken present: ${idToken != null && idToken.isNotEmpty} '
        '(length: ${idToken?.length ?? 0})',
      );

      if (idToken == null || idToken.isEmpty) {
        throw const AuthException(
          AuthErrorCode.unknown,
          'Google Sign-In did not return an ID token.',
        );
      }

      debugPrint('[OpenOar Auth] Signing into Firebase with Google credential...');
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      debugPrint('[OpenOar Auth] Firebase signInWithCredential complete. uid=${user?.uid}');

      if (user == null) {
        throw const AuthException(
          AuthErrorCode.unknown,
          'Firebase authentication succeeded without a user record.',
        );
      }

      final existingProfiles = await _localStore.readProfiles();
      RowerProfile? existing;
      for (final p in existingProfiles) {
        if (p.id == user.uid) {
          existing = p;
          break;
        }
      }

      if (existing != null && existing.hasCompletedSetup) {
        debugPrint('[OpenOar Auth] Existing profile found for ${user.uid}, auto-loading.');
        final refreshed = existing.copyWith(
          email: user.email ?? googleUser.email,
          photoUrl: user.photoURL ?? googleUser.photoUrl ?? existing.photoUrl,
          lastActiveAt: DateTime.now(),
          needsCloudReauth: false,
        );
        await _upsertProfile(refreshed, activate: true);
        return refreshed;
      }

      debugPrint('[OpenOar Auth] New profile ${user.uid}, requiring name setup.');
      final pendingProfile = RowerProfile(
        id: user.uid,
        displayName: user.displayName ?? googleUser.displayName ?? '',
        email: user.email ?? googleUser.email,
        photoUrl: user.photoURL ?? googleUser.photoUrl,
        lastActiveAt: DateTime.now(),
        needsCloudReauth: false,
        hasCompletedSetup: false,
      );

      await _upsertProfile(pendingProfile, activate: false);
      return pendingProfile;
    } on GoogleSignInException catch (e, st) {
      debugPrint(
        '[OpenOar Auth] GoogleSignInException: code=${e.code.name}, '
        'description=${e.description}, details=${e.details}\n$st',
      );
      if (_isPureUserCancellation(e)) {
        throw const AuthException(
          AuthErrorCode.cancelled,
          'Google Sign-In was cancelled.',
        );
      }
      final detail = e.description?.trim();
      final detailSuffix =
          (detail != null && detail.isNotEmpty) ? ': $detail' : '';
      throw AuthException(
        AuthErrorCode.unknown,
        'Google Sign-In failed (${e.code.name}$detailSuffix). '
        'Please try again or contact support if this persists.',
      );
    } on FirebaseAuthException catch (e, st) {
      debugPrint(
        '[OpenOar Auth] FirebaseAuthException: code=${e.code}, '
        'message=${e.message}\n$st',
      );
      if (e.code == 'network-request-failed') {
        throw const AuthException(
          AuthErrorCode.networkError,
          'Network error during sign-in. Check your connection and try again.',
        );
      }
      if (e.code == 'user-disabled') {
        throw const AuthException(
          AuthErrorCode.unknown,
          'This account has been disabled (user-disabled). '
          'Please contact support.',
        );
      }
      throw AuthException(
        AuthErrorCode.unknown,
        'Authentication failed (${e.code}): '
        '${e.message ?? 'Please try again or contact support.'}',
      );
    } on AuthException catch (e, st) {
      debugPrint('[OpenOar Auth] AuthException: ${e.code} - ${e.message}\n$st');
      rethrow;
    } catch (e, st) {
      debugPrint('[OpenOar Auth] Unexpected error: $e\n$st');
      throw AuthException(
        AuthErrorCode.unknown,
        'Unexpected sign-in error: $e. Please try again or contact support.',
      );
    }
  }

  @override
  Future<RowerProfile> completeProfileSetup({
    required String profileId,
    required String displayName,
  }) async {
    final profiles = await _localStore.readProfiles();
    final index = profiles.indexWhere((p) => p.id == profileId);
    if (index == -1) {
      throw const AuthException(
        AuthErrorCode.profileNotFound,
        'Profile not found for setup.',
      );
    }

    final completed = profiles[index].copyWith(
      displayName: displayName.trim(),
      lastActiveAt: DateTime.now(),
      hasCompletedSetup: true,
    );

    await _upsertProfile(completed, activate: true);
    return completed;
  }

  @override
  Future<RowerProfile> switchProfile(String profileId) async {
    final profiles = await _localStore.readProfiles();
    final index = profiles.indexWhere((p) => p.id == profileId);
    if (index == -1) {
      throw const AuthException(
        AuthErrorCode.profileNotFound,
        'Saved profile not found.',
      );
    }

    var target = profiles[index].copyWith(lastActiveAt: DateTime.now());

    // Best-effort check of Firebase session without forcing an interactive
    // Google Sign-In popup when switching profiles on a shared rower.
    if (_isFirebaseReady) {
      final currentFirebaseUid = _auth.currentUser?.uid;
      final needsCloudReauth = currentFirebaseUid != target.id;
      target = target.copyWith(needsCloudReauth: needsCloudReauth);
    }

    await _upsertProfile(target, activate: true);
    return target;
  }

  @override
  Future<void> signOutActiveProfile() async {
    // Only clear the active profile selection; keep saved profiles on-device
    // so the user can switch back with a single tap without Google Sign-In.
    await _localStore.writeActiveProfileId(null);
  }

  @override
  Future<void> removeProfile(String profileId) async {
    final profiles = await _localStore.readProfiles();
    final updated = profiles.where((p) => p.id != profileId).toList();
    await _localStore.writeProfiles(updated);

    final activeId = await _localStore.readActiveProfileId();
    if (activeId == profileId) {
      await _localStore.writeActiveProfileId(null);
      if (_isFirebaseReady && _auth.currentUser?.uid == profileId) {
        await _auth.signOut();
      }
    }
  }

  bool _isPureUserCancellation(GoogleSignInException e) {
    if (e.code != GoogleSignInExceptionCode.canceled) return false;
    final desc = e.description?.trim().toLowerCase() ?? '';
    if (desc.isEmpty) return true;
    return desc == 'canceled' ||
        desc == 'cancelled' ||
        desc.contains('user cancel');
  }

  Future<void> _upsertProfile(
    RowerProfile profile, {
    required bool activate,
  }) async {
    final existing = await _localStore.readProfiles();
    final updated = [
      profile,
      ...existing.where((p) => p.id != profile.id),
    ];
    await _localStore.writeProfiles(updated);
    if (activate) {
      await _localStore.writeActiveProfileId(profile.id);
    }
  }
}
