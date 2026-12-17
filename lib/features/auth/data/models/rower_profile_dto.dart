import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

/// Data transfer object for persisting [RowerProfile] as JSON.
class RowerProfileDto {
  const RowerProfileDto({
    required this.id,
    required this.displayName,
    required this.email,
    required this.lastActiveAtIso,
    this.photoUrl,
    this.needsCloudReauth = false,
    this.hasCompletedSetup = true,
  });

  factory RowerProfileDto.fromEntity(RowerProfile entity) {
    return RowerProfileDto(
      id: entity.id,
      displayName: entity.displayName,
      email: entity.email,
      photoUrl: entity.photoUrl,
      lastActiveAtIso: entity.lastActiveAt.toUtc().toIso8601String(),
      needsCloudReauth: entity.needsCloudReauth,
      hasCompletedSetup: entity.hasCompletedSetup,
    );
  }

  factory RowerProfileDto.fromJson(Map<String, dynamic> json) {
    return RowerProfileDto(
      id: json['id'] as String,
      displayName: json['displayName'] as String? ?? 'Rower',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      lastActiveAtIso: json['lastActiveAt'] as String? ??
          DateTime.now().toUtc().toIso8601String(),
      needsCloudReauth: json['needsCloudReauth'] as bool? ?? false,
      hasCompletedSetup: json['hasCompletedSetup'] as bool? ?? true,
    );
  }

  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String lastActiveAtIso;
  final bool needsCloudReauth;
  final bool hasCompletedSetup;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'lastActiveAt': lastActiveAtIso,
      'needsCloudReauth': needsCloudReauth,
      'hasCompletedSetup': hasCompletedSetup,
    };
  }

  RowerProfile toEntity() {
    return RowerProfile(
      id: id,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      lastActiveAt: DateTime.tryParse(lastActiveAtIso)?.toLocal() ??
          DateTime.now(),
      needsCloudReauth: needsCloudReauth,
      hasCompletedSetup: hasCompletedSetup,
    );
  }
}
