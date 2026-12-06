import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../core/storage/app_database.dart';

/// Writes server rows (from RPCs or realtime) into the local Drift cache.
///
/// Server messages are stored with `localId = server id`. When the server copy
/// of a message we sent arrives, the optimistic row (keyed by its
/// client_message_id) is replaced and its attachments are moved over, so a
/// message never appears twice.
class LocalMessageStore {
  final AppDatabase _db;
  final String _myUserId;

  LocalMessageStore(this._db, this._myUserId);

  static DateTime? _date(dynamic v) =>
      v == null ? null : DateTime.parse(v as String).toLocal();

  Future<void> upsertMessages(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    await _db.transaction(() async {
      for (final row in rows) {
        await _upsertMessage(row);
      }
    });
  }

  Future<void> _upsertMessage(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final clientMessageId = row['client_message_id'] as String;
    final senderId = row['sender_id'] as String;
    final metadata = row['metadata'];

    await _db.into(_db.localMessages).insertOnConflictUpdate(
          LocalMessagesCompanion.insert(
            localId: id,
            serverId: Value(id),
            clientMessageId: clientMessageId,
            conversationId: row['conversation_id'] as String,
            senderId: senderId,
            messageType: row['message_type'] as String,
            textContent: Value(row['text_content'] as String?),
            metadata: Value(metadata == null
                ? '{}'
                : (metadata is String ? metadata : jsonEncode(metadata))),
            replyToMessageId: Value(row['reply_to_message_id'] as String?),
            createdAt: _date(row['created_at']) ?? DateTime.now(),
            serverUpdatedAt: Value(_date(row['updated_at'])),
            deliveryStatus: senderId == _myUserId ? 'sent' : 'delivered',
            isOptimistic: const Value(false),
            deletedForEveryoneAt: Value(_date(row['deleted_for_everyone_at'])),
            editedAt: Value(_date(row['edited_at'])),
          ),
        );

    if (senderId == _myUserId && clientMessageId != id) {
      // Move optimistic attachments to the server message, then drop the
      // optimistic row.
      await (_db.update(_db.localMessageAttachments)
            ..where((t) => t.localMessageId.equals(clientMessageId)))
          .write(LocalMessageAttachmentsCompanion(
        localMessageId: Value(id),
        serverMessageId: Value(id),
      ));
      await (_db.delete(_db.localMessages)
            ..where((t) => t.localId.equals(clientMessageId)))
          .go();
    }
  }

  /// Upserts `message_attachments` rows. If an optimistic attachment with the
  /// same storage path exists (our own upload), it is updated in place so the
  /// local file keeps being used.
  Future<void> upsertAttachments(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    await _db.transaction(() async {
      for (final row in rows) {
        final serverId = row['id'] as String;
        final storagePath = row['storage_path'] as String;
        final messageId = row['message_id'] as String;
        final message = await (_db.select(_db.localMessages)
              ..where((t) => t.localId.equals(messageId)))
            .getSingleOrNull();

        final existing = await (_db.select(_db.localMessageAttachments)
              ..where((t) =>
                  t.storagePath.equals(storagePath) | t.localId.equals(serverId))
              ..limit(1))
            .getSingleOrNull();

        final companion = LocalMessageAttachmentsCompanion(
          serverId: Value(serverId),
          localMessageId: Value(messageId),
          serverMessageId: Value(messageId),
          conversationId: Value(message?.conversationId ?? existing?.conversationId ?? ''),
          attachmentKind: Value(row['attachment_kind'] as String),
          storageBucket: Value(row['storage_bucket'] as String? ?? 'chat-media'),
          storagePath: Value(storagePath),
          thumbnailPath: Value(row['thumbnail_path'] as String?),
          mimeType: Value(row['mime_type'] as String?),
          originalFilename: Value(row['original_filename'] as String?),
          fileSize: Value(row['file_size'] as int?),
          width: Value(row['width'] as int?),
          height: Value(row['height'] as int?),
          durationMs: Value(row['duration_ms'] as int?),
          sortOrder: Value(row['sort_order'] as int? ?? 0),
          uploadStatus: const Value('sent'),
          uploadProgress: const Value(1.0),
          deletedAt: Value(_date(row['deleted_at'])),
        );

        if (existing != null) {
          await (_db.update(_db.localMessageAttachments)
                ..where((t) => t.localId.equals(existing.localId)))
              .write(companion);
        } else {
          await _db
              .into(_db.localMessageAttachments)
              .insert(companion.copyWith(localId: Value(serverId)));
        }
      }
    });
  }
}
