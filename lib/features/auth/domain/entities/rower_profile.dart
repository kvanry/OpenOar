import 'package:equatable/equatable.dart';

/// Pure domain entity representing a saved rower profile on this device.
class RowerProfile extends Equatable {
  const RowerProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.lastActiveAt,
    this.photoUrl,
    this.needsCloudReauth = false,
    this.hasCompletedSetup = true,
  });

  /// Firebase UID (or unique provider user ID).
  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;
  final DateTime lastActiveAt;

  /// True if cloud session expired and silent refresh wasn't possible.
  /// Local profile switching still works without forcing Google Sign-In.
  final bool needsCloudReauth;

  /// False when a user just signed in with Google for the first time and
  /// still needs to confirm or enter their rower profile name.
  final bool hasCompletedSetup;

  RowerProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    String? photoUrl,
    DateTime? lastActiveAt,
    bool? needsCloudReauth,
    bool? hasCompletedSetup,
  }) {
    return RowerProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      needsCloudReauth: needsCloudReauth ?? this.needsCloudReauth,
      hasCompletedSetup: hasCompletedSetup ?? this.hasCompletedSetup,
    );
  }

  @override
  List<Object?> get props => [
        id,
        displayName,
        email,
        photoUrl,
        lastActiveAt,
        needsCloudReauth,
        hasCompletedSetup,
      ];
}
