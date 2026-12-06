import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../../../core/providers/database_provider.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/datasources/chat_sync_service.dart';
import '../../data/datasources/media_cache_service.dart';
import '../../../../core/storage/app_database.dart';
import '../../../../core/providers/app_access_provider.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(
    ref.watch(supabaseClientProvider),
    ref.watch(databaseProvider),
  );
});

final mediaCacheServiceProvider = Provider<MediaCacheService>((ref) {
  return MediaCacheService(ref.watch(supabaseClientProvider));
});

final chatSyncServiceProvider = Provider<ChatSyncService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final db = ref.watch(databaseProvider);
  final userId = client.auth.currentUser?.id;
  
  if (userId == null) {
    throw Exception('Cannot initialize ChatSyncService without user ID');
  }

  final service = ChatSyncService(client, db, userId);
  
  // Initial sync when the service is created
  service.startInitialSync();

  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

// A stream provider for the UI to consume the reactive list of conversations from Drift
final chatsProvider = StreamProvider<List<LocalConversation>>((ref) {
  // Ensure the sync service is kept alive as long as chats are being watched
  ref.watch(chatSyncServiceProvider);
  return ref.watch(chatRepositoryProvider).watchConversations();
});

// A stream provider for the UI to consume the reactive list of messages for a specific conversation from Drift
final messagesProvider = StreamProvider.family<List<ChatMessage>, String>((ref, conversationId) {
  final syncService = ref.watch(chatSyncServiceProvider);
  
  // Subscribe to the specific conversation channel while this provider is alive
  syncService.subscribeToConversation(conversationId);
  ref.onDispose(() {
    syncService.unsubscribeFromConversation(conversationId);
  });
  
  return ref.watch(chatRepositoryProvider).watchMessages(conversationId);
});
