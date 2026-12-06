import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/app_database.dart';
import '../../core/providers/supabase_providers.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final currentUserId = ref.watch(supabaseClientProvider).auth.currentUser?.id;
  if (currentUserId == null) {
    throw Exception('Database accessed without an authenticated user');
  }
  final db = AppDatabase.forUser(currentUserId);
  ref.onDispose(() => db.close());
  return db;
});
