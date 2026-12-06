import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/models/profile.dart';
import 'auth_state_provider.dart';
import 'current_user_provider.dart';

sealed class AppAccessState {
  const AppAccessState();
}

class AppInitializing extends AppAccessState {}
class AppUnauthenticated extends AppAccessState {}
class AppProfileLoading extends AppAccessState {}
class AppAuthenticated extends AppAccessState {
  final Profile profile;
  const AppAuthenticated(this.profile);
}
class AppSuspended extends AppAccessState {
  final Profile profile;
  const AppSuspended(this.profile);
}
class AppProfileMissing extends AppAccessState {}
class AppInitializationFailed extends AppAccessState {
  final Object error;
  const AppInitializationFailed(this.error);
}

final appAccessProvider = Provider<AppAccessState>((ref) {
  final authAsyncValue = ref.watch(authStateProvider);
  
  if (authAsyncValue.isLoading) {
    return AppInitializing();
  }
  
  if (authAsyncValue.hasError) {
    return AppInitializationFailed(authAsyncValue.error!);
  }

  final session = authAsyncValue.valueOrNull?.session;
  if (session == null) {
    return AppUnauthenticated();
  }

  final profileAsyncValue = ref.watch(currentUserProvider);
  
  if (profileAsyncValue.isLoading) {
    return AppProfileLoading();
  }

  if (profileAsyncValue.hasError) {
    return AppInitializationFailed(profileAsyncValue.error!);
  }

  final profile = profileAsyncValue.valueOrNull;
  if (profile == null) {
    return AppProfileMissing();
  }
  if (profile.isSuspended || profile.isDeleted) {
    return AppSuspended(profile);
  }

  if (profile.username.isEmpty || profile.profileCompletedAt == null) {
    return AppProfileMissing();
  }

  return AppAuthenticated(profile);
});
