import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

class LocalConversations extends Table {
  TextColumn get id => text()(); // UUID as string
  TextColumn get conversationType => text()(); // 'direct', 'group'
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  TextColumn get lastMessageId => text().nullable()();
  TextColumn get lastMessagePreview => text().nullable()();
  DateTimeColumn get lastActivityAt => dateTime().nullable()();
  IntColumn get unreadCount => integer().withDefault(const Constant(0))();
  BoolColumn get isMuted => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  TextColumn get membershipStatus => text().nullable()(); // 'active', 'pending', etc.
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();
  IntColumn get realtimeEpoch => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalMessages extends Table {
  TextColumn get localId => text()(); // Generated locally if optimistic, or matches server_id
  TextColumn get serverId => text().nullable()(); // UUID from server
  TextColumn get clientMessageId => text()(); // Must be unique per user
  TextColumn get conversationId => text()();
  TextColumn get senderId => text()();
  TextColumn get messageType => text()();
  TextColumn get textContent => text().nullable()();
  TextColumn get metadata => text().withDefault(const Constant('{}'))(); // JSON string
  TextColumn get replyToMessageId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();
  TextColumn get deliveryStatus => text()(); // 'pending', 'sending', 'sent', 'delivered', 'read', 'failed'
  BoolColumn get isOptimistic => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedForEveryoneAt => dateTime().nullable()();
  DateTimeColumn get editedAt => dateTime().nullable()();
  IntColumn get editCount => integer().withDefault(const Constant(0))();
  TextColumn get failureCode => text().nullable()();

  @override
  Set<Column> get primaryKey => {localId};
}

class LocalMembers extends Table {
  TextColumn get userId => text()();
  TextColumn get conversationId => text()();
  TextColumn get role => text().nullable()();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  
  @override
  Set<Column> get primaryKey => {userId, conversationId};
}

class LocalSyncState extends Table {
  TextColumn get userId => text()();
  TextColumn get entityType => text()(); // e.g. 'conversations', 'messages:chatId'
  TextColumn get syncCursor => text().nullable()();
  DateTimeColumn get lastSuccessfulSyncAt => dateTime().nullable()();
  TextColumn get syncStatus => text().nullable()(); // 'idle', 'syncing', 'error'
  
  @override
  Set<Column> get primaryKey => {userId, entityType};
}

class LocalProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get username => text().nullable()();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  TextColumn get bio => text().nullable()();
  
  @override
  Set<Column> get primaryKey => {id};
}

