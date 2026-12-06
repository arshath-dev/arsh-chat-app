import '../../../../shared/models/profile.dart';

abstract class ProfileRepository {
  Future<Profile> completeProfile({
    required String username,
    required String displayName,
    String? avatarPath,
  });
}
