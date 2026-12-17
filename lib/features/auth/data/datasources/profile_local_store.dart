import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:open_oar/features/auth/data/models/rower_profile_dto.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistence contract for saved rower profiles and active profile selection.
abstract interface class ProfileLocalStore {
  Future<List<RowerProfile>> readProfiles();
  Future<void> writeProfiles(List<RowerProfile> profiles);
  Future<String?> readActiveProfileId();
  Future<void> writeActiveProfileId(String? profileId);
}

/// Persists saved profiles in [FlutterSecureStorage] and the active profile ID
/// in [SharedPreferences].
class SecureProfileLocalStore implements ProfileLocalStore {
  SecureProfileLocalStore({
    required this._secureStorage,
    required this._preferences,
  });

  static const String _profilesKey = 'open_oar.saved_profiles.v1';
  static const String _activeProfileKey = 'open_oar.active_profile_id.v1';

  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _preferences;

  @override
  Future<List<RowerProfile>> readProfiles() async {
    final raw = await _secureStorage.read(key: _profilesKey);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    final profiles = decoded
        .whereType<Map<String, dynamic>>()
        .map((map) => RowerProfileDto.fromJson(map).toEntity())
        .toList();

    profiles.sort((a, b) => b.lastActiveAt.compareTo(a.lastActiveAt));
    return profiles;
  }

  @override
  Future<void> writeProfiles(List<RowerProfile> profiles) async {
    final encoded = jsonEncode(
      profiles.map((p) => RowerProfileDto.fromEntity(p).toJson()).toList(),
    );
    await _secureStorage.write(key: _profilesKey, value: encoded);
  }

  @override
  Future<String?> readActiveProfileId() async {
    return _preferences.getString(_activeProfileKey);
  }

  @override
  Future<void> writeActiveProfileId(String? profileId) async {
    if (profileId == null) {
      await _preferences.remove(_activeProfileKey);
    } else {
      await _preferences.setString(_activeProfileKey, profileId);
    }
  }
}
