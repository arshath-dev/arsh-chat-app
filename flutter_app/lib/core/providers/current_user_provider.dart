import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_providers.dart';
import 'auth_state_provider.dart';
import '../../shared/models/profile.dart';
import '../logging/app_logger.dart';

final currentUserProvider = StreamProvider<Profile?>((ref) {
  final authState = ref.watch(authStateProvider).valueOrNull;
  final session = authState?.session;
  final client = ref.watch(supabaseClientProvider);

  if (session == null) {
    return Stream.value(null);
  }

  // Subscribe to profile changes
  return client
      .from('profiles')
      .stream(primaryKey: ['id'])
      .eq('id', session.user.id)
      .map((event) {
        if (event.isEmpty) return null;
        try {
          return Profile.fromJson(event.first);
        } catch (e, st) {
          appLogger.error('Failed to parse Profile JSON', e, st);
          return null;
        }
      })
      .handleError((error, stackTrace) {
        appLogger.error('Current user profile stream error', error, stackTrace);
      });
});
