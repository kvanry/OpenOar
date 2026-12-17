import 'package:flutter_test/flutter_test.dart';
import 'package:open_oar/features/auth/data/models/rower_profile_dto.dart';
import 'package:open_oar/features/auth/domain/entities/rower_profile.dart';

void main() {
  group('RowerProfileDto', () {
    test('round-trips RowerProfile to JSON and back', () {
      final original = RowerProfile(
        id: 'uid-123',
        displayName: 'Alex Mercer',
        email: 'alex@example.com',
        photoUrl: 'https://example.com/avatar.png',
        lastActiveAt: DateTime.utc(2026, 12, 17, 14, 30),
        needsCloudReauth: true,
      );

      final dto = RowerProfileDto.fromEntity(original);
      final json = dto.toJson();
      final restored = RowerProfileDto.fromJson(json).toEntity();

      expect(restored.id, original.id);
      expect(restored.displayName, original.displayName);
      expect(restored.email, original.email);
      expect(restored.photoUrl, original.photoUrl);
      expect(restored.lastActiveAt.toUtc(), original.lastActiveAt);
      expect(restored.needsCloudReauth, original.needsCloudReauth);
    });
  });
}
