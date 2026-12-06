import 'dart:io';
import 'package:mime/mime.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../shared/models/profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SupabaseClient _client;

  ProfileRepositoryImpl(this._client);

  String get _uid => _client.auth.currentUser!.id;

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
      return Profile.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e, st) {
      appLogger.error('Failed to complete profile via RPC', e, st);
      // 23505 = unique_violation, 23514 = check_violation
      if (e.code == '23505') {
        throw Exception('That username is taken. Please choose another one.');
      }
      if (e.code == '23514') {
        throw Exception('Username must be 3-20 characters: lowercase letters, numbers or underscores.');
      }
      throw Exception('Could not save your profile. Please try again.');
    } catch (e, st) {
      appLogger.error('Failed to complete profile', e, st);
      throw Exception('Could not save your profile. Check your connection and try again.');
    }
  }

  @override
  Future<void> updateProfile({String? displayName, String? bio, String? avatarPath}) async {
    final values = <String, dynamic>{
      'display_name': ?displayName,
      'bio': ?bio,
      'avatar_path': ?avatarPath,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    await _client.from('profiles').update(values).eq('id', _uid);
  }

  @override
  Future<String> uploadAvatar(String localFilePath) async {
    final file = File(localFilePath);
    final mime = lookupMimeType(localFilePath) ?? 'image/jpeg';
    final ext = mime.split('/').last;
    // A new name per upload so cached copies of the old picture are not reused.
    final path = '$_uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _client.storage.from('avatars').upload(
          path,
          file,
          fileOptions: FileOptions(contentType: mime, upsert: true),
        );
    return path;
  }
}
