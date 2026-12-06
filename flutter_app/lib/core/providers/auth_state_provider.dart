import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_providers.dart';
import '../logging/app_logger.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.handleError((error, stackTrace) {
    appLogger.error('Auth state stream error', error, stackTrace);
  });
});
