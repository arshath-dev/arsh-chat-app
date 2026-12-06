import 'dart:io';
import 'package:drift/drift.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:rxdart/rxdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/storage/app_database.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/upload_transport.dart';
import '../local_message_store.dart';

class ChatRepositoryImpl implements ChatRepository {
  final SupabaseClient _client;
  final AppDatabase _db;
  final String _myUserId;
  final LocalMessageStore _store;
  final _uuid = const Uuid();

  static const _pageSize = 50;

  ChatRepositoryImpl(this._client, this._db, this._myUserId)
      : _store = LocalMessageStore(_db, _myUserId);

  @override
  Stream<List<LocalConversation>> watchConversations() {
    return (_db.select(_db.localConversations)
          ..orderBy([
            (t) => OrderingTerm(expression: t.isPinned, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.lastActivityAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  @override
  Stream<LocalConversation?> watchConversation(String conversationId) {
    return (_db.select(_db.localConversations)
          ..where((t) => t.id.equals(conversationId)))
        .watchSingleOrNull();
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    final messageQuery = _db.select(_db.localMessages)
      ..where((t) => t.conversationId.equals(conversationId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.localId, mode: OrderingMode.desc),
      ]);

    return messageQuery.watch().switchMap((messages) {
      if (messages.isEmpty) return Stream.value(<ChatMessage>[]);

      final messageIds = messages.map((m) => m.localId).toList();
      final attachmentsQuery = _db.select(_db.localMessageAttachments)
        ..where((t) => t.localMessageId.isIn(messageIds))
        ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);

      return attachmentsQuery.watch().map((attachments) {
        final byMessage = <String, List<LocalMessageAttachment>>{};
        for (final a in attachments) {
          byMessage.putIfAbsent(a.localMessageId, () => []).add(a);
        }
        return messages
            .map((m) => ChatMessage(m, byMessage[m.localId] ?? const []))
            .toList();
      });
    });
  }

  static String _kindForMime(String mime) {
    if (mime.startsWith('image/')) return 'image';
    if (mime.startsWith('video/')) return 'video';
    if (mime.startsWith('audio/')) return 'audio';
    return 'document';
  }

  @override
  Future<void> sendMessage({
    required String conversationId,
    required String text,
    List<String> filePaths = const [],
    String? clientMessageId,
  }) async {
    final cmid = clientMessageId ?? _uuid.v4();

    // Message type follows the first attachment (server enum: text, image,
    // video, audio, document, ...).
    var messageType = 'text';
    if (filePaths.isNotEmpty) {
      messageType = _kindForMime(lookupMimeType(filePaths.first) ?? '');
    }

    // 1. Optimistic message (shown immediately)
    await _db.into(_db.localMessages).insertOnConflictUpdate(
          LocalMessagesCompanion.insert(
            localId: cmid,
            clientMessageId: cmid,
            conversationId: conversationId,
            senderId: _myUserId,
            messageType: messageType,
            textContent: Value(text.isEmpty ? null : text),
            createdAt: DateTime.now(),
            deliveryStatus: filePaths.isEmpty ? 'sending' : 'uploading',
            isOptimistic: const Value(true),
            failureCode: const Value(null),
          ),
        );

    final intentIds = <String>[];

    // 2. Upload each file through an upload intent
    for (var i = 0; i < filePaths.length; i++) {
      final path = filePaths[i];
      final file = File(path);
      if (!await file.exists()) continue;

      final size = await file.length();
      final filename = p.basename(path);
      final mime = lookupMimeType(path) ?? 'application/octet-stream';
      final kind = _kindForMime(mime);
      final localAttachmentId = _uuid.v4();

      await _db.into(_db.localMessageAttachments).insert(
            LocalMessageAttachmentsCompanion.insert(
              localId: localAttachmentId,
              localMessageId: cmid,
              conversationId: conversationId,
              attachmentKind: kind,
              localFilePath: Value(path),
              mimeType: Value(mime),
              originalFilename: Value(filename),
              fileSize: Value(size),
              sortOrder: Value(i + 1),
              uploadStatus: const Value('preparing'),
            ),
          );

      try {
        final intent = await _client.rpc('create_attachment_upload_intent', params: {
          'p_conversation_id': conversationId,
          'p_client_message_id': cmid,
          'p_attachment_kind': kind,
          'p_original_filename': filename,
          'p_declared_mime_type': mime,
          'p_declared_size': size,
        }) as Map<String, dynamic>;

        final intentId = intent['id'] as String;
        final storagePath = intent['storage_path'] as String;
        intentIds.add(intentId);

        await (_db.update(_db.localMessageAttachments)
              ..where((t) => t.localId.equals(localAttachmentId)))
            .write(LocalMessageAttachmentsCompanion(
          uploadIntentId: Value(intentId),
          storagePath: Value(storagePath),
          uploadStatus: const Value('uploading'),
        ));

        final transport = size > 6 * 1024 * 1024
            ? TusUploadTransport(_client)
            : StandardUploadTransport(_client);
        final result = await transport.upload(
          request: UploadRequest(
            bucket: 'chat-media',
            path: storagePath,
            file: file,
            mimeType: mime,
          ),
        );
        if (!result.isSuccess) throw Exception('Upload failed: ${result.error}');

        await _client.rpc('mark_attachment_upload_complete', params: {'p_intent_id': intentId});
        await (_db.update(_db.localMessageAttachments)
              ..where((t) => t.localId.equals(localAttachmentId)))
            .write(const LocalMessageAttachmentsCompanion(
          uploadStatus: Value('uploaded'),
          uploadProgress: Value(1.0),
        ));
      } catch (e, st) {
        appLogger.error('Failed uploading attachment', e, st);
        await (_db.update(_db.localMessageAttachments)
              ..where((t) => t.localId.equals(localAttachmentId)))
            .write(const LocalMessageAttachmentsCompanion(
          uploadStatus: Value('failed'),
          failureCode: Value('upload_error'),
        ));
        await _markFailed(cmid, 'attachment_upload_error');
        return;
      }
    }

    // 3. Finalize the message on the server
    try {
      final row = await _client.rpc('send_message', params: {
        'p_conversation_id': conversationId,
        'p_client_message_id': cmid,
        'p_message_type': messageType,
        'p_text_content': text.isEmpty ? null : text,
        'p_metadata': <String, dynamic>{},
        'p_attachment_intent_ids': intentIds.isEmpty ? null : intentIds,
      }) as Map<String, dynamic>;

      await _store.upsertMessages([row]);
      if (intentIds.isNotEmpty) await fetchAttachments([row['id'] as String]);
    } catch (e, st) {
      appLogger.error('Failed to finalize send_message', e, st);
      await _markFailed(cmid, 'rpc_error');
    }
  }

  Future<void> _markFailed(String localId, String code) {
    return (_db.update(_db.localMessages)..where((t) => t.localId.equals(localId)))
        .write(LocalMessagesCompanion(
      deliveryStatus: const Value('failed'),
      failureCode: Value(code),
    ));
  }

  @override
  Future<void> retryMessage(String localMessageId) async {
    final msg = await (_db.select(_db.localMessages)
          ..where((t) => t.localId.equals(localMessageId)))
        .getSingleOrNull();
    if (msg == null || !msg.isOptimistic) return;

    final attachments = await (_db.select(_db.localMessageAttachments)
          ..where((t) => t.localMessageId.equals(localMessageId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
    final paths = attachments
        .map((a) => a.localFilePath)
        .whereType<String>()
        .toList();

    // Start over with the same client_message_id: send_message is idempotent
    // on it, so a send that actually reached the server is not duplicated.
    await (_db.delete(_db.localMessageAttachments)
          ..where((t) => t.localMessageId.equals(localMessageId)))
        .go();
    await sendMessage(
      conversationId: msg.conversationId,
      text: msg.textContent ?? '',
      filePaths: paths,
      clientMessageId: msg.clientMessageId,
    );
  }

  Future<List<Map<String, dynamic>>> _fetchPage(String conversationId, DateTime? before) async {
    final response = await _client.rpc('get_messages', params: {
      'p_conversation_id': conversationId,
      'p_cursor': before?.toUtc().toIso8601String(),
      'p_limit': _pageSize,
    });
    final rows = (response as List).cast<Map<String, dynamic>>();
    await _store.upsertMessages(rows);
    await fetchAttachments([
      for (final r in rows)
        if (r['message_type'] != 'text') r['id'] as String,
    ]);
    return rows;
  }

  @override
  Future<void> syncLatestMessages(String conversationId) async {
    try {
      await _fetchPage(conversationId, null);
    } catch (e, st) {
      appLogger.error('Failed to sync latest messages', e, st);
    }
  }

  @override
  Future<bool> loadOlderMessages(String conversationId) async {
    final oldest = await (_db.select(_db.localMessages)
          ..where((t) => t.conversationId.equals(conversationId) & t.isOptimistic.equals(false))
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    try {
      final rows = await _fetchPage(conversationId, oldest?.createdAt);
      return rows.length >= _pageSize;
    } catch (e, st) {
      appLogger.error('Failed to load older messages', e, st);
      return false;
    }
  }

  @override
  Future<void> fetchAttachments(List<String> messageIds) async {
    if (messageIds.isEmpty) return;
    try {
      final rows = await _client
          .from('message_attachments')
          .select()
          .inFilter('message_id', messageIds);
      await _store.upsertAttachments(rows.cast<Map<String, dynamic>>());
    } catch (e, st) {
      appLogger.error('Failed to fetch attachments', e, st);
    }
  }

  @override
  Future<void> markConversationRead(String conversationId) async {
    try {
      await _client.rpc('mark_conversation_read', params: {'p_conversation_id': conversationId});
      await (_db.update(_db.localConversations)..where((t) => t.id.equals(conversationId)))
          .write(const LocalConversationsCompanion(unreadCount: Value(0)));
    } catch (e, st) {
      appLogger.error('Failed to mark conversation read', e, st);
    }
  }
}
