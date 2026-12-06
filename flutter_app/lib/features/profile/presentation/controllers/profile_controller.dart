import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/profile_providers.dart';

class ProfileController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> completeProfile({
    required String username,
    required String displayName,
    String? avatarPath,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(profileRepositoryProvider).completeProfile(
        username: username,
        displayName: displayName,
        avatarPath: avatarPath,
      );
    });
  }
}

final profileControllerProvider = AsyncNotifierProvider<ProfileController, void>(() {
  return ProfileController();
});