class LocalConnectionRequests extends Table {
  TextColumn get id => text()();
  TextColumn get requesterId => text()();
  TextColumn get recipientId => text()();
  TextColumn get direction => text()(); // 'incoming' or 'outgoing'
  TextColumn get status => text()(); // 'pending', 'accepted', 'rejected', 'cancelled'
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get respondedAt => dateTime().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalConnections extends Table {
  TextColumn get connectionId => text()();
  TextColumn get otherUserId => text()();
  DateTimeColumn get acceptedAt => dateTime()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {connectionId};
}

class LocalBlockedUsers extends Table {
  TextColumn get blockedUserId => text()();
  DateTimeColumn get blockedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {blockedUserId};
}

class LocalContactMatches extends Table {
  TextColumn get matchedUserId => text()();
  TextColumn get optionalLocalContactLabel => text().nullable()();
  DateTimeColumn get matchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {matchedUserId};
}

class LocalHypes extends Table {
  TextColumn get id => text()();
  TextColumn get senderId => text()();
  TextColumn get recipientId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get seenAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalSocialSyncState extends Table {
  TextColumn get userId => text()();
  TextColumn get syncCursor => text().nullable()();
  DateTimeColumn get lastSuccessfulSyncAt => dateTime().nullable()();
  TextColumn get syncStatus => text().nullable()();
  
  @override
  Set<Column> get primaryKey => {userId};
}

class LocalMessageAttachments extends Table {
  TextColumn get localId => text()(); // uuid
  TextColumn get serverId => text().nullable()();
  TextColumn get uploadIntentId => text().nullable()();
  TextColumn get localMessageId => text()();
  TextColumn get serverMessageId => text().nullable()();
  TextColumn get conversationId => text()();
  TextColumn get attachmentKind => text()(); // 'image', 'video', 'document'
  TextColumn get storageBucket => text().withDefault(const Constant('chat-media'))();
  TextColumn get storagePath => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get localFilePath => text().nullable()();
  TextColumn get localThumbnailPath => text().nullable()();
  TextColumn get mimeType => text().nullable()();
  TextColumn get originalFilename => text().nullable()();
  IntColumn get fileSize => integer().nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get uploadStatus => text().nullable()(); // 'preparing', 'uploading', 'finalizing', 'sent', 'failed', 'cancelled'
  RealColumn get uploadProgress => real().withDefault(const Constant(0.0))();
  TextColumn get downloadStatus => text().nullable()();
  TextColumn get failureCode => text().nullable()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {localId};
}

class LocalGroupPermissions extends Table {
  TextColumn get conversationId => text()();
  BoolColumn get membersCanSendMessages => boolean().withDefault(const Constant(true))();
  BoolColumn get membersCanSendMedia => boolean().withDefault(const Constant(true))();
  BoolColumn get membersCanAddMembers => boolean().withDefault(const Constant(false))();
  BoolColumn get membersCanEditGroupInfo => boolean().withDefault(const Constant(false))();
  BoolColumn get membersCanCreateInvites => boolean().withDefault(const Constant(false))();
  BoolColumn get joinApprovalRequired => boolean().withDefault(const Constant(false))();
  BoolColumn get moderatorsCanRemoveMessages => boolean().withDefault(const Constant(true))();
  BoolColumn get moderatorsCanPinMessages => boolean().withDefault(const Constant(true))();
  BoolColumn get moderatorsCanApproveRequests => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {conversationId};
}

class LocalGroupInviteLinks extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId => text()();
  TextColumn get tokenHash => text()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  IntColumn get currentUses => integer().withDefault(const Constant(0))();
  IntColumn get maximumUses => integer().nullable()();
  BoolColumn get isRevoked => boolean().withDefault(const Constant(false))();
  BoolColumn get requiresApproval => boolean().withDefault(const Constant(false))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalGroupJoinRequests extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId => text()();
  TextColumn get userId => text()();
  TextColumn get status => text()(); // pending, approved, rejected, cancelled
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalMessageMentions extends Table {
  TextColumn get messageId => text()();
  TextColumn get mentionedUserId => text()();

  @override
  Set<Column> get primaryKey => {messageId, mentionedUserId};
}

class LocalPinnedMessages extends Table {
  TextColumn get conversationId => text()();
  TextColumn get messageId => text()();
  TextColumn get pinnedBy => text()();
  DateTimeColumn get pinnedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {conversationId, messageId};
}

class LocalMessageReactions extends Table {
  TextColumn get messageId => text()();
  TextColumn get userId => text()();
  TextColumn get reaction => text()();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {messageId, userId};
}

@DriftDatabase(tables: [
  LocalConversations, 
  LocalMessages, 
  LocalMembers, 
  LocalSyncState,
  LocalProfiles,
  LocalConnectionRequests,
  LocalConnections,
  LocalBlockedUsers,
  LocalContactMatches,
  LocalHypes,
  LocalSocialSyncState,
  LocalMessageAttachments,
  LocalGroupPermissions,
  LocalGroupInviteLinks,
  LocalGroupJoinRequests,
  LocalMessageMentions,
  LocalPinnedMessages,
  LocalMessageReactions,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  // Static method to get the database for a specific user
  static AppDatabase forUser(String userId) {
    return AppDatabase(_openConnection(userId));
  }
}

LazyDatabase _openConnection(String userId) {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'chat_db_$userId.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
