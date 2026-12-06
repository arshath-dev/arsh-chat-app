import '../../../../core/storage/app_database.dart';

class ChatMessage {
  final LocalMessage message;
  final List<LocalMessageAttachment> attachments;
  ChatMessage(this.message, this.attachments);
}

abstract class ChatRepository {
  Stream<List<LocalConversation>> watchConversations();
  Stream<List<ChatMessage>> watchMessages(String conversationId);
  
  Future<void> sendMessage({
    required String conversationId,
    required String text,
    String messageType = 'text',
    List<String> filePaths = const [],
  });
  
  Future<void> retryMessage(String localMessageId);
  
  Future<void> loadOlderMessages(String conversationId);
}
