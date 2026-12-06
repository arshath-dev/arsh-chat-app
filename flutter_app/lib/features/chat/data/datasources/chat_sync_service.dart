import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drift/drift.dart';
import '../../../../core/storage/app_database.dart';
import '../../../../core/logging/app_logger.dart';

class ChatSyncService {
  final SupabaseClient _client;
  final AppDatabase _db;
  final String _userId;
  
  RealtimeChannel? _userChannel;
  final Map<String, RealtimeChannel> _activeConversationChannels = {};

  ChatSyncService(this._client, this._db, this._userId);

  Future<void> startInitialSync() async {
    // 1. Start user-level private channel (new conversations, removed from group, etc.)
    _startUserChannel();

    // 2. Fetch initial conversation list snapshot via RPC
    try {
      final response = await _client.rpc('get_conversation_list');
      if (response != null) {
        final convos = (response as List).map((row) => LocalConversationsCompanion.insert(
          id: row['id'] as String,
          conversationType: row['conversation_type'] as String,
          displayName: Value(row['display_name'] as String?),
          avatarPath: Value(row['avatar_path'] as String?),
          lastMessageId: Value(row['last_message_id'] as String?),
          lastMessagePreview: Value(row['last_message_preview'] as String?),
          lastActivityAt: Value(row['last_activity_at'] != null ? DateTime.parse(row['last_activity_at']) : null),
          unreadCount: Value(row['unread_count'] as int? ?? 0),
          isMuted: Value(row['is_muted'] as bool? ?? false),
          isArchived: Value(row['is_archived'] as bool? ?? false),
          isPinned: Value(row['is_pinned'] as bool? ?? false),
          membershipStatus: Value(row['membership_status'] as String?),
          serverUpdatedAt: Value(row['server_updated_at'] != null ? DateTime.parse(row['server_updated_at']) : null),
        )).toList();

        // 3. Upsert snapshot into Drift
        await _db.batch((batch) {
          batch.insertAll(
            _db.localConversations, 
            convos, 
            mode: InsertMode.insertOrReplace
          );
        });
      }
    } catch (e, st) {
      appLogger.error('Failed initial conversation sync', e, st);
    }
  }

  void _startUserChannel() {
    _userChannel?.unsubscribe();
    _userChannel = _client.channel('user:$_userId:chat-updates');
    
    // In a real app with proper Broadcast permissions, we'd listen to specific broadcast events here
    _userChannel?.onBroadcast(
      event: 'chat_updated',
      callback: (payload) {
        // Handle broadcast of a conversation update (e.g. new message in another chat)
        _handleConversationUpdate(payload);
      },
    ).subscribe((status, [error]) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        appLogger.info('Subscribed to user chat-updates channel');
      }
    });
  }

  Future<void> subscribeToConversation(String conversationId) async {
    if (_activeConversationChannels.containsKey(conversationId)) return;

    final channel = _client.channel('conversation:$conversationId');
    
    channel.onBroadcast(
      event: 'new_message',
      callback: (payload) {
        _handleNewMessage(conversationId, payload);
      }
    ).subscribe((status, [error]) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        appLogger.info('Subscribed to conversation:$conversationId');
      }
    });

    _activeConversationChannels[conversationId] = channel;
  }

  void unsubscribeFromConversation(String conversationId) {
    _activeConversationChannels[conversationId]?.unsubscribe();
    _activeConversationChannels.remove(conversationId);
  }

  Future<void> _handleNewMessage(String conversationId, Map<String, dynamic> payload) async {
    try {
      final msg = payload['message'];
      if (msg == null) return;

      // Upsert into LocalMessages
      await _db.into(_db.localMessages).insert(
        LocalMessagesCompanion.insert(
          localId: msg['id'] as String,
          serverId: Value(msg['id'] as String),
          clientMessageId: msg['client_message_id'] as String,
          conversationId: conversationId,
          senderId: msg['sender_id'] as String,
          messageType: msg['message_type'] as String,
          textContent: Value(msg['text_content'] as String?),
          createdAt: DateTime.parse(msg['created_at']),
          deliveryStatus: 'delivered',
          isOptimistic: const Value(false),
        ),
        mode: InsertMode.insertOrReplace,
      );

      // We should also update LocalConversations (lastMessagePreview, unreadCount, etc.)
      // but typically we wait for the user channel broadcast or handle it here if sufficient data is present.
    } catch (e, st) {
      appLogger.error('Failed to handle new message broadcast', e, st);
    }
  }

  Future<void> _handleConversationUpdate(Map<String, dynamic> payload) async {
    // Upsert into LocalConversations
    // ... logic to update drift from payload
  }

  void dispose() {
    _userChannel?.unsubscribe();
    for (var channel in _activeConversationChannels.values) {
      channel.unsubscribe();
    }
    _activeConversationChannels.clear();
  }
}
