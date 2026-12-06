import 'dart:async';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/storage/app_database.dart';
import '../local_message_store.dart';

/// Keeps the local conversation list and open chats in sync with Supabase.
///
/// Uses Realtime "Postgres Changes"; the server applies RLS, so each user only
/// receives rows from conversations they belong to.
class ChatSyncService {
  final SupabaseClient _client;
  final AppDatabase _db;
  final String _userId;
  final LocalMessageStore _store;

  RealtimeChannel? _listChannel;
  final Map<String, RealtimeChannel> _conversationChannels = {};
  Timer? _refreshDebounce;
  bool _disposed = false;

  ChatSyncService(this._client, this._db, this._userId)
      : _store = LocalMessageStore(_db, _userId);

  Future<void> start() async {
    _listChannel = _client
        .channel('chat-list:$_userId')
        // Any conversation row we can see changed (new last message, title...).
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'conversations',
          callback: (_) => _scheduleRefresh(),
        )
        // Our memberships changed (added to a chat, muted, archived...).
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'conversation_members',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: _userId,
          ),
          callback: (_) => _scheduleRefresh(),
        )
        .subscribe((status, [error]) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        // Catch anything that happened before the subscription was live.
        _scheduleRefresh();
      } else if (error != null) {
        appLogger.error('Chat list realtime error', error);
      }
    });

    await refreshConversations();
  }

  void _scheduleRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 300), refreshConversations);
  }

  /// Replaces the local conversation list with the server snapshot.
  Future<void> refreshConversations() async {
    if (_disposed) return;
    try {
      final response = await _client.rpc('get_conversation_list');
      final rows = (response as List).cast<Map<String, dynamic>>();
      DateTime? date(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();

      final convos = rows
          .map((row) => LocalConversationsCompanion.insert(
                id: row['id'] as String,
                conversationType: row['conversation_type'] as String,
                displayName: Value(row['display_name'] as String?),
                avatarPath: Value(row['avatar_path'] as String?),
                lastMessageId: Value(row['last_message_id'] as String?),
                lastMessagePreview: Value(row['last_message_preview'] as String?),
                lastActivityAt: Value(date(row['last_activity_at'])),
                unreadCount: Value((row['unread_count'] as num?)?.toInt() ?? 0),
                isMuted: Value(row['is_muted'] as bool? ?? false),
                isArchived: Value(row['is_archived'] as bool? ?? false),
                isPinned: Value(row['is_pinned'] as bool? ?? false),
                membershipStatus: Value(row['membership_status'] as String?),
                serverUpdatedAt: Value(date(row['server_updated_at'])),
              ))
          .toList();

      if (_disposed) return;
      final ids = rows.map((r) => r['id'] as String).toList();
      await _db.transaction(() async {
        await (_db.delete(_db.localConversations)..where((t) => t.id.isNotIn(ids))).go();
        await _db.batch((b) => b.insertAllOnConflictUpdate(_db.localConversations, convos));
      });
    } catch (e, st) {
      appLogger.error('Failed to refresh conversation list', e, st);
    }
  }

  /// Live messages for an open chat.
  void subscribeToConversation(String conversationId, {void Function()? onIncoming}) {
    if (_conversationChannels.containsKey(conversationId)) return;

    final channel = _client
        .channel('conversation:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) async {
            final row = payload.newRecord;
            if (row.isEmpty) return;
            await _store.upsertMessages([row]);
            if (row['message_type'] != 'text') {
              // Attachments are inserted in the same transaction as the
              // message, so they are readable by now.
              await _fetchAttachments([row['id'] as String]);
            }
            if (row['sender_id'] != _userId) onIncoming?.call();
          },
        )
        .subscribe((status, [error]) {
      if (error != null) appLogger.error('Conversation realtime error', error);
    });

    _conversationChannels[conversationId] = channel;
  }

  Future<void> _fetchAttachments(List<String> messageIds) async {
    try {
      final rows = await _client
          .from('message_attachments')
          .select()
          .inFilter('message_id', messageIds);
      await _store.upsertAttachments(rows.cast<Map<String, dynamic>>());
    } catch (e, st) {
      appLogger.error('Failed to fetch realtime attachments', e, st);
    }
  }

  void unsubscribeFromConversation(String conversationId) {
    final channel = _conversationChannels.remove(conversationId);
    if (channel != null) _client.removeChannel(channel);
  }

  void dispose() {
    _disposed = true;
    _refreshDebounce?.cancel();
    if (_listChannel != null) _client.removeChannel(_listChannel!);
    for (final channel in _conversationChannels.values) {
      _client.removeChannel(channel);
    }
    _conversationChannels.clear();
  }
}
