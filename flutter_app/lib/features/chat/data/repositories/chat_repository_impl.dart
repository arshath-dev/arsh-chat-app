import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:rxdart/rxdart.dart';
import '../../../../core/storage/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/upload_transport.dart';

class ChatRepositoryImpl implements ChatRepository {
  final SupabaseClient _client;
  final AppDatabase _db;
  final _uuid = const Uuid();

  ChatRepositoryImpl(this._client, this._db);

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
  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    final messageQuery = _db.select(_db.localMessages)
      ..where((t) => t.conversationId.equals(conversationId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.localId, mode: OrderingMode.desc),
      ]);

    return messageQuery.watch().switchMap((messages) {
      if (messages.isEmpty) return Stream.value([]);
      
      final messageIds = messages.map((m) => m.localId).toList();
      
      final attachmentsQuery = _db.select(_db.localMessageAttachments)
        ..where((t) => t.localMessageId.isIn(messageIds))
        ..orderBy([(t) => OrderingTerm(expression: t.sortOrder, mode: OrderingMode.asc)]);
        
      return attachmentsQuery.watch().map((attachments) {
        final attachmentsByMessage = <String, List<LocalMessageAttachment>>{};
        for (var a in attachments) {
          attachmentsByMessage.putIfAbsent(a.localMessageId, () => []).add(a);
        }
        return messages.map((m) => ChatMessage(m, attachmentsByMessage[m.localId] ?? [])).toList();
      });
    });
  }

  @override
  Future<void> sendMessage({
    required String conversationId,
    required String text,
    String messageType = 'text',
    List<String> filePaths = const [],
  }) async {
    final clientMessageId = _uuid.v4();
    final currentUserId = _client.auth.currentUser!.id;

    // 1. Optimistic Message
    final optimisticMsg = LocalMessagesCompanion.insert(
      localId: clientMessageId,
      clientMessageId: clientMessageId,
      conversationId: conversationId,
      senderId: currentUserId,
      messageType: messageType,
      textContent: Value(text),
      createdAt: DateTime.now(),
      deliveryStatus: filePaths.isEmpty ? 'sending' : 'uploading',
      isOptimistic: const Value(true),
    );
    await _db.into(_db.localMessages).insert(optimisticMsg);

    List<String> intentIds = [];
    
    // 2. Process Files
    for (var path in filePaths) {
      final file = File(path);
      if (!await file.exists()) continue;
      
      final size = await file.length();
      final filename = p.basename(path);
      final mime = lookupMimeType(path) ?? 'application/octet-stream';
      String kind = 'document';
      if (mime.startsWith('image/')) kind = 'image';
      else if (mime.startsWith('video/')) kind = 'video';
      else if (mime.startsWith('audio/')) kind = 'audio';

      final localAttachmentId = _uuid.v4();

      // Optimistic Attachment
      await _db.into(_db.localMessageAttachments).insert(
        LocalMessageAttachmentsCompanion.insert(
          localId: localAttachmentId,
          localMessageId: clientMessageId,
          conversationId: conversationId,
          attachmentKind: kind,
          localFilePath: Value(path),
          mimeType: Value(mime),
          originalFilename: Value(filename),
          fileSize: Value(size),
          uploadStatus: const Value('preparing'),
        )
      );

      try {
        // Create Intent
        final intentResponse = await _client.rpc('create_attachment_upload_intent', params: {
          'p_conversation_id': conversationId,
          'p_client_message_id': clientMessageId,
          'p_attachment_kind': kind,
          'p_original_filename': filename,
          'p_declared_mime_type': mime,
          'p_declared_size': size,
        });
        
        final intentId = intentResponse['id'] as String;
        final storagePath = intentResponse['storage_path'] as String;
        intentIds.add(intentId);

        // Update local to uploading
        await (_db.update(_db.localMessageAttachments)..where((t) => t.localId.equals(localAttachmentId))).write(
          LocalMessageAttachmentsCompanion(
            uploadIntentId: Value(intentId),
            storagePath: Value(storagePath),
            uploadStatus: const Value('uploading'),
          )
        );

        // Upload to Storage
        final transport = size > 6 * 1024 * 1024 
            ? TusUploadTransport(_client) 
            : StandardUploadTransport(_client);

        final uploadResult = await transport.upload(
          request: UploadRequest(
            bucket: 'chat-media', 
            path: storagePath, 
            file: file, 
            mimeType: mime
          )
        );

        if (!uploadResult.isSuccess) {
          throw Exception("Upload failed: ${uploadResult.error}");
        }

        // Mark complete
        await _client.rpc('mark_attachment_upload_complete', params: {
          'p_intent_id': intentId
        });

      } catch (e, st) {
        appLogger.error('Failed uploading attachment $path', e, st);
        // Mark failed
        await (_db.update(_db.localMessageAttachments)..where((t) => t.localId.equals(localAttachmentId))).write(
          const LocalMessageAttachmentsCompanion(
            uploadStatus: Value('failed'),
            failureCode: Value('upload_error'),
          )
        );
        // Mark msg failed
        await (_db.update(_db.localMessages)..where((t) => t.localId.equals(clientMessageId))).write(
          const LocalMessagesCompanion(
            deliveryStatus: Value('failed'),
            failureCode: Value('attachment_upload_error'),
          )
        );
        return; // Abort send_message
      }
    }

    // 3. Finalize Message
    try {
      final response = await _client.rpc('send_message', params: {
        'p_conversation_id': conversationId,
        'p_client_message_id': clientMessageId,
        'p_message_type': messageType,
        'p_text_content': text,
        'p_metadata': '{}',
        'p_attachment_intent_ids': intentIds.isEmpty ? null : intentIds,
      });

      if (response != null) {
        await _db.into(_db.localMessages).insert(
          LocalMessagesCompanion.insert(
            localId: response['id'] as String,
            serverId: Value(response['id'] as String),
            clientMessageId: response['client_message_id'] as String,
            conversationId: response['conversation_id'] as String,
            senderId: response['sender_id'] as String,
            messageType: response['message_type'] as String,
            textContent: Value(response['text_content'] as String?),
            createdAt: DateTime.parse(response['created_at']),
            deliveryStatus: 'sent',
            isOptimistic: const Value(false),
          ),
          mode: InsertMode.insertOrReplace,
        );
        
        if (clientMessageId != response['id']) {
           await (_db.delete(_db.localMessages)..where((t) => t.localId.equals(clientMessageId))).go();
        }
      }
    } catch (e, st) {
      appLogger.error('Failed to finalize send_message', e, st);
      await (_db.update(_db.localMessages)..where((t) => t.localId.equals(clientMessageId))).write(
        const LocalMessagesCompanion(
          deliveryStatus: Value('failed'),
          failureCode: Value('rpc_error'),
        ),
      );
    }
  }

  @override
  Future<void> retryMessage(String localMessageId) async {
    // Retry logic needs to handle resuming uploads for intents that failed, etc.
    // For simplicity, we can just reset and retry send_message if attachments were already uploaded,
    // or re-trigger the whole process.
    // Full robust retry is complex (must check intent status via RPC).
  }

  @override
  Future<void> loadOlderMessages(String conversationId) async {
    final oldestMsg = await (_db.select(_db.localMessages)
      ..where((t) => t.conversationId.equals(conversationId) & t.isOptimistic.equals(false))
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc)])
      ..limit(1))
    .getSingleOrNull();

    String? cursorStr;
    if (oldestMsg != null) {
      cursorStr = oldestMsg.createdAt.toIso8601String();
    }

    try {
      final response = await _client.rpc('get_messages', params: {
        'p_conversation_id': conversationId,
        'p_cursor': cursorStr,
        'p_limit': 50,
      });

      if (response != null) {
        final messages = (response as List).map((row) => LocalMessagesCompanion.insert(
          localId: row['id'] as String,
          serverId: Value(row['id'] as String),
          clientMessageId: row['client_message_id'] as String,
          conversationId: row['conversation_id'] as String,
          senderId: row['sender_id'] as String,
          messageType: row['message_type'] as String,
          textContent: Value(row['text_content'] as String?),
          createdAt: DateTime.parse(row['created_at']),
          deliveryStatus: 'delivered',
          isOptimistic: const Value(false),
        )).toList();

        await _db.batch((batch) {
          batch.insertAll(
            _db.localMessages, 
            messages, 
            mode: InsertMode.insertOrReplace
          );
        });
      }
    } catch (e, st) {
      appLogger.error('Failed to load older messages', e, st);
    }
  }
}
