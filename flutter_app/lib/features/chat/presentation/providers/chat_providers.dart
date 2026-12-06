import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../../../core/storage/app_database.dart';
import '../../data/datasources/chat_sync_service.dart';
import '../../data/datasources/media_cache_service.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/repositories/chat_repository.dart';

String _requireUserId(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) throw StateError('Not signed in');
  return userId;
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(
    ref.watch(supabaseClientProvider),
    ref.watch(databaseProvider),
    _requireUserId(ref),
  );
});

final mediaCacheServiceProvider = Provider<MediaCacheService>((ref) {
  return MediaCacheService(ref.watch(supabaseClientProvider));
});

final chatSyncServiceProvider = Provider<ChatSyncService>((ref) {
  final service = ChatSyncService(
    ref.watch(supabaseClientProvider),
    ref.watch(databaseProvider),
    _requireUserId(ref),
  );
  service.start();
  ref.onDispose(service.dispose);
  return service;
});

/// Reactive conversation list from the local cache (kept fresh by the sync service).
final chatsProvider = StreamProvider<List<LocalConversation>>((ref) {
  ref.watch(chatSyncServiceProvider);
  return ref.watch(chatRepositoryProvider).watchConversations();
});

final conversationProvider = StreamProvider.autoDispose.family<LocalConversation?, String>((ref, id) {
  return ref.watch(chatRepositoryProvider).watchConversation(id);
});

/// Messages of one conversation. While watched, the chat is subscribed to
/// realtime, its newest page is fetched, and incoming messages mark it read.
final messagesProvider = StreamProvider.autoDispose.family<List<ChatMessage>, String>((ref, conversationId) {
  final sync = ref.watch(chatSyncServiceProvider);
  final repo = ref.watch(chatRepositoryProvider);

  sync.subscribeToConversation(
    conversationId,
    onIncoming: () => repo.markConversationRead(conversationId),
  );
  repo.syncLatestMessages(conversationId).then((_) => repo.markConversationRead(conversationId));
  ref.onDispose(() => sync.unsubscribeFromConversation(conversationId));

  return repo.watchMessages(conversationId);
});
