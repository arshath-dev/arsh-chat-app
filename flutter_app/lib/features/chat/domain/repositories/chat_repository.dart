import '../../../../core/storage/app_database.dart';

class ChatMessage {
  final LocalMessage message;
  final List<LocalMessageAttachment> attachments;
  ChatMessage(this.message, this.attachments);
}

abstract class ChatRepository {
  Stream<List<LocalConversation>> watchConversations();
  Stream<LocalConversation?> watchConversation(String conversationId);
  Stream<List<ChatMessage>> watchMessages(String conversationId);

  Future<void> sendMessage({
    required String conversationId,
    required String text,
    List<String> filePaths = const [],
    String? clientMessageId,
  });

  Future<void> retryMessage(String localMessageId);

  /// Fetches the newest page from the server (called when a chat opens).
  Future<void> syncLatestMessages(String conversationId);

  /// Fetches the page before the oldest message we have.
  /// Returns false when there is nothing older, null when the request failed.
  Future<bool?> loadOlderMessages(String conversationId);

  /// Pulls attachment rows for the given server message ids.
  Future<void> fetchAttachments(List<String> messageIds);

  Future<void> markConversationRead(String conversationId);
}
