import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/providers/supabase_providers.dart';
import '../../../core/storage/app_database.dart';
import '../data/groups_repository.dart';

final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  return GroupsRepository(ref.watch(supabaseClientProvider), ref.watch(databaseProvider));
});

final groupInfoProvider = FutureProvider.autoDispose.family<GroupInfo, String>((ref, conversationId) {
  return ref.watch(groupsRepositoryProvider).getInfo(conversationId);
});

/// Cached members of a conversation (sender names in group chats).
final conversationMembersProvider =
    StreamProvider.autoDispose.family<Map<String, LocalMember>, String>((ref, conversationId) {
  return ref.watch(groupsRepositoryProvider).watchMembers(conversationId);
});
