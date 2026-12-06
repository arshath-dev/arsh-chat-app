import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/app_database.dart';
import 'auth_state_provider.dart';
import 'supabase_providers.dart';

/// The signed-in user's id. Re-evaluates on every auth change, so everything
/// that depends on it (local database, sync services) is rebuilt per user.
final currentUserIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authStateProvider).value;
  return auth?.session?.user.id ??
      ref.read(supabaseClientProvider).auth.currentUser?.id;
});

/// One local database file per user (`chat_db_<userId>.sqlite`).
final databaseProvider = Provider<AppDatabase>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    throw StateError('Database accessed without an authenticated user');
  }
  final db = AppDatabase.forUser(userId);
  ref.onDispose(db.close);
  return db;
});
