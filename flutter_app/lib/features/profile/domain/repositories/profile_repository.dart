import '../../../../shared/models/profile.dart';

abstract class ProfileRepository {
  Future<Profile> completeProfile({
    required String username,
    required String displayName,
    String? avatarPath,
  });

  Future<void> updateProfile({String? displayName, String? bio, String? avatarPath});

  /// Uploads an image to the public `avatars` bucket and returns its path.
  Future<String> uploadAvatar(String localFilePath);
}
