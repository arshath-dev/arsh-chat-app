import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../shared/models/profile.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SupabaseClient _client;

  ProfileRepositoryImpl(this._client);

  @override
  Future<Profile> completeProfile({
    required String username,
    required String displayName,
    String? avatarPath,
  }) async {
    try {
      final response = await _client.rpc('complete_profile', params: {
        'p_username': username,
        'p_display_name': displayName,
        'p_avatar_path': avatarPath,
      });
      return Profile.fromJson(response);
    } catch (e, st) {
      appLogger.error('Failed to complete profile via RPC', e, st);
      // Since it's Postgres checking constraints, unique violations will throw PostgrestException.
      // We could parse it and throw a specific UsernameTakenFailure.
      if (e is PostgrestException && e.message.contains('unique constraint')) {
        throw Exception('This username was just taken. Please choose another one.');
      }
      if (e is PostgrestException && e.message.contains('check constraint')) {
        throw Exception('Username must be 3-20 characters, lowercase, numbers, or underscores.');
      }
      throw Exception('An unexpected error occurred while saving your profile.');
    }
  }
}
