// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalConversationsTable extends LocalConversations
    with TableInfo<$LocalConversationsTable, LocalConversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationTypeMeta = const VerificationMeta(
    'conversationType',
  );
  @override
  late final GeneratedColumn<String> conversationType = GeneratedColumn<String>(
    'conversation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastMessageIdMeta = const VerificationMeta(
    'lastMessageId',
  );
  @override
  late final GeneratedColumn<String> lastMessageId = GeneratedColumn<String>(
    'last_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastMessagePreviewMeta =
      const VerificationMeta('lastMessagePreview');
  @override
  late final GeneratedColumn<String> lastMessagePreview =
      GeneratedColumn<String>(
        'last_message_preview',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastActivityAtMeta = const VerificationMeta(
    'lastActivityAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastActivityAt =
      GeneratedColumn<DateTime>(
        'last_activity_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _unreadCountMeta = const VerificationMeta(
    'unreadCount',
  );
  @override
  late final GeneratedColumn<int> unreadCount = GeneratedColumn<int>(
    'unread_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isMutedMeta = const VerificationMeta(
    'isMuted',
  );
  @override
  late final GeneratedColumn<bool> isMuted = GeneratedColumn<bool>(
    'is_muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _membershipStatusMeta = const VerificationMeta(
    'membershipStatus',
  );
  @override
  late final GeneratedColumn<String> membershipStatus = GeneratedColumn<String>(
    'membership_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _realtimeEpochMeta = const VerificationMeta(
    'realtimeEpoch',
  );
  @override
  late final GeneratedColumn<int> realtimeEpoch = GeneratedColumn<int>(
    'realtime_epoch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationType,
    displayName,
    avatarPath,
    lastMessageId,
    lastMessagePreview,
    lastActivityAt,
    unreadCount,
    isMuted,
    isArchived,
    isPinned,
    membershipStatus,
    serverUpdatedAt,
    realtimeEpoch,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalConversation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_type')) {
      context.handle(
        _conversationTypeMeta,
        conversationType.isAcceptableOrUnknown(
          data['conversation_type']!,
          _conversationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationTypeMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('last_message_id')) {
      context.handle(
        _lastMessageIdMeta,
        lastMessageId.isAcceptableOrUnknown(
          data['last_message_id']!,
          _lastMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('last_message_preview')) {
      context.handle(
        _lastMessagePreviewMeta,
        lastMessagePreview.isAcceptableOrUnknown(
          data['last_message_preview']!,
          _lastMessagePreviewMeta,
        ),
      );
    }
    if (data.containsKey('last_activity_at')) {
      context.handle(
        _lastActivityAtMeta,
        lastActivityAt.isAcceptableOrUnknown(
          data['last_activity_at']!,
          _lastActivityAtMeta,
        ),
      );
    }
    if (data.containsKey('unread_count')) {
      context.handle(
        _unreadCountMeta,
        unreadCount.isAcceptableOrUnknown(
          data['unread_count']!,
          _unreadCountMeta,
        ),
      );
    }
    if (data.containsKey('is_muted')) {
      context.handle(
        _isMutedMeta,
        isMuted.isAcceptableOrUnknown(data['is_muted']!, _isMutedMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('membership_status')) {
      context.handle(
        _membershipStatusMeta,
        membershipStatus.isAcceptableOrUnknown(
          data['membership_status']!,
          _membershipStatusMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('realtime_epoch')) {
      context.handle(
        _realtimeEpochMeta,
        realtimeEpoch.isAcceptableOrUnknown(
          data['realtime_epoch']!,
          _realtimeEpochMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalConversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalConversation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_type'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      lastMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_message_id'],
      ),
      lastMessagePreview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_message_preview'],
      ),
      lastActivityAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_activity_at'],
      ),
      unreadCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unread_count'],
      )!,
      isMuted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_muted'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      membershipStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_status'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      realtimeEpoch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}realtime_epoch'],
      )!,
    );
  }

  @override
  $LocalConversationsTable createAlias(String alias) {
    return $LocalConversationsTable(attachedDatabase, alias);
  }
}

class LocalConversation extends DataClass
    implements Insertable<LocalConversation> {
  final String id;
  final String conversationType;
  final String? displayName;
  final String? avatarPath;
  final String? lastMessageId;
  final String? lastMessagePreview;
  final DateTime? lastActivityAt;
  final int unreadCount;
  final bool isMuted;
  final bool isArchived;
  final bool isPinned;
  final String? membershipStatus;
  final DateTime? serverUpdatedAt;
  final int realtimeEpoch;
  const LocalConversation({
    required this.id,
    required this.conversationType,
    this.displayName,
    this.avatarPath,
    this.lastMessageId,
    this.lastMessagePreview,
    this.lastActivityAt,
    required this.unreadCount,
    required this.isMuted,
    required this.isArchived,
    required this.isPinned,
    this.membershipStatus,
    this.serverUpdatedAt,
    required this.realtimeEpoch,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_type'] = Variable<String>(conversationType);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    if (!nullToAbsent || lastMessageId != null) {
      map['last_message_id'] = Variable<String>(lastMessageId);
    }
    if (!nullToAbsent || lastMessagePreview != null) {
      map['last_message_preview'] = Variable<String>(lastMessagePreview);
    }
    if (!nullToAbsent || lastActivityAt != null) {
      map['last_activity_at'] = Variable<DateTime>(lastActivityAt);
    }
    map['unread_count'] = Variable<int>(unreadCount);
    map['is_muted'] = Variable<bool>(isMuted);
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_pinned'] = Variable<bool>(isPinned);
    if (!nullToAbsent || membershipStatus != null) {
      map['membership_status'] = Variable<String>(membershipStatus);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['realtime_epoch'] = Variable<int>(realtimeEpoch);
    return map;
  }

  LocalConversationsCompanion toCompanion(bool nullToAbsent) {
    return LocalConversationsCompanion(
      id: Value(id),
      conversationType: Value(conversationType),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      lastMessageId: lastMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageId),
      lastMessagePreview: lastMessagePreview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessagePreview),
      lastActivityAt: lastActivityAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActivityAt),
      unreadCount: Value(unreadCount),
      isMuted: Value(isMuted),
      isArchived: Value(isArchived),
      isPinned: Value(isPinned),
      membershipStatus: membershipStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(membershipStatus),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      realtimeEpoch: Value(realtimeEpoch),
    );
  }

  factory LocalConversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalConversation(
      id: serializer.fromJson<String>(json['id']),
      conversationType: serializer.fromJson<String>(json['conversationType']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      lastMessageId: serializer.fromJson<String?>(json['lastMessageId']),
      lastMessagePreview: serializer.fromJson<String?>(
        json['lastMessagePreview'],
      ),
      lastActivityAt: serializer.fromJson<DateTime?>(json['lastActivityAt']),
      unreadCount: serializer.fromJson<int>(json['unreadCount']),
      isMuted: serializer.fromJson<bool>(json['isMuted']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      membershipStatus: serializer.fromJson<String?>(json['membershipStatus']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      realtimeEpoch: serializer.fromJson<int>(json['realtimeEpoch']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationType': serializer.toJson<String>(conversationType),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'lastMessageId': serializer.toJson<String?>(lastMessageId),
      'lastMessagePreview': serializer.toJson<String?>(lastMessagePreview),
      'lastActivityAt': serializer.toJson<DateTime?>(lastActivityAt),
      'unreadCount': serializer.toJson<int>(unreadCount),
      'isMuted': serializer.toJson<bool>(isMuted),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isPinned': serializer.toJson<bool>(isPinned),
      'membershipStatus': serializer.toJson<String?>(membershipStatus),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'realtimeEpoch': serializer.toJson<int>(realtimeEpoch),
    };
  }

  LocalConversation copyWith({
    String? id,
    String? conversationType,
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    Value<String?> lastMessageId = const Value.absent(),
    Value<String?> lastMessagePreview = const Value.absent(),
    Value<DateTime?> lastActivityAt = const Value.absent(),
    int? unreadCount,
    bool? isMuted,
    bool? isArchived,
    bool? isPinned,
    Value<String?> membershipStatus = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    int? realtimeEpoch,
  }) => LocalConversation(
    id: id ?? this.id,
    conversationType: conversationType ?? this.conversationType,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    lastMessageId: lastMessageId.present
        ? lastMessageId.value
        : this.lastMessageId,
    lastMessagePreview: lastMessagePreview.present
        ? lastMessagePreview.value
        : this.lastMessagePreview,
    lastActivityAt: lastActivityAt.present
        ? lastActivityAt.value
        : this.lastActivityAt,
    unreadCount: unreadCount ?? this.unreadCount,
    isMuted: isMuted ?? this.isMuted,
    isArchived: isArchived ?? this.isArchived,
    isPinned: isPinned ?? this.isPinned,
    membershipStatus: membershipStatus.present
        ? membershipStatus.value
        : this.membershipStatus,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    realtimeEpoch: realtimeEpoch ?? this.realtimeEpoch,
  );
  LocalConversation copyWithCompanion(LocalConversationsCompanion data) {
    return LocalConversation(
      id: data.id.present ? data.id.value : this.id,
      conversationType: data.conversationType.present
          ? data.conversationType.value
          : this.conversationType,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      lastMessageId: data.lastMessageId.present
          ? data.lastMessageId.value
          : this.lastMessageId,
      lastMessagePreview: data.lastMessagePreview.present
          ? data.lastMessagePreview.value
          : this.lastMessagePreview,
      lastActivityAt: data.lastActivityAt.present
          ? data.lastActivityAt.value
          : this.lastActivityAt,
      unreadCount: data.unreadCount.present
          ? data.unreadCount.value
          : this.unreadCount,
      isMuted: data.isMuted.present ? data.isMuted.value : this.isMuted,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      membershipStatus: data.membershipStatus.present
          ? data.membershipStatus.value
          : this.membershipStatus,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      realtimeEpoch: data.realtimeEpoch.present
          ? data.realtimeEpoch.value
          : this.realtimeEpoch,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalConversation(')
          ..write('id: $id, ')
          ..write('conversationType: $conversationType, ')
          ..write('displayName: $displayName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('lastMessageId: $lastMessageId, ')
          ..write('lastMessagePreview: $lastMessagePreview, ')
          ..write('lastActivityAt: $lastActivityAt, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('isMuted: $isMuted, ')
          ..write('isArchived: $isArchived, ')
          ..write('isPinned: $isPinned, ')
          ..write('membershipStatus: $membershipStatus, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('realtimeEpoch: $realtimeEpoch')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationType,
    displayName,
    avatarPath,
    lastMessageId,
    lastMessagePreview,
    lastActivityAt,
    unreadCount,
    isMuted,
    isArchived,
    isPinned,
    membershipStatus,
    serverUpdatedAt,
    realtimeEpoch,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalConversation &&
          other.id == this.id &&
          other.conversationType == this.conversationType &&
          other.displayName == this.displayName &&
          other.avatarPath == this.avatarPath &&
          other.lastMessageId == this.lastMessageId &&
          other.lastMessagePreview == this.lastMessagePreview &&
          other.lastActivityAt == this.lastActivityAt &&
          other.unreadCount == this.unreadCount &&
          other.isMuted == this.isMuted &&
          other.isArchived == this.isArchived &&
          other.isPinned == this.isPinned &&
          other.membershipStatus == this.membershipStatus &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.realtimeEpoch == this.realtimeEpoch);
}

class LocalConversationsCompanion extends UpdateCompanion<LocalConversation> {
  final Value<String> id;
  final Value<String> conversationType;
  final Value<String?> displayName;
  final Value<String?> avatarPath;
  final Value<String?> lastMessageId;
  final Value<String?> lastMessagePreview;
  final Value<DateTime?> lastActivityAt;
  final Value<int> unreadCount;
  final Value<bool> isMuted;
  final Value<bool> isArchived;
  final Value<bool> isPinned;
  final Value<String?> membershipStatus;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> realtimeEpoch;
  final Value<int> rowid;
  const LocalConversationsCompanion({
    this.id = const Value.absent(),
    this.conversationType = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.lastMessageId = const Value.absent(),
    this.lastMessagePreview = const Value.absent(),
    this.lastActivityAt = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.membershipStatus = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.realtimeEpoch = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalConversationsCompanion.insert({
    required String id,
    required String conversationType,
    this.displayName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.lastMessageId = const Value.absent(),
    this.lastMessagePreview = const Value.absent(),
    this.lastActivityAt = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.membershipStatus = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.realtimeEpoch = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationType = Value(conversationType);
  static Insertable<LocalConversation> custom({
    Expression<String>? id,
    Expression<String>? conversationType,
    Expression<String>? displayName,
    Expression<String>? avatarPath,
    Expression<String>? lastMessageId,
    Expression<String>? lastMessagePreview,
    Expression<DateTime>? lastActivityAt,
    Expression<int>? unreadCount,
    Expression<bool>? isMuted,
    Expression<bool>? isArchived,
    Expression<bool>? isPinned,
    Expression<String>? membershipStatus,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? realtimeEpoch,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationType != null) 'conversation_type': conversationType,
      if (displayName != null) 'display_name': displayName,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (lastMessageId != null) 'last_message_id': lastMessageId,
      if (lastMessagePreview != null)
        'last_message_preview': lastMessagePreview,
      if (lastActivityAt != null) 'last_activity_at': lastActivityAt,
      if (unreadCount != null) 'unread_count': unreadCount,
      if (isMuted != null) 'is_muted': isMuted,
      if (isArchived != null) 'is_archived': isArchived,
      if (isPinned != null) 'is_pinned': isPinned,
      if (membershipStatus != null) 'membership_status': membershipStatus,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (realtimeEpoch != null) 'realtime_epoch': realtimeEpoch,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationType,
    Value<String?>? displayName,
    Value<String?>? avatarPath,
    Value<String?>? lastMessageId,
    Value<String?>? lastMessagePreview,
    Value<DateTime?>? lastActivityAt,
    Value<int>? unreadCount,
    Value<bool>? isMuted,
    Value<bool>? isArchived,
    Value<bool>? isPinned,
    Value<String?>? membershipStatus,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? realtimeEpoch,
    Value<int>? rowid,
  }) {
    return LocalConversationsCompanion(
      id: id ?? this.id,
      conversationType: conversationType ?? this.conversationType,
      displayName: displayName ?? this.displayName,
      avatarPath: avatarPath ?? this.avatarPath,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isMuted: isMuted ?? this.isMuted,
      isArchived: isArchived ?? this.isArchived,
      isPinned: isPinned ?? this.isPinned,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      realtimeEpoch: realtimeEpoch ?? this.realtimeEpoch,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationType.present) {
      map['conversation_type'] = Variable<String>(conversationType.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (lastMessageId.present) {
      map['last_message_id'] = Variable<String>(lastMessageId.value);
    }
    if (lastMessagePreview.present) {
      map['last_message_preview'] = Variable<String>(lastMessagePreview.value);
    }
    if (lastActivityAt.present) {
      map['last_activity_at'] = Variable<DateTime>(lastActivityAt.value);
    }
    if (unreadCount.present) {
      map['unread_count'] = Variable<int>(unreadCount.value);
    }
    if (isMuted.present) {
      map['is_muted'] = Variable<bool>(isMuted.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (membershipStatus.present) {
      map['membership_status'] = Variable<String>(membershipStatus.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (realtimeEpoch.present) {
      map['realtime_epoch'] = Variable<int>(realtimeEpoch.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalConversationsCompanion(')
          ..write('id: $id, ')
          ..write('conversationType: $conversationType, ')
          ..write('displayName: $displayName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('lastMessageId: $lastMessageId, ')
          ..write('lastMessagePreview: $lastMessagePreview, ')
          ..write('lastActivityAt: $lastActivityAt, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('isMuted: $isMuted, ')
          ..write('isArchived: $isArchived, ')
          ..write('isPinned: $isPinned, ')
          ..write('membershipStatus: $membershipStatus, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('realtimeEpoch: $realtimeEpoch, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMessagesTable extends LocalMessages
    with TableInfo<$LocalMessagesTable, LocalMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientMessageIdMeta = const VerificationMeta(
    'clientMessageId',
  );
  @override
  late final GeneratedColumn<String> clientMessageId = GeneratedColumn<String>(
    'client_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageTypeMeta = const VerificationMeta(
    'messageType',
  );
  @override
  late final GeneratedColumn<String> messageType = GeneratedColumn<String>(
    'message_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textContentMeta = const VerificationMeta(
    'textContent',
  );
  @override
  late final GeneratedColumn<String> textContent = GeneratedColumn<String>(
    'text_content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataMeta = const VerificationMeta(
    'metadata',
  );
  @override
  late final GeneratedColumn<String> metadata = GeneratedColumn<String>(
    'metadata',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _replyToMessageIdMeta = const VerificationMeta(
    'replyToMessageId',
  );
  @override
  late final GeneratedColumn<String> replyToMessageId = GeneratedColumn<String>(
    'reply_to_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deliveryStatusMeta = const VerificationMeta(
    'deliveryStatus',
  );
  @override
  late final GeneratedColumn<String> deliveryStatus = GeneratedColumn<String>(
    'delivery_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOptimisticMeta = const VerificationMeta(
    'isOptimistic',
  );
  @override
  late final GeneratedColumn<bool> isOptimistic = GeneratedColumn<bool>(
    'is_optimistic',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_optimistic" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedForEveryoneAtMeta =
      const VerificationMeta('deletedForEveryoneAt');
  @override
  late final GeneratedColumn<DateTime> deletedForEveryoneAt =
      GeneratedColumn<DateTime>(
        'deleted_for_everyone_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<DateTime> editedAt = GeneratedColumn<DateTime>(
    'edited_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editCountMeta = const VerificationMeta(
    'editCount',
  );
  @override
  late final GeneratedColumn<int> editCount = GeneratedColumn<int>(
    'edit_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _failureCodeMeta = const VerificationMeta(
    'failureCode',
  );
  @override
  late final GeneratedColumn<String> failureCode = GeneratedColumn<String>(
    'failure_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    serverId,
    clientMessageId,
    conversationId,
    senderId,
    messageType,
    textContent,
    metadata,
    replyToMessageId,
    createdAt,
    serverUpdatedAt,
    deliveryStatus,
    isOptimistic,
    deletedForEveryoneAt,
    editedAt,
    editCount,
    failureCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('client_message_id')) {
      context.handle(
        _clientMessageIdMeta,
        clientMessageId.isAcceptableOrUnknown(
          data['client_message_id']!,
          _clientMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientMessageIdMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('message_type')) {
      context.handle(
        _messageTypeMeta,
        messageType.isAcceptableOrUnknown(
          data['message_type']!,
          _messageTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_messageTypeMeta);
    }
    if (data.containsKey('text_content')) {
      context.handle(
        _textContentMeta,
        textContent.isAcceptableOrUnknown(
          data['text_content']!,
          _textContentMeta,
        ),
      );
    }
    if (data.containsKey('metadata')) {
      context.handle(
        _metadataMeta,
        metadata.isAcceptableOrUnknown(data['metadata']!, _metadataMeta),
      );
    }
    if (data.containsKey('reply_to_message_id')) {
      context.handle(
        _replyToMessageIdMeta,
        replyToMessageId.isAcceptableOrUnknown(
          data['reply_to_message_id']!,
          _replyToMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('delivery_status')) {
      context.handle(
        _deliveryStatusMeta,
        deliveryStatus.isAcceptableOrUnknown(
          data['delivery_status']!,
          _deliveryStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryStatusMeta);
    }
    if (data.containsKey('is_optimistic')) {
      context.handle(
        _isOptimisticMeta,
        isOptimistic.isAcceptableOrUnknown(
          data['is_optimistic']!,
          _isOptimisticMeta,
        ),
      );
    }
    if (data.containsKey('deleted_for_everyone_at')) {
      context.handle(
        _deletedForEveryoneAtMeta,
        deletedForEveryoneAt.isAcceptableOrUnknown(
          data['deleted_for_everyone_at']!,
          _deletedForEveryoneAtMeta,
        ),
      );
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    }
    if (data.containsKey('edit_count')) {
      context.handle(
        _editCountMeta,
        editCount.isAcceptableOrUnknown(data['edit_count']!, _editCountMeta),
      );
    }
    if (data.containsKey('failure_code')) {
      context.handle(
        _failureCodeMeta,
        failureCode.isAcceptableOrUnknown(
          data['failure_code']!,
          _failureCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  LocalMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMessage(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      clientMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_message_id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      messageType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_type'],
      )!,
      textContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_content'],
      ),
      metadata: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata'],
      )!,
      replyToMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reply_to_message_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      deliveryStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_status'],
      )!,
      isOptimistic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_optimistic'],
      )!,
      deletedForEveryoneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_for_everyone_at'],
      ),
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}edited_at'],
      ),
      editCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edit_count'],
      )!,
      failureCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_code'],
      ),
    );
  }

  @override
  $LocalMessagesTable createAlias(String alias) {
    return $LocalMessagesTable(attachedDatabase, alias);
  }
}

class LocalMessage extends DataClass implements Insertable<LocalMessage> {
  final String localId;
  final String? serverId;
  final String clientMessageId;
  final String conversationId;
  final String senderId;
  final String messageType;
  final String? textContent;
  final String metadata;
  final String? replyToMessageId;
  final DateTime createdAt;
  final DateTime? serverUpdatedAt;
  final String deliveryStatus;
  final bool isOptimistic;
  final DateTime? deletedForEveryoneAt;
  final DateTime? editedAt;
  final int editCount;
  final String? failureCode;
  const LocalMessage({
    required this.localId,
    this.serverId,
    required this.clientMessageId,
    required this.conversationId,
    required this.senderId,
    required this.messageType,
    this.textContent,
    required this.metadata,
    this.replyToMessageId,
    required this.createdAt,
    this.serverUpdatedAt,
    required this.deliveryStatus,
    required this.isOptimistic,
    this.deletedForEveryoneAt,
    this.editedAt,
    required this.editCount,
    this.failureCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<String>(localId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['client_message_id'] = Variable<String>(clientMessageId);
    map['conversation_id'] = Variable<String>(conversationId);
    map['sender_id'] = Variable<String>(senderId);
    map['message_type'] = Variable<String>(messageType);
    if (!nullToAbsent || textContent != null) {
      map['text_content'] = Variable<String>(textContent);
    }
    map['metadata'] = Variable<String>(metadata);
    if (!nullToAbsent || replyToMessageId != null) {
      map['reply_to_message_id'] = Variable<String>(replyToMessageId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    map['delivery_status'] = Variable<String>(deliveryStatus);
    map['is_optimistic'] = Variable<bool>(isOptimistic);
    if (!nullToAbsent || deletedForEveryoneAt != null) {
      map['deleted_for_everyone_at'] = Variable<DateTime>(deletedForEveryoneAt);
    }
    if (!nullToAbsent || editedAt != null) {
      map['edited_at'] = Variable<DateTime>(editedAt);
    }
    map['edit_count'] = Variable<int>(editCount);
    if (!nullToAbsent || failureCode != null) {
      map['failure_code'] = Variable<String>(failureCode);
    }
    return map;
  }

  LocalMessagesCompanion toCompanion(bool nullToAbsent) {
    return LocalMessagesCompanion(
      localId: Value(localId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      clientMessageId: Value(clientMessageId),
      conversationId: Value(conversationId),
      senderId: Value(senderId),
      messageType: Value(messageType),
      textContent: textContent == null && nullToAbsent
          ? const Value.absent()
          : Value(textContent),
      metadata: Value(metadata),
      replyToMessageId: replyToMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(replyToMessageId),
      createdAt: Value(createdAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deliveryStatus: Value(deliveryStatus),
      isOptimistic: Value(isOptimistic),
      deletedForEveryoneAt: deletedForEveryoneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedForEveryoneAt),
      editedAt: editedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(editedAt),
      editCount: Value(editCount),
      failureCode: failureCode == null && nullToAbsent
          ? const Value.absent()
          : Value(failureCode),
    );
  }

  factory LocalMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMessage(
      localId: serializer.fromJson<String>(json['localId']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      clientMessageId: serializer.fromJson<String>(json['clientMessageId']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      senderId: serializer.fromJson<String>(json['senderId']),
      messageType: serializer.fromJson<String>(json['messageType']),
      textContent: serializer.fromJson<String?>(json['textContent']),
      metadata: serializer.fromJson<String>(json['metadata']),
      replyToMessageId: serializer.fromJson<String?>(json['replyToMessageId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deliveryStatus: serializer.fromJson<String>(json['deliveryStatus']),
      isOptimistic: serializer.fromJson<bool>(json['isOptimistic']),
      deletedForEveryoneAt: serializer.fromJson<DateTime?>(
        json['deletedForEveryoneAt'],
      ),
      editedAt: serializer.fromJson<DateTime?>(json['editedAt']),
      editCount: serializer.fromJson<int>(json['editCount']),
      failureCode: serializer.fromJson<String?>(json['failureCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<String>(localId),
      'serverId': serializer.toJson<String?>(serverId),
      'clientMessageId': serializer.toJson<String>(clientMessageId),
      'conversationId': serializer.toJson<String>(conversationId),
      'senderId': serializer.toJson<String>(senderId),
      'messageType': serializer.toJson<String>(messageType),
      'textContent': serializer.toJson<String?>(textContent),
      'metadata': serializer.toJson<String>(metadata),
      'replyToMessageId': serializer.toJson<String?>(replyToMessageId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deliveryStatus': serializer.toJson<String>(deliveryStatus),
      'isOptimistic': serializer.toJson<bool>(isOptimistic),
      'deletedForEveryoneAt': serializer.toJson<DateTime?>(
        deletedForEveryoneAt,
      ),
      'editedAt': serializer.toJson<DateTime?>(editedAt),
      'editCount': serializer.toJson<int>(editCount),
      'failureCode': serializer.toJson<String?>(failureCode),
    };
  }

  LocalMessage copyWith({
    String? localId,
    Value<String?> serverId = const Value.absent(),
    String? clientMessageId,
    String? conversationId,
    String? senderId,
    String? messageType,
    Value<String?> textContent = const Value.absent(),
    String? metadata,
    Value<String?> replyToMessageId = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    String? deliveryStatus,
    bool? isOptimistic,
    Value<DateTime?> deletedForEveryoneAt = const Value.absent(),
    Value<DateTime?> editedAt = const Value.absent(),
    int? editCount,
    Value<String?> failureCode = const Value.absent(),
  }) => LocalMessage(
    localId: localId ?? this.localId,
    serverId: serverId.present ? serverId.value : this.serverId,
    clientMessageId: clientMessageId ?? this.clientMessageId,
    conversationId: conversationId ?? this.conversationId,
    senderId: senderId ?? this.senderId,
    messageType: messageType ?? this.messageType,
    textContent: textContent.present ? textContent.value : this.textContent,
    metadata: metadata ?? this.metadata,
    replyToMessageId: replyToMessageId.present
        ? replyToMessageId.value
        : this.replyToMessageId,
    createdAt: createdAt ?? this.createdAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deliveryStatus: deliveryStatus ?? this.deliveryStatus,
    isOptimistic: isOptimistic ?? this.isOptimistic,
    deletedForEveryoneAt: deletedForEveryoneAt.present
        ? deletedForEveryoneAt.value
        : this.deletedForEveryoneAt,
    editedAt: editedAt.present ? editedAt.value : this.editedAt,
    editCount: editCount ?? this.editCount,
    failureCode: failureCode.present ? failureCode.value : this.failureCode,
  );
  LocalMessage copyWithCompanion(LocalMessagesCompanion data) {
    return LocalMessage(
      localId: data.localId.present ? data.localId.value : this.localId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      clientMessageId: data.clientMessageId.present
          ? data.clientMessageId.value
          : this.clientMessageId,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      messageType: data.messageType.present
          ? data.messageType.value
          : this.messageType,
      textContent: data.textContent.present
          ? data.textContent.value
          : this.textContent,
      metadata: data.metadata.present ? data.metadata.value : this.metadata,
      replyToMessageId: data.replyToMessageId.present
          ? data.replyToMessageId.value
          : this.replyToMessageId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deliveryStatus: data.deliveryStatus.present
          ? data.deliveryStatus.value
          : this.deliveryStatus,
      isOptimistic: data.isOptimistic.present
          ? data.isOptimistic.value
          : this.isOptimistic,
      deletedForEveryoneAt: data.deletedForEveryoneAt.present
          ? data.deletedForEveryoneAt.value
          : this.deletedForEveryoneAt,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      editCount: data.editCount.present ? data.editCount.value : this.editCount,
      failureCode: data.failureCode.present
          ? data.failureCode.value
          : this.failureCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessage(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('clientMessageId: $clientMessageId, ')
          ..write('conversationId: $conversationId, ')
          ..write('senderId: $senderId, ')
          ..write('messageType: $messageType, ')
          ..write('textContent: $textContent, ')
          ..write('metadata: $metadata, ')
          ..write('replyToMessageId: $replyToMessageId, ')
          ..write('createdAt: $createdAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deliveryStatus: $deliveryStatus, ')
          ..write('isOptimistic: $isOptimistic, ')
          ..write('deletedForEveryoneAt: $deletedForEveryoneAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('editCount: $editCount, ')
          ..write('failureCode: $failureCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    serverId,
    clientMessageId,
    conversationId,
    senderId,
    messageType,
    textContent,
    metadata,
    replyToMessageId,
    createdAt,
    serverUpdatedAt,
    deliveryStatus,
    isOptimistic,
    deletedForEveryoneAt,
    editedAt,
    editCount,
    failureCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMessage &&
          other.localId == this.localId &&
          other.serverId == this.serverId &&
          other.clientMessageId == this.clientMessageId &&
          other.conversationId == this.conversationId &&
          other.senderId == this.senderId &&
          other.messageType == this.messageType &&
          other.textContent == this.textContent &&
          other.metadata == this.metadata &&
          other.replyToMessageId == this.replyToMessageId &&
          other.createdAt == this.createdAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deliveryStatus == this.deliveryStatus &&
          other.isOptimistic == this.isOptimistic &&
          other.deletedForEveryoneAt == this.deletedForEveryoneAt &&
          other.editedAt == this.editedAt &&
          other.editCount == this.editCount &&
          other.failureCode == this.failureCode);
}

class LocalMessagesCompanion extends UpdateCompanion<LocalMessage> {
  final Value<String> localId;
  final Value<String?> serverId;
  final Value<String> clientMessageId;
  final Value<String> conversationId;
  final Value<String> senderId;
  final Value<String> messageType;
  final Value<String?> textContent;
  final Value<String> metadata;
  final Value<String?> replyToMessageId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<String> deliveryStatus;
  final Value<bool> isOptimistic;
  final Value<DateTime?> deletedForEveryoneAt;
  final Value<DateTime?> editedAt;
  final Value<int> editCount;
  final Value<String?> failureCode;
  final Value<int> rowid;
  const LocalMessagesCompanion({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.clientMessageId = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.messageType = const Value.absent(),
    this.textContent = const Value.absent(),
    this.metadata = const Value.absent(),
    this.replyToMessageId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deliveryStatus = const Value.absent(),
    this.isOptimistic = const Value.absent(),
    this.deletedForEveryoneAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.editCount = const Value.absent(),
    this.failureCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMessagesCompanion.insert({
    required String localId,
    this.serverId = const Value.absent(),
    required String clientMessageId,
    required String conversationId,
    required String senderId,
    required String messageType,
    this.textContent = const Value.absent(),
    this.metadata = const Value.absent(),
    this.replyToMessageId = const Value.absent(),
    required DateTime createdAt,
    this.serverUpdatedAt = const Value.absent(),
    required String deliveryStatus,
    this.isOptimistic = const Value.absent(),
    this.deletedForEveryoneAt = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.editCount = const Value.absent(),
    this.failureCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : localId = Value(localId),
       clientMessageId = Value(clientMessageId),
       conversationId = Value(conversationId),
       senderId = Value(senderId),
       messageType = Value(messageType),
       createdAt = Value(createdAt),
       deliveryStatus = Value(deliveryStatus);
  static Insertable<LocalMessage> custom({
    Expression<String>? localId,
    Expression<String>? serverId,
    Expression<String>? clientMessageId,
    Expression<String>? conversationId,
    Expression<String>? senderId,
    Expression<String>? messageType,
    Expression<String>? textContent,
    Expression<String>? metadata,
    Expression<String>? replyToMessageId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<String>? deliveryStatus,
    Expression<bool>? isOptimistic,
    Expression<DateTime>? deletedForEveryoneAt,
    Expression<DateTime>? editedAt,
    Expression<int>? editCount,
    Expression<String>? failureCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (serverId != null) 'server_id': serverId,
      if (clientMessageId != null) 'client_message_id': clientMessageId,
      if (conversationId != null) 'conversation_id': conversationId,
      if (senderId != null) 'sender_id': senderId,
      if (messageType != null) 'message_type': messageType,
      if (textContent != null) 'text_content': textContent,
      if (metadata != null) 'metadata': metadata,
      if (replyToMessageId != null) 'reply_to_message_id': replyToMessageId,
      if (createdAt != null) 'created_at': createdAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deliveryStatus != null) 'delivery_status': deliveryStatus,
      if (isOptimistic != null) 'is_optimistic': isOptimistic,
      if (deletedForEveryoneAt != null)
        'deleted_for_everyone_at': deletedForEveryoneAt,
      if (editedAt != null) 'edited_at': editedAt,
      if (editCount != null) 'edit_count': editCount,
      if (failureCode != null) 'failure_code': failureCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMessagesCompanion copyWith({
    Value<String>? localId,
    Value<String?>? serverId,
    Value<String>? clientMessageId,
    Value<String>? conversationId,
    Value<String>? senderId,
    Value<String>? messageType,
    Value<String?>? textContent,
    Value<String>? metadata,
    Value<String?>? replyToMessageId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<String>? deliveryStatus,
    Value<bool>? isOptimistic,
    Value<DateTime?>? deletedForEveryoneAt,
    Value<DateTime?>? editedAt,
    Value<int>? editCount,
    Value<String?>? failureCode,
    Value<int>? rowid,
  }) {
    return LocalMessagesCompanion(
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      messageType: messageType ?? this.messageType,
      textContent: textContent ?? this.textContent,
      metadata: metadata ?? this.metadata,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      createdAt: createdAt ?? this.createdAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      isOptimistic: isOptimistic ?? this.isOptimistic,
      deletedForEveryoneAt: deletedForEveryoneAt ?? this.deletedForEveryoneAt,
      editedAt: editedAt ?? this.editedAt,
      editCount: editCount ?? this.editCount,
      failureCode: failureCode ?? this.failureCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (clientMessageId.present) {
      map['client_message_id'] = Variable<String>(clientMessageId.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (messageType.present) {
      map['message_type'] = Variable<String>(messageType.value);
    }
    if (textContent.present) {
      map['text_content'] = Variable<String>(textContent.value);
    }
    if (metadata.present) {
      map['metadata'] = Variable<String>(metadata.value);
    }
    if (replyToMessageId.present) {
      map['reply_to_message_id'] = Variable<String>(replyToMessageId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (deliveryStatus.present) {
      map['delivery_status'] = Variable<String>(deliveryStatus.value);
    }
    if (isOptimistic.present) {
      map['is_optimistic'] = Variable<bool>(isOptimistic.value);
    }
    if (deletedForEveryoneAt.present) {
      map['deleted_for_everyone_at'] = Variable<DateTime>(
        deletedForEveryoneAt.value,
      );
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<DateTime>(editedAt.value);
    }
    if (editCount.present) {
      map['edit_count'] = Variable<int>(editCount.value);
    }
    if (failureCode.present) {
      map['failure_code'] = Variable<String>(failureCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessagesCompanion(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('clientMessageId: $clientMessageId, ')
          ..write('conversationId: $conversationId, ')
          ..write('senderId: $senderId, ')
          ..write('messageType: $messageType, ')
          ..write('textContent: $textContent, ')
          ..write('metadata: $metadata, ')
          ..write('replyToMessageId: $replyToMessageId, ')
          ..write('createdAt: $createdAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deliveryStatus: $deliveryStatus, ')
          ..write('isOptimistic: $isOptimistic, ')
          ..write('deletedForEveryoneAt: $deletedForEveryoneAt, ')
          ..write('editedAt: $editedAt, ')
          ..write('editCount: $editCount, ')
          ..write('failureCode: $failureCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMembersTable extends LocalMembers
    with TableInfo<$LocalMembersTable, LocalMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    conversationId,
    role,
    displayName,
    avatarPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, conversationId};
  @override
  LocalMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMember(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
    );
  }

  @override
  $LocalMembersTable createAlias(String alias) {
    return $LocalMembersTable(attachedDatabase, alias);
  }
}

class LocalMember extends DataClass implements Insertable<LocalMember> {
  final String userId;
  final String conversationId;
  final String? role;
  final String? displayName;
  final String? avatarPath;
  const LocalMember({
    required this.userId,
    required this.conversationId,
    this.role,
    this.displayName,
    this.avatarPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['conversation_id'] = Variable<String>(conversationId);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    return map;
  }

  LocalMembersCompanion toCompanion(bool nullToAbsent) {
    return LocalMembersCompanion(
      userId: Value(userId),
      conversationId: Value(conversationId),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
    );
  }

  factory LocalMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMember(
      userId: serializer.fromJson<String>(json['userId']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      role: serializer.fromJson<String?>(json['role']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'conversationId': serializer.toJson<String>(conversationId),
      'role': serializer.toJson<String?>(role),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarPath': serializer.toJson<String?>(avatarPath),
    };
  }

  LocalMember copyWith({
    String? userId,
    String? conversationId,
    Value<String?> role = const Value.absent(),
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
  }) => LocalMember(
    userId: userId ?? this.userId,
    conversationId: conversationId ?? this.conversationId,
    role: role.present ? role.value : this.role,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
  );
  LocalMember copyWithCompanion(LocalMembersCompanion data) {
    return LocalMember(
      userId: data.userId.present ? data.userId.value : this.userId,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      role: data.role.present ? data.role.value : this.role,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMember(')
          ..write('userId: $userId, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('displayName: $displayName, ')
          ..write('avatarPath: $avatarPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, conversationId, role, displayName, avatarPath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMember &&
          other.userId == this.userId &&
          other.conversationId == this.conversationId &&
          other.role == this.role &&
          other.displayName == this.displayName &&
          other.avatarPath == this.avatarPath);
}

class LocalMembersCompanion extends UpdateCompanion<LocalMember> {
  final Value<String> userId;
  final Value<String> conversationId;
  final Value<String?> role;
  final Value<String?> displayName;
  final Value<String?> avatarPath;
  final Value<int> rowid;
  const LocalMembersCompanion({
    this.userId = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.role = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMembersCompanion.insert({
    required String userId,
    required String conversationId,
    this.role = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       conversationId = Value(conversationId);
  static Insertable<LocalMember> custom({
    Expression<String>? userId,
    Expression<String>? conversationId,
    Expression<String>? role,
    Expression<String>? displayName,
    Expression<String>? avatarPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (conversationId != null) 'conversation_id': conversationId,
      if (role != null) 'role': role,
      if (displayName != null) 'display_name': displayName,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMembersCompanion copyWith({
    Value<String>? userId,
    Value<String>? conversationId,
    Value<String?>? role,
    Value<String?>? displayName,
    Value<String?>? avatarPath,
    Value<int>? rowid,
  }) {
    return LocalMembersCompanion(
      userId: userId ?? this.userId,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      displayName: displayName ?? this.displayName,
      avatarPath: avatarPath ?? this.avatarPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMembersCompanion(')
          ..write('userId: $userId, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('displayName: $displayName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSyncStateTable extends LocalSyncState
    with TableInfo<$LocalSyncStateTable, LocalSyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncCursorMeta = const VerificationMeta(
    'syncCursor',
  );
  @override
  late final GeneratedColumn<String> syncCursor = GeneratedColumn<String>(
    'sync_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessfulSyncAtMeta =
      const VerificationMeta('lastSuccessfulSyncAt');
  @override
  late final GeneratedColumn<DateTime> lastSuccessfulSyncAt =
      GeneratedColumn<DateTime>(
        'last_successful_sync_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    entityType,
    syncCursor,
    lastSuccessfulSyncAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSyncStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('sync_cursor')) {
      context.handle(
        _syncCursorMeta,
        syncCursor.isAcceptableOrUnknown(data['sync_cursor']!, _syncCursorMeta),
      );
    }
    if (data.containsKey('last_successful_sync_at')) {
      context.handle(
        _lastSuccessfulSyncAtMeta,
        lastSuccessfulSyncAt.isAcceptableOrUnknown(
          data['last_successful_sync_at']!,
          _lastSuccessfulSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, entityType};
  @override
  LocalSyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSyncStateData(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      syncCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_cursor'],
      ),
      lastSuccessfulSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_successful_sync_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      ),
    );
  }

  @override
  $LocalSyncStateTable createAlias(String alias) {
    return $LocalSyncStateTable(attachedDatabase, alias);
  }
}

class LocalSyncStateData extends DataClass
    implements Insertable<LocalSyncStateData> {
  final String userId;
  final String entityType;
  final String? syncCursor;
  final DateTime? lastSuccessfulSyncAt;
  final String? syncStatus;
  const LocalSyncStateData({
    required this.userId,
    required this.entityType,
    this.syncCursor,
    this.lastSuccessfulSyncAt,
    this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['entity_type'] = Variable<String>(entityType);
    if (!nullToAbsent || syncCursor != null) {
      map['sync_cursor'] = Variable<String>(syncCursor);
    }
    if (!nullToAbsent || lastSuccessfulSyncAt != null) {
      map['last_successful_sync_at'] = Variable<DateTime>(lastSuccessfulSyncAt);
    }
    if (!nullToAbsent || syncStatus != null) {
      map['sync_status'] = Variable<String>(syncStatus);
    }
    return map;
  }

  LocalSyncStateCompanion toCompanion(bool nullToAbsent) {
    return LocalSyncStateCompanion(
      userId: Value(userId),
      entityType: Value(entityType),
      syncCursor: syncCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(syncCursor),
      lastSuccessfulSyncAt: lastSuccessfulSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessfulSyncAt),
      syncStatus: syncStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(syncStatus),
    );
  }

  factory LocalSyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSyncStateData(
      userId: serializer.fromJson<String>(json['userId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      syncCursor: serializer.fromJson<String?>(json['syncCursor']),
      lastSuccessfulSyncAt: serializer.fromJson<DateTime?>(
        json['lastSuccessfulSyncAt'],
      ),
      syncStatus: serializer.fromJson<String?>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'entityType': serializer.toJson<String>(entityType),
      'syncCursor': serializer.toJson<String?>(syncCursor),
      'lastSuccessfulSyncAt': serializer.toJson<DateTime?>(
        lastSuccessfulSyncAt,
      ),
      'syncStatus': serializer.toJson<String?>(syncStatus),
    };
  }

  LocalSyncStateData copyWith({
    String? userId,
    String? entityType,
    Value<String?> syncCursor = const Value.absent(),
    Value<DateTime?> lastSuccessfulSyncAt = const Value.absent(),
    Value<String?> syncStatus = const Value.absent(),
  }) => LocalSyncStateData(
    userId: userId ?? this.userId,
    entityType: entityType ?? this.entityType,
    syncCursor: syncCursor.present ? syncCursor.value : this.syncCursor,
    lastSuccessfulSyncAt: lastSuccessfulSyncAt.present
        ? lastSuccessfulSyncAt.value
        : this.lastSuccessfulSyncAt,
    syncStatus: syncStatus.present ? syncStatus.value : this.syncStatus,
  );
  LocalSyncStateData copyWithCompanion(LocalSyncStateCompanion data) {
    return LocalSyncStateData(
      userId: data.userId.present ? data.userId.value : this.userId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      syncCursor: data.syncCursor.present
          ? data.syncCursor.value
          : this.syncCursor,
      lastSuccessfulSyncAt: data.lastSuccessfulSyncAt.present
          ? data.lastSuccessfulSyncAt.value
          : this.lastSuccessfulSyncAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSyncStateData(')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('syncCursor: $syncCursor, ')
          ..write('lastSuccessfulSyncAt: $lastSuccessfulSyncAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    entityType,
    syncCursor,
    lastSuccessfulSyncAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSyncStateData &&
          other.userId == this.userId &&
          other.entityType == this.entityType &&
          other.syncCursor == this.syncCursor &&
          other.lastSuccessfulSyncAt == this.lastSuccessfulSyncAt &&
          other.syncStatus == this.syncStatus);
}

class LocalSyncStateCompanion extends UpdateCompanion<LocalSyncStateData> {
  final Value<String> userId;
  final Value<String> entityType;
  final Value<String?> syncCursor;
  final Value<DateTime?> lastSuccessfulSyncAt;
  final Value<String?> syncStatus;
  final Value<int> rowid;
  const LocalSyncStateCompanion({
    this.userId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.syncCursor = const Value.absent(),
    this.lastSuccessfulSyncAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSyncStateCompanion.insert({
    required String userId,
    required String entityType,
    this.syncCursor = const Value.absent(),
    this.lastSuccessfulSyncAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       entityType = Value(entityType);
  static Insertable<LocalSyncStateData> custom({
    Expression<String>? userId,
    Expression<String>? entityType,
    Expression<String>? syncCursor,
    Expression<DateTime>? lastSuccessfulSyncAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (entityType != null) 'entity_type': entityType,
      if (syncCursor != null) 'sync_cursor': syncCursor,
      if (lastSuccessfulSyncAt != null)
        'last_successful_sync_at': lastSuccessfulSyncAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSyncStateCompanion copyWith({
    Value<String>? userId,
    Value<String>? entityType,
    Value<String?>? syncCursor,
    Value<DateTime?>? lastSuccessfulSyncAt,
    Value<String?>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalSyncStateCompanion(
      userId: userId ?? this.userId,
      entityType: entityType ?? this.entityType,
      syncCursor: syncCursor ?? this.syncCursor,
      lastSuccessfulSyncAt: lastSuccessfulSyncAt ?? this.lastSuccessfulSyncAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (syncCursor.present) {
      map['sync_cursor'] = Variable<String>(syncCursor.value);
    }
    if (lastSuccessfulSyncAt.present) {
      map['last_successful_sync_at'] = Variable<DateTime>(
        lastSuccessfulSyncAt.value,
      );
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSyncStateCompanion(')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('syncCursor: $syncCursor, ')
          ..write('lastSuccessfulSyncAt: $lastSuccessfulSyncAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalProfilesTable extends LocalProfiles
    with TableInfo<$LocalProfilesTable, LocalProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    username,
    displayName,
    avatarPath,
    bio,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      ),
    );
  }

  @override
  $LocalProfilesTable createAlias(String alias) {
    return $LocalProfilesTable(attachedDatabase, alias);
  }
}

class LocalProfile extends DataClass implements Insertable<LocalProfile> {
  final String id;
  final String? username;
  final String? displayName;
  final String? avatarPath;
  final String? bio;
  const LocalProfile({
    required this.id,
    this.username,
    this.displayName,
    this.avatarPath,
    this.bio,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    return map;
  }

  LocalProfilesCompanion toCompanion(bool nullToAbsent) {
    return LocalProfilesCompanion(
      id: Value(id),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
    );
  }

  factory LocalProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProfile(
      id: serializer.fromJson<String>(json['id']),
      username: serializer.fromJson<String?>(json['username']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      bio: serializer.fromJson<String?>(json['bio']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'username': serializer.toJson<String?>(username),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'bio': serializer.toJson<String?>(bio),
    };
  }

  LocalProfile copyWith({
    String? id,
    Value<String?> username = const Value.absent(),
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    Value<String?> bio = const Value.absent(),
  }) => LocalProfile(
    id: id ?? this.id,
    username: username.present ? username.value : this.username,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    bio: bio.present ? bio.value : this.bio,
  );
  LocalProfile copyWithCompanion(LocalProfilesCompanion data) {
    return LocalProfile(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      bio: data.bio.present ? data.bio.value : this.bio,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfile(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('bio: $bio')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, username, displayName, avatarPath, bio);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProfile &&
          other.id == this.id &&
          other.username == this.username &&
          other.displayName == this.displayName &&
          other.avatarPath == this.avatarPath &&
          other.bio == this.bio);
}

class LocalProfilesCompanion extends UpdateCompanion<LocalProfile> {
  final Value<String> id;
  final Value<String?> username;
  final Value<String?> displayName;
  final Value<String?> avatarPath;
  final Value<String?> bio;
  final Value<int> rowid;
  const LocalProfilesCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.bio = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalProfilesCompanion.insert({
    required String id,
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.bio = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<LocalProfile> custom({
    Expression<String>? id,
    Expression<String>? username,
    Expression<String>? displayName,
    Expression<String>? avatarPath,
    Expression<String>? bio,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (displayName != null) 'display_name': displayName,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (bio != null) 'bio': bio,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalProfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? username,
    Value<String?>? displayName,
    Value<String?>? avatarPath,
    Value<String?>? bio,
    Value<int>? rowid,
  }) {
    return LocalProfilesCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarPath: avatarPath ?? this.avatarPath,
      bio: bio ?? this.bio,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfilesCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('bio: $bio, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalConnectionRequestsTable extends LocalConnectionRequests
    with TableInfo<$LocalConnectionRequestsTable, LocalConnectionRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalConnectionRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requesterIdMeta = const VerificationMeta(
    'requesterId',
  );
  @override
  late final GeneratedColumn<String> requesterId = GeneratedColumn<String>(
    'requester_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipientIdMeta = const VerificationMeta(
    'recipientId',
  );
  @override
  late final GeneratedColumn<String> recipientId = GeneratedColumn<String>(
    'recipient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _respondedAtMeta = const VerificationMeta(
    'respondedAt',
  );
  @override
  late final GeneratedColumn<DateTime> respondedAt = GeneratedColumn<DateTime>(
    'responded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    requesterId,
    recipientId,
    direction,
    status,
    createdAt,
    respondedAt,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_connection_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalConnectionRequest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('requester_id')) {
      context.handle(
        _requesterIdMeta,
        requesterId.isAcceptableOrUnknown(
          data['requester_id']!,
          _requesterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requesterIdMeta);
    }
    if (data.containsKey('recipient_id')) {
      context.handle(
        _recipientIdMeta,
        recipientId.isAcceptableOrUnknown(
          data['recipient_id']!,
          _recipientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientIdMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('responded_at')) {
      context.handle(
        _respondedAtMeta,
        respondedAt.isAcceptableOrUnknown(
          data['responded_at']!,
          _respondedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalConnectionRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalConnectionRequest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      requesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requester_id'],
      )!,
      recipientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_id'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      respondedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}responded_at'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $LocalConnectionRequestsTable createAlias(String alias) {
    return $LocalConnectionRequestsTable(attachedDatabase, alias);
  }
}

class LocalConnectionRequest extends DataClass
    implements Insertable<LocalConnectionRequest> {
  final String id;
  final String requesterId;
  final String recipientId;
  final String direction;
  final String status;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final DateTime? serverUpdatedAt;
  const LocalConnectionRequest({
    required this.id,
    required this.requesterId,
    required this.recipientId,
    required this.direction,
    required this.status,
    required this.createdAt,
    this.respondedAt,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['requester_id'] = Variable<String>(requesterId);
    map['recipient_id'] = Variable<String>(recipientId);
    map['direction'] = Variable<String>(direction);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || respondedAt != null) {
      map['responded_at'] = Variable<DateTime>(respondedAt);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  LocalConnectionRequestsCompanion toCompanion(bool nullToAbsent) {
    return LocalConnectionRequestsCompanion(
      id: Value(id),
      requesterId: Value(requesterId),
      recipientId: Value(recipientId),
      direction: Value(direction),
      status: Value(status),
      createdAt: Value(createdAt),
      respondedAt: respondedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(respondedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory LocalConnectionRequest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalConnectionRequest(
      id: serializer.fromJson<String>(json['id']),
      requesterId: serializer.fromJson<String>(json['requesterId']),
      recipientId: serializer.fromJson<String>(json['recipientId']),
      direction: serializer.fromJson<String>(json['direction']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      respondedAt: serializer.fromJson<DateTime?>(json['respondedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'requesterId': serializer.toJson<String>(requesterId),
      'recipientId': serializer.toJson<String>(recipientId),
      'direction': serializer.toJson<String>(direction),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'respondedAt': serializer.toJson<DateTime?>(respondedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  LocalConnectionRequest copyWith({
    String? id,
    String? requesterId,
    String? recipientId,
    String? direction,
    String? status,
    DateTime? createdAt,
    Value<DateTime?> respondedAt = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => LocalConnectionRequest(
    id: id ?? this.id,
    requesterId: requesterId ?? this.requesterId,
    recipientId: recipientId ?? this.recipientId,
    direction: direction ?? this.direction,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    respondedAt: respondedAt.present ? respondedAt.value : this.respondedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  LocalConnectionRequest copyWithCompanion(
    LocalConnectionRequestsCompanion data,
  ) {
    return LocalConnectionRequest(
      id: data.id.present ? data.id.value : this.id,
      requesterId: data.requesterId.present
          ? data.requesterId.value
          : this.requesterId,
      recipientId: data.recipientId.present
          ? data.recipientId.value
          : this.recipientId,
      direction: data.direction.present ? data.direction.value : this.direction,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      respondedAt: data.respondedAt.present
          ? data.respondedAt.value
          : this.respondedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalConnectionRequest(')
          ..write('id: $id, ')
          ..write('requesterId: $requesterId, ')
          ..write('recipientId: $recipientId, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('respondedAt: $respondedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    requesterId,
    recipientId,
    direction,
    status,
    createdAt,
    respondedAt,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalConnectionRequest &&
          other.id == this.id &&
          other.requesterId == this.requesterId &&
          other.recipientId == this.recipientId &&
          other.direction == this.direction &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.respondedAt == this.respondedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class LocalConnectionRequestsCompanion
    extends UpdateCompanion<LocalConnectionRequest> {
  final Value<String> id;
  final Value<String> requesterId;
  final Value<String> recipientId;
  final Value<String> direction;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> respondedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const LocalConnectionRequestsCompanion({
    this.id = const Value.absent(),
    this.requesterId = const Value.absent(),
    this.recipientId = const Value.absent(),
    this.direction = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.respondedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalConnectionRequestsCompanion.insert({
    required String id,
    required String requesterId,
    required String recipientId,
    required String direction,
    required String status,
    required DateTime createdAt,
    this.respondedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       requesterId = Value(requesterId),
       recipientId = Value(recipientId),
       direction = Value(direction),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<LocalConnectionRequest> custom({
    Expression<String>? id,
    Expression<String>? requesterId,
    Expression<String>? recipientId,
    Expression<String>? direction,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? respondedAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requesterId != null) 'requester_id': requesterId,
      if (recipientId != null) 'recipient_id': recipientId,
      if (direction != null) 'direction': direction,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (respondedAt != null) 'responded_at': respondedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalConnectionRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? requesterId,
    Value<String>? recipientId,
    Value<String>? direction,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? respondedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return LocalConnectionRequestsCompanion(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      recipientId: recipientId ?? this.recipientId,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (requesterId.present) {
      map['requester_id'] = Variable<String>(requesterId.value);
    }
    if (recipientId.present) {
      map['recipient_id'] = Variable<String>(recipientId.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (respondedAt.present) {
      map['responded_at'] = Variable<DateTime>(respondedAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalConnectionRequestsCompanion(')
          ..write('id: $id, ')
          ..write('requesterId: $requesterId, ')
          ..write('recipientId: $recipientId, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('respondedAt: $respondedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalConnectionsTable extends LocalConnections
    with TableInfo<$LocalConnectionsTable, LocalConnection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalConnectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _otherUserIdMeta = const VerificationMeta(
    'otherUserId',
  );
  @override
  late final GeneratedColumn<String> otherUserId = GeneratedColumn<String>(
    'other_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    connectionId,
    otherUserId,
    acceptedAt,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_connections';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalConnection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('other_user_id')) {
      context.handle(
        _otherUserIdMeta,
        otherUserId.isAcceptableOrUnknown(
          data['other_user_id']!,
          _otherUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_otherUserIdMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_acceptedAtMeta);
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {connectionId};
  @override
  LocalConnection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalConnection(
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      otherUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}other_user_id'],
      )!,
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $LocalConnectionsTable createAlias(String alias) {
    return $LocalConnectionsTable(attachedDatabase, alias);
  }
}

class LocalConnection extends DataClass implements Insertable<LocalConnection> {
  final String connectionId;
  final String otherUserId;
  final DateTime acceptedAt;
  final DateTime? serverUpdatedAt;
  const LocalConnection({
    required this.connectionId,
    required this.otherUserId,
    required this.acceptedAt,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['connection_id'] = Variable<String>(connectionId);
    map['other_user_id'] = Variable<String>(otherUserId);
    map['accepted_at'] = Variable<DateTime>(acceptedAt);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  LocalConnectionsCompanion toCompanion(bool nullToAbsent) {
    return LocalConnectionsCompanion(
      connectionId: Value(connectionId),
      otherUserId: Value(otherUserId),
      acceptedAt: Value(acceptedAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory LocalConnection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalConnection(
      connectionId: serializer.fromJson<String>(json['connectionId']),
      otherUserId: serializer.fromJson<String>(json['otherUserId']),
      acceptedAt: serializer.fromJson<DateTime>(json['acceptedAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'connectionId': serializer.toJson<String>(connectionId),
      'otherUserId': serializer.toJson<String>(otherUserId),
      'acceptedAt': serializer.toJson<DateTime>(acceptedAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  LocalConnection copyWith({
    String? connectionId,
    String? otherUserId,
    DateTime? acceptedAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => LocalConnection(
    connectionId: connectionId ?? this.connectionId,
    otherUserId: otherUserId ?? this.otherUserId,
    acceptedAt: acceptedAt ?? this.acceptedAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  LocalConnection copyWithCompanion(LocalConnectionsCompanion data) {
    return LocalConnection(
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      otherUserId: data.otherUserId.present
          ? data.otherUserId.value
          : this.otherUserId,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalConnection(')
          ..write('connectionId: $connectionId, ')
          ..write('otherUserId: $otherUserId, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(connectionId, otherUserId, acceptedAt, serverUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalConnection &&
          other.connectionId == this.connectionId &&
          other.otherUserId == this.otherUserId &&
          other.acceptedAt == this.acceptedAt &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class LocalConnectionsCompanion extends UpdateCompanion<LocalConnection> {
  final Value<String> connectionId;
  final Value<String> otherUserId;
  final Value<DateTime> acceptedAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const LocalConnectionsCompanion({
    this.connectionId = const Value.absent(),
    this.otherUserId = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalConnectionsCompanion.insert({
    required String connectionId,
    required String otherUserId,
    required DateTime acceptedAt,
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : connectionId = Value(connectionId),
       otherUserId = Value(otherUserId),
       acceptedAt = Value(acceptedAt);
  static Insertable<LocalConnection> custom({
    Expression<String>? connectionId,
    Expression<String>? otherUserId,
    Expression<DateTime>? acceptedAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (connectionId != null) 'connection_id': connectionId,
      if (otherUserId != null) 'other_user_id': otherUserId,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalConnectionsCompanion copyWith({
    Value<String>? connectionId,
    Value<String>? otherUserId,
    Value<DateTime>? acceptedAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return LocalConnectionsCompanion(
      connectionId: connectionId ?? this.connectionId,
      otherUserId: otherUserId ?? this.otherUserId,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (otherUserId.present) {
      map['other_user_id'] = Variable<String>(otherUserId.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalConnectionsCompanion(')
          ..write('connectionId: $connectionId, ')
          ..write('otherUserId: $otherUserId, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalBlockedUsersTable extends LocalBlockedUsers
    with TableInfo<$LocalBlockedUsersTable, LocalBlockedUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalBlockedUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _blockedUserIdMeta = const VerificationMeta(
    'blockedUserId',
  );
  @override
  late final GeneratedColumn<String> blockedUserId = GeneratedColumn<String>(
    'blocked_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockedAtMeta = const VerificationMeta(
    'blockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> blockedAt = GeneratedColumn<DateTime>(
    'blocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [blockedUserId, blockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_blocked_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalBlockedUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('blocked_user_id')) {
      context.handle(
        _blockedUserIdMeta,
        blockedUserId.isAcceptableOrUnknown(
          data['blocked_user_id']!,
          _blockedUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_blockedUserIdMeta);
    }
    if (data.containsKey('blocked_at')) {
      context.handle(
        _blockedAtMeta,
        blockedAt.isAcceptableOrUnknown(data['blocked_at']!, _blockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_blockedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {blockedUserId};
  @override
  LocalBlockedUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBlockedUser(
      blockedUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocked_user_id'],
      )!,
      blockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}blocked_at'],
      )!,
    );
  }

  @override
  $LocalBlockedUsersTable createAlias(String alias) {
    return $LocalBlockedUsersTable(attachedDatabase, alias);
  }
}

class LocalBlockedUser extends DataClass
    implements Insertable<LocalBlockedUser> {
  final String blockedUserId;
  final DateTime blockedAt;
  const LocalBlockedUser({
    required this.blockedUserId,
    required this.blockedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['blocked_user_id'] = Variable<String>(blockedUserId);
    map['blocked_at'] = Variable<DateTime>(blockedAt);
    return map;
  }

  LocalBlockedUsersCompanion toCompanion(bool nullToAbsent) {
    return LocalBlockedUsersCompanion(
      blockedUserId: Value(blockedUserId),
      blockedAt: Value(blockedAt),
    );
  }

  factory LocalBlockedUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBlockedUser(
      blockedUserId: serializer.fromJson<String>(json['blockedUserId']),
      blockedAt: serializer.fromJson<DateTime>(json['blockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'blockedUserId': serializer.toJson<String>(blockedUserId),
      'blockedAt': serializer.toJson<DateTime>(blockedAt),
    };
  }

  LocalBlockedUser copyWith({String? blockedUserId, DateTime? blockedAt}) =>
      LocalBlockedUser(
        blockedUserId: blockedUserId ?? this.blockedUserId,
        blockedAt: blockedAt ?? this.blockedAt,
      );
  LocalBlockedUser copyWithCompanion(LocalBlockedUsersCompanion data) {
    return LocalBlockedUser(
      blockedUserId: data.blockedUserId.present
          ? data.blockedUserId.value
          : this.blockedUserId,
      blockedAt: data.blockedAt.present ? data.blockedAt.value : this.blockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBlockedUser(')
          ..write('blockedUserId: $blockedUserId, ')
          ..write('blockedAt: $blockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(blockedUserId, blockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBlockedUser &&
          other.blockedUserId == this.blockedUserId &&
          other.blockedAt == this.blockedAt);
}

class LocalBlockedUsersCompanion extends UpdateCompanion<LocalBlockedUser> {
  final Value<String> blockedUserId;
  final Value<DateTime> blockedAt;
  final Value<int> rowid;
  const LocalBlockedUsersCompanion({
    this.blockedUserId = const Value.absent(),
    this.blockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalBlockedUsersCompanion.insert({
    required String blockedUserId,
    required DateTime blockedAt,
    this.rowid = const Value.absent(),
  }) : blockedUserId = Value(blockedUserId),
       blockedAt = Value(blockedAt);
  static Insertable<LocalBlockedUser> custom({
    Expression<String>? blockedUserId,
    Expression<DateTime>? blockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (blockedUserId != null) 'blocked_user_id': blockedUserId,
      if (blockedAt != null) 'blocked_at': blockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalBlockedUsersCompanion copyWith({
    Value<String>? blockedUserId,
    Value<DateTime>? blockedAt,
    Value<int>? rowid,
  }) {
    return LocalBlockedUsersCompanion(
      blockedUserId: blockedUserId ?? this.blockedUserId,
      blockedAt: blockedAt ?? this.blockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (blockedUserId.present) {
      map['blocked_user_id'] = Variable<String>(blockedUserId.value);
    }
    if (blockedAt.present) {
      map['blocked_at'] = Variable<DateTime>(blockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalBlockedUsersCompanion(')
          ..write('blockedUserId: $blockedUserId, ')
          ..write('blockedAt: $blockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalContactMatchesTable extends LocalContactMatches
    with TableInfo<$LocalContactMatchesTable, LocalContactMatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalContactMatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchedUserIdMeta = const VerificationMeta(
    'matchedUserId',
  );
  @override
  late final GeneratedColumn<String> matchedUserId = GeneratedColumn<String>(
    'matched_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionalLocalContactLabelMeta =
      const VerificationMeta('optionalLocalContactLabel');
  @override
  late final GeneratedColumn<String> optionalLocalContactLabel =
      GeneratedColumn<String>(
        'optional_local_contact_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _matchedAtMeta = const VerificationMeta(
    'matchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> matchedAt = GeneratedColumn<DateTime>(
    'matched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    matchedUserId,
    optionalLocalContactLabel,
    matchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_contact_matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalContactMatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('matched_user_id')) {
      context.handle(
        _matchedUserIdMeta,
        matchedUserId.isAcceptableOrUnknown(
          data['matched_user_id']!,
          _matchedUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchedUserIdMeta);
    }
    if (data.containsKey('optional_local_contact_label')) {
      context.handle(
        _optionalLocalContactLabelMeta,
        optionalLocalContactLabel.isAcceptableOrUnknown(
          data['optional_local_contact_label']!,
          _optionalLocalContactLabelMeta,
        ),
      );
    }
    if (data.containsKey('matched_at')) {
      context.handle(
        _matchedAtMeta,
        matchedAt.isAcceptableOrUnknown(data['matched_at']!, _matchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_matchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {matchedUserId};
  @override
  LocalContactMatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalContactMatche(
      matchedUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_user_id'],
      )!,
      optionalLocalContactLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}optional_local_contact_label'],
      ),
      matchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}matched_at'],
      )!,
    );
  }

  @override
  $LocalContactMatchesTable createAlias(String alias) {
    return $LocalContactMatchesTable(attachedDatabase, alias);
  }
}

class LocalContactMatche extends DataClass
    implements Insertable<LocalContactMatche> {
  final String matchedUserId;
  final String? optionalLocalContactLabel;
  final DateTime matchedAt;
  const LocalContactMatche({
    required this.matchedUserId,
    this.optionalLocalContactLabel,
    required this.matchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['matched_user_id'] = Variable<String>(matchedUserId);
    if (!nullToAbsent || optionalLocalContactLabel != null) {
      map['optional_local_contact_label'] = Variable<String>(
        optionalLocalContactLabel,
      );
    }
    map['matched_at'] = Variable<DateTime>(matchedAt);
    return map;
  }

  LocalContactMatchesCompanion toCompanion(bool nullToAbsent) {
    return LocalContactMatchesCompanion(
      matchedUserId: Value(matchedUserId),
      optionalLocalContactLabel:
          optionalLocalContactLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(optionalLocalContactLabel),
      matchedAt: Value(matchedAt),
    );
  }

  factory LocalContactMatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalContactMatche(
      matchedUserId: serializer.fromJson<String>(json['matchedUserId']),
      optionalLocalContactLabel: serializer.fromJson<String?>(
        json['optionalLocalContactLabel'],
      ),
      matchedAt: serializer.fromJson<DateTime>(json['matchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchedUserId': serializer.toJson<String>(matchedUserId),
      'optionalLocalContactLabel': serializer.toJson<String?>(
        optionalLocalContactLabel,
      ),
      'matchedAt': serializer.toJson<DateTime>(matchedAt),
    };
  }

  LocalContactMatche copyWith({
    String? matchedUserId,
    Value<String?> optionalLocalContactLabel = const Value.absent(),
    DateTime? matchedAt,
  }) => LocalContactMatche(
    matchedUserId: matchedUserId ?? this.matchedUserId,
    optionalLocalContactLabel: optionalLocalContactLabel.present
        ? optionalLocalContactLabel.value
        : this.optionalLocalContactLabel,
    matchedAt: matchedAt ?? this.matchedAt,
  );
  LocalContactMatche copyWithCompanion(LocalContactMatchesCompanion data) {
    return LocalContactMatche(
      matchedUserId: data.matchedUserId.present
          ? data.matchedUserId.value
          : this.matchedUserId,
      optionalLocalContactLabel: data.optionalLocalContactLabel.present
          ? data.optionalLocalContactLabel.value
          : this.optionalLocalContactLabel,
      matchedAt: data.matchedAt.present ? data.matchedAt.value : this.matchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalContactMatche(')
          ..write('matchedUserId: $matchedUserId, ')
          ..write('optionalLocalContactLabel: $optionalLocalContactLabel, ')
          ..write('matchedAt: $matchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(matchedUserId, optionalLocalContactLabel, matchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalContactMatche &&
          other.matchedUserId == this.matchedUserId &&
          other.optionalLocalContactLabel == this.optionalLocalContactLabel &&
          other.matchedAt == this.matchedAt);
}

class LocalContactMatchesCompanion extends UpdateCompanion<LocalContactMatche> {
  final Value<String> matchedUserId;
  final Value<String?> optionalLocalContactLabel;
  final Value<DateTime> matchedAt;
  final Value<int> rowid;
  const LocalContactMatchesCompanion({
    this.matchedUserId = const Value.absent(),
    this.optionalLocalContactLabel = const Value.absent(),
    this.matchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalContactMatchesCompanion.insert({
    required String matchedUserId,
    this.optionalLocalContactLabel = const Value.absent(),
    required DateTime matchedAt,
    this.rowid = const Value.absent(),
  }) : matchedUserId = Value(matchedUserId),
       matchedAt = Value(matchedAt);
  static Insertable<LocalContactMatche> custom({
    Expression<String>? matchedUserId,
    Expression<String>? optionalLocalContactLabel,
    Expression<DateTime>? matchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (matchedUserId != null) 'matched_user_id': matchedUserId,
      if (optionalLocalContactLabel != null)
        'optional_local_contact_label': optionalLocalContactLabel,
      if (matchedAt != null) 'matched_at': matchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalContactMatchesCompanion copyWith({
    Value<String>? matchedUserId,
    Value<String?>? optionalLocalContactLabel,
    Value<DateTime>? matchedAt,
    Value<int>? rowid,
  }) {
    return LocalContactMatchesCompanion(
      matchedUserId: matchedUserId ?? this.matchedUserId,
      optionalLocalContactLabel:
          optionalLocalContactLabel ?? this.optionalLocalContactLabel,
      matchedAt: matchedAt ?? this.matchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchedUserId.present) {
      map['matched_user_id'] = Variable<String>(matchedUserId.value);
    }
    if (optionalLocalContactLabel.present) {
      map['optional_local_contact_label'] = Variable<String>(
        optionalLocalContactLabel.value,
      );
    }
    if (matchedAt.present) {
      map['matched_at'] = Variable<DateTime>(matchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalContactMatchesCompanion(')
          ..write('matchedUserId: $matchedUserId, ')
          ..write('optionalLocalContactLabel: $optionalLocalContactLabel, ')
          ..write('matchedAt: $matchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalHypesTable extends LocalHypes
    with TableInfo<$LocalHypesTable, LocalHype> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalHypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipientIdMeta = const VerificationMeta(
    'recipientId',
  );
  @override
  late final GeneratedColumn<String> recipientId = GeneratedColumn<String>(
    'recipient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenAtMeta = const VerificationMeta('seenAt');
  @override
  late final GeneratedColumn<DateTime> seenAt = GeneratedColumn<DateTime>(
    'seen_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    senderId,
    recipientId,
    createdAt,
    seenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_hypes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalHype> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('recipient_id')) {
      context.handle(
        _recipientIdMeta,
        recipientId.isAcceptableOrUnknown(
          data['recipient_id']!,
          _recipientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('seen_at')) {
      context.handle(
        _seenAtMeta,
        seenAt.isAcceptableOrUnknown(data['seen_at']!, _seenAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalHype map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalHype(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      recipientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      seenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}seen_at'],
      ),
    );
  }

  @override
  $LocalHypesTable createAlias(String alias) {
    return $LocalHypesTable(attachedDatabase, alias);
  }
}

class LocalHype extends DataClass implements Insertable<LocalHype> {
  final String id;
  final String senderId;
  final String recipientId;
  final DateTime createdAt;
  final DateTime? seenAt;
  const LocalHype({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.createdAt,
    this.seenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sender_id'] = Variable<String>(senderId);
    map['recipient_id'] = Variable<String>(recipientId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || seenAt != null) {
      map['seen_at'] = Variable<DateTime>(seenAt);
    }
    return map;
  }

  LocalHypesCompanion toCompanion(bool nullToAbsent) {
    return LocalHypesCompanion(
      id: Value(id),
      senderId: Value(senderId),
      recipientId: Value(recipientId),
      createdAt: Value(createdAt),
      seenAt: seenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(seenAt),
    );
  }

  factory LocalHype.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalHype(
      id: serializer.fromJson<String>(json['id']),
      senderId: serializer.fromJson<String>(json['senderId']),
      recipientId: serializer.fromJson<String>(json['recipientId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      seenAt: serializer.fromJson<DateTime?>(json['seenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'senderId': serializer.toJson<String>(senderId),
      'recipientId': serializer.toJson<String>(recipientId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'seenAt': serializer.toJson<DateTime?>(seenAt),
    };
  }

  LocalHype copyWith({
    String? id,
    String? senderId,
    String? recipientId,
    DateTime? createdAt,
    Value<DateTime?> seenAt = const Value.absent(),
  }) => LocalHype(
    id: id ?? this.id,
    senderId: senderId ?? this.senderId,
    recipientId: recipientId ?? this.recipientId,
    createdAt: createdAt ?? this.createdAt,
    seenAt: seenAt.present ? seenAt.value : this.seenAt,
  );
  LocalHype copyWithCompanion(LocalHypesCompanion data) {
    return LocalHype(
      id: data.id.present ? data.id.value : this.id,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      recipientId: data.recipientId.present
          ? data.recipientId.value
          : this.recipientId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      seenAt: data.seenAt.present ? data.seenAt.value : this.seenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalHype(')
          ..write('id: $id, ')
          ..write('senderId: $senderId, ')
          ..write('recipientId: $recipientId, ')
          ..write('createdAt: $createdAt, ')
          ..write('seenAt: $seenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, senderId, recipientId, createdAt, seenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalHype &&
          other.id == this.id &&
          other.senderId == this.senderId &&
          other.recipientId == this.recipientId &&
          other.createdAt == this.createdAt &&
          other.seenAt == this.seenAt);
}

class LocalHypesCompanion extends UpdateCompanion<LocalHype> {
  final Value<String> id;
  final Value<String> senderId;
  final Value<String> recipientId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> seenAt;
  final Value<int> rowid;
  const LocalHypesCompanion({
    this.id = const Value.absent(),
    this.senderId = const Value.absent(),
    this.recipientId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalHypesCompanion.insert({
    required String id,
    required String senderId,
    required String recipientId,
    required DateTime createdAt,
    this.seenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       senderId = Value(senderId),
       recipientId = Value(recipientId),
       createdAt = Value(createdAt);
  static Insertable<LocalHype> custom({
    Expression<String>? id,
    Expression<String>? senderId,
    Expression<String>? recipientId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? seenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (senderId != null) 'sender_id': senderId,
      if (recipientId != null) 'recipient_id': recipientId,
      if (createdAt != null) 'created_at': createdAt,
      if (seenAt != null) 'seen_at': seenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalHypesCompanion copyWith({
    Value<String>? id,
    Value<String>? senderId,
    Value<String>? recipientId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? seenAt,
    Value<int>? rowid,
  }) {
    return LocalHypesCompanion(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      createdAt: createdAt ?? this.createdAt,
      seenAt: seenAt ?? this.seenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (recipientId.present) {
      map['recipient_id'] = Variable<String>(recipientId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (seenAt.present) {
      map['seen_at'] = Variable<DateTime>(seenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalHypesCompanion(')
          ..write('id: $id, ')
          ..write('senderId: $senderId, ')
          ..write('recipientId: $recipientId, ')
          ..write('createdAt: $createdAt, ')
          ..write('seenAt: $seenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSocialSyncStateTable extends LocalSocialSyncState
    with TableInfo<$LocalSocialSyncStateTable, LocalSocialSyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSocialSyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncCursorMeta = const VerificationMeta(
    'syncCursor',
  );
  @override
  late final GeneratedColumn<String> syncCursor = GeneratedColumn<String>(
    'sync_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessfulSyncAtMeta =
      const VerificationMeta('lastSuccessfulSyncAt');
  @override
  late final GeneratedColumn<DateTime> lastSuccessfulSyncAt =
      GeneratedColumn<DateTime>(
        'last_successful_sync_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    syncCursor,
    lastSuccessfulSyncAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_social_sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSocialSyncStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('sync_cursor')) {
      context.handle(
        _syncCursorMeta,
        syncCursor.isAcceptableOrUnknown(data['sync_cursor']!, _syncCursorMeta),
      );
    }
    if (data.containsKey('last_successful_sync_at')) {
      context.handle(
        _lastSuccessfulSyncAtMeta,
        lastSuccessfulSyncAt.isAcceptableOrUnknown(
          data['last_successful_sync_at']!,
          _lastSuccessfulSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LocalSocialSyncStateData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSocialSyncStateData(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      syncCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_cursor'],
      ),
      lastSuccessfulSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_successful_sync_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      ),
    );
  }

  @override
  $LocalSocialSyncStateTable createAlias(String alias) {
    return $LocalSocialSyncStateTable(attachedDatabase, alias);
  }
}

class LocalSocialSyncStateData extends DataClass
    implements Insertable<LocalSocialSyncStateData> {
  final String userId;
  final String? syncCursor;
  final DateTime? lastSuccessfulSyncAt;
  final String? syncStatus;
  const LocalSocialSyncStateData({
    required this.userId,
    this.syncCursor,
    this.lastSuccessfulSyncAt,
    this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || syncCursor != null) {
      map['sync_cursor'] = Variable<String>(syncCursor);
    }
    if (!nullToAbsent || lastSuccessfulSyncAt != null) {
      map['last_successful_sync_at'] = Variable<DateTime>(lastSuccessfulSyncAt);
    }
    if (!nullToAbsent || syncStatus != null) {
      map['sync_status'] = Variable<String>(syncStatus);
    }
    return map;
  }

  LocalSocialSyncStateCompanion toCompanion(bool nullToAbsent) {
    return LocalSocialSyncStateCompanion(
      userId: Value(userId),
      syncCursor: syncCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(syncCursor),
      lastSuccessfulSyncAt: lastSuccessfulSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessfulSyncAt),
      syncStatus: syncStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(syncStatus),
    );
  }

  factory LocalSocialSyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSocialSyncStateData(
      userId: serializer.fromJson<String>(json['userId']),
      syncCursor: serializer.fromJson<String?>(json['syncCursor']),
      lastSuccessfulSyncAt: serializer.fromJson<DateTime?>(
        json['lastSuccessfulSyncAt'],
      ),
      syncStatus: serializer.fromJson<String?>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'syncCursor': serializer.toJson<String?>(syncCursor),
      'lastSuccessfulSyncAt': serializer.toJson<DateTime?>(
        lastSuccessfulSyncAt,
      ),
      'syncStatus': serializer.toJson<String?>(syncStatus),
    };
  }

  LocalSocialSyncStateData copyWith({
    String? userId,
    Value<String?> syncCursor = const Value.absent(),
    Value<DateTime?> lastSuccessfulSyncAt = const Value.absent(),
    Value<String?> syncStatus = const Value.absent(),
  }) => LocalSocialSyncStateData(
    userId: userId ?? this.userId,
    syncCursor: syncCursor.present ? syncCursor.value : this.syncCursor,
    lastSuccessfulSyncAt: lastSuccessfulSyncAt.present
        ? lastSuccessfulSyncAt.value
        : this.lastSuccessfulSyncAt,
    syncStatus: syncStatus.present ? syncStatus.value : this.syncStatus,
  );
  LocalSocialSyncStateData copyWithCompanion(
    LocalSocialSyncStateCompanion data,
  ) {
    return LocalSocialSyncStateData(
      userId: data.userId.present ? data.userId.value : this.userId,
      syncCursor: data.syncCursor.present
          ? data.syncCursor.value
          : this.syncCursor,
      lastSuccessfulSyncAt: data.lastSuccessfulSyncAt.present
          ? data.lastSuccessfulSyncAt.value
          : this.lastSuccessfulSyncAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSocialSyncStateData(')
          ..write('userId: $userId, ')
          ..write('syncCursor: $syncCursor, ')
          ..write('lastSuccessfulSyncAt: $lastSuccessfulSyncAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, syncCursor, lastSuccessfulSyncAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSocialSyncStateData &&
          other.userId == this.userId &&
          other.syncCursor == this.syncCursor &&
          other.lastSuccessfulSyncAt == this.lastSuccessfulSyncAt &&
          other.syncStatus == this.syncStatus);
}

class LocalSocialSyncStateCompanion
    extends UpdateCompanion<LocalSocialSyncStateData> {
  final Value<String> userId;
  final Value<String?> syncCursor;
  final Value<DateTime?> lastSuccessfulSyncAt;
  final Value<String?> syncStatus;
  final Value<int> rowid;
  const LocalSocialSyncStateCompanion({
    this.userId = const Value.absent(),
    this.syncCursor = const Value.absent(),
    this.lastSuccessfulSyncAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSocialSyncStateCompanion.insert({
    required String userId,
    this.syncCursor = const Value.absent(),
    this.lastSuccessfulSyncAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<LocalSocialSyncStateData> custom({
    Expression<String>? userId,
    Expression<String>? syncCursor,
    Expression<DateTime>? lastSuccessfulSyncAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (syncCursor != null) 'sync_cursor': syncCursor,
      if (lastSuccessfulSyncAt != null)
        'last_successful_sync_at': lastSuccessfulSyncAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSocialSyncStateCompanion copyWith({
    Value<String>? userId,
    Value<String?>? syncCursor,
    Value<DateTime?>? lastSuccessfulSyncAt,
    Value<String?>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalSocialSyncStateCompanion(
      userId: userId ?? this.userId,
      syncCursor: syncCursor ?? this.syncCursor,
      lastSuccessfulSyncAt: lastSuccessfulSyncAt ?? this.lastSuccessfulSyncAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (syncCursor.present) {
      map['sync_cursor'] = Variable<String>(syncCursor.value);
    }
    if (lastSuccessfulSyncAt.present) {
      map['last_successful_sync_at'] = Variable<DateTime>(
        lastSuccessfulSyncAt.value,
      );
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSocialSyncStateCompanion(')
          ..write('userId: $userId, ')
          ..write('syncCursor: $syncCursor, ')
          ..write('lastSuccessfulSyncAt: $lastSuccessfulSyncAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMessageAttachmentsTable extends LocalMessageAttachments
    with TableInfo<$LocalMessageAttachmentsTable, LocalMessageAttachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMessageAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadIntentIdMeta = const VerificationMeta(
    'uploadIntentId',
  );
  @override
  late final GeneratedColumn<String> uploadIntentId = GeneratedColumn<String>(
    'upload_intent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localMessageIdMeta = const VerificationMeta(
    'localMessageId',
  );
  @override
  late final GeneratedColumn<String> localMessageId = GeneratedColumn<String>(
    'local_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverMessageIdMeta = const VerificationMeta(
    'serverMessageId',
  );
  @override
  late final GeneratedColumn<String> serverMessageId = GeneratedColumn<String>(
    'server_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attachmentKindMeta = const VerificationMeta(
    'attachmentKind',
  );
  @override
  late final GeneratedColumn<String> attachmentKind = GeneratedColumn<String>(
    'attachment_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storageBucketMeta = const VerificationMeta(
    'storageBucket',
  );
  @override
  late final GeneratedColumn<String> storageBucket = GeneratedColumn<String>(
    'storage_bucket',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('chat-media'),
  );
  static const VerificationMeta _storagePathMeta = const VerificationMeta(
    'storagePath',
  );
  @override
  late final GeneratedColumn<String> storagePath = GeneratedColumn<String>(
    'storage_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localThumbnailPathMeta =
      const VerificationMeta('localThumbnailPath');
  @override
  late final GeneratedColumn<String> localThumbnailPath =
      GeneratedColumn<String>(
        'local_thumbnail_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalFilenameMeta = const VerificationMeta(
    'originalFilename',
  );
  @override
  late final GeneratedColumn<String> originalFilename = GeneratedColumn<String>(
    'original_filename',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uploadStatusMeta = const VerificationMeta(
    'uploadStatus',
  );
  @override
  late final GeneratedColumn<String> uploadStatus = GeneratedColumn<String>(
    'upload_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadProgressMeta = const VerificationMeta(
    'uploadProgress',
  );
  @override
  late final GeneratedColumn<double> uploadProgress = GeneratedColumn<double>(
    'upload_progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _downloadStatusMeta = const VerificationMeta(
    'downloadStatus',
  );
  @override
  late final GeneratedColumn<String> downloadStatus = GeneratedColumn<String>(
    'download_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failureCodeMeta = const VerificationMeta(
    'failureCode',
  );
  @override
  late final GeneratedColumn<String> failureCode = GeneratedColumn<String>(
    'failure_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    serverId,
    uploadIntentId,
    localMessageId,
    serverMessageId,
    conversationId,
    attachmentKind,
    storageBucket,
    storagePath,
    thumbnailPath,
    localFilePath,
    localThumbnailPath,
    mimeType,
    originalFilename,
    fileSize,
    width,
    height,
    durationMs,
    sortOrder,
    uploadStatus,
    uploadProgress,
    downloadStatus,
    failureCode,
    serverUpdatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_message_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMessageAttachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('upload_intent_id')) {
      context.handle(
        _uploadIntentIdMeta,
        uploadIntentId.isAcceptableOrUnknown(
          data['upload_intent_id']!,
          _uploadIntentIdMeta,
        ),
      );
    }
    if (data.containsKey('local_message_id')) {
      context.handle(
        _localMessageIdMeta,
        localMessageId.isAcceptableOrUnknown(
          data['local_message_id']!,
          _localMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localMessageIdMeta);
    }
    if (data.containsKey('server_message_id')) {
      context.handle(
        _serverMessageIdMeta,
        serverMessageId.isAcceptableOrUnknown(
          data['server_message_id']!,
          _serverMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('attachment_kind')) {
      context.handle(
        _attachmentKindMeta,
        attachmentKind.isAcceptableOrUnknown(
          data['attachment_kind']!,
          _attachmentKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attachmentKindMeta);
    }
    if (data.containsKey('storage_bucket')) {
      context.handle(
        _storageBucketMeta,
        storageBucket.isAcceptableOrUnknown(
          data['storage_bucket']!,
          _storageBucketMeta,
        ),
      );
    }
    if (data.containsKey('storage_path')) {
      context.handle(
        _storagePathMeta,
        storagePath.isAcceptableOrUnknown(
          data['storage_path']!,
          _storagePathMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    }
    if (data.containsKey('local_thumbnail_path')) {
      context.handle(
        _localThumbnailPathMeta,
        localThumbnailPath.isAcceptableOrUnknown(
          data['local_thumbnail_path']!,
          _localThumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('original_filename')) {
      context.handle(
        _originalFilenameMeta,
        originalFilename.isAcceptableOrUnknown(
          data['original_filename']!,
          _originalFilenameMeta,
        ),
      );
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('upload_status')) {
      context.handle(
        _uploadStatusMeta,
        uploadStatus.isAcceptableOrUnknown(
          data['upload_status']!,
          _uploadStatusMeta,
        ),
      );
    }
    if (data.containsKey('upload_progress')) {
      context.handle(
        _uploadProgressMeta,
        uploadProgress.isAcceptableOrUnknown(
          data['upload_progress']!,
          _uploadProgressMeta,
        ),
      );
    }
    if (data.containsKey('download_status')) {
      context.handle(
        _downloadStatusMeta,
        downloadStatus.isAcceptableOrUnknown(
          data['download_status']!,
          _downloadStatusMeta,
        ),
      );
    }
    if (data.containsKey('failure_code')) {
      context.handle(
        _failureCodeMeta,
        failureCode.isAcceptableOrUnknown(
          data['failure_code']!,
          _failureCodeMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  LocalMessageAttachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMessageAttachment(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      uploadIntentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_intent_id'],
      ),
      localMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_message_id'],
      )!,
      serverMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_message_id'],
      ),
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      attachmentKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_kind'],
      )!,
      storageBucket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storage_bucket'],
      )!,
      storagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storage_path'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      ),
      localThumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_thumbnail_path'],
      ),
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      originalFilename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_filename'],
      ),
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      uploadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_status'],
      ),
      uploadProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}upload_progress'],
      )!,
      downloadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_status'],
      ),
      failureCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_code'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $LocalMessageAttachmentsTable createAlias(String alias) {
    return $LocalMessageAttachmentsTable(attachedDatabase, alias);
  }
}

class LocalMessageAttachment extends DataClass
    implements Insertable<LocalMessageAttachment> {
  final String localId;
  final String? serverId;
  final String? uploadIntentId;
  final String localMessageId;
  final String? serverMessageId;
  final String conversationId;
  final String attachmentKind;
  final String storageBucket;
  final String? storagePath;
  final String? thumbnailPath;
  final String? localFilePath;
  final String? localThumbnailPath;
  final String? mimeType;
  final String? originalFilename;
  final int? fileSize;
  final int? width;
  final int? height;
  final int? durationMs;
  final int sortOrder;
  final String? uploadStatus;
  final double uploadProgress;
  final String? downloadStatus;
  final String? failureCode;
  final DateTime? serverUpdatedAt;
  final DateTime? deletedAt;
  const LocalMessageAttachment({
    required this.localId,
    this.serverId,
    this.uploadIntentId,
    required this.localMessageId,
    this.serverMessageId,
    required this.conversationId,
    required this.attachmentKind,
    required this.storageBucket,
    this.storagePath,
    this.thumbnailPath,
    this.localFilePath,
    this.localThumbnailPath,
    this.mimeType,
    this.originalFilename,
    this.fileSize,
    this.width,
    this.height,
    this.durationMs,
    required this.sortOrder,
    this.uploadStatus,
    required this.uploadProgress,
    this.downloadStatus,
    this.failureCode,
    this.serverUpdatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<String>(localId);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || uploadIntentId != null) {
      map['upload_intent_id'] = Variable<String>(uploadIntentId);
    }
    map['local_message_id'] = Variable<String>(localMessageId);
    if (!nullToAbsent || serverMessageId != null) {
      map['server_message_id'] = Variable<String>(serverMessageId);
    }
    map['conversation_id'] = Variable<String>(conversationId);
    map['attachment_kind'] = Variable<String>(attachmentKind);
    map['storage_bucket'] = Variable<String>(storageBucket);
    if (!nullToAbsent || storagePath != null) {
      map['storage_path'] = Variable<String>(storagePath);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    if (!nullToAbsent || localFilePath != null) {
      map['local_file_path'] = Variable<String>(localFilePath);
    }
    if (!nullToAbsent || localThumbnailPath != null) {
      map['local_thumbnail_path'] = Variable<String>(localThumbnailPath);
    }
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || originalFilename != null) {
      map['original_filename'] = Variable<String>(originalFilename);
    }
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || uploadStatus != null) {
      map['upload_status'] = Variable<String>(uploadStatus);
    }
    map['upload_progress'] = Variable<double>(uploadProgress);
    if (!nullToAbsent || downloadStatus != null) {
      map['download_status'] = Variable<String>(downloadStatus);
    }
    if (!nullToAbsent || failureCode != null) {
      map['failure_code'] = Variable<String>(failureCode);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalMessageAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return LocalMessageAttachmentsCompanion(
      localId: Value(localId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      uploadIntentId: uploadIntentId == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadIntentId),
      localMessageId: Value(localMessageId),
      serverMessageId: serverMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverMessageId),
      conversationId: Value(conversationId),
      attachmentKind: Value(attachmentKind),
      storageBucket: Value(storageBucket),
      storagePath: storagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(storagePath),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      localFilePath: localFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localFilePath),
      localThumbnailPath: localThumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localThumbnailPath),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      originalFilename: originalFilename == null && nullToAbsent
          ? const Value.absent()
          : Value(originalFilename),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      sortOrder: Value(sortOrder),
      uploadStatus: uploadStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadStatus),
      uploadProgress: Value(uploadProgress),
      downloadStatus: downloadStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(downloadStatus),
      failureCode: failureCode == null && nullToAbsent
          ? const Value.absent()
          : Value(failureCode),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalMessageAttachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMessageAttachment(
      localId: serializer.fromJson<String>(json['localId']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      uploadIntentId: serializer.fromJson<String?>(json['uploadIntentId']),
      localMessageId: serializer.fromJson<String>(json['localMessageId']),
      serverMessageId: serializer.fromJson<String?>(json['serverMessageId']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      attachmentKind: serializer.fromJson<String>(json['attachmentKind']),
      storageBucket: serializer.fromJson<String>(json['storageBucket']),
      storagePath: serializer.fromJson<String?>(json['storagePath']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      localFilePath: serializer.fromJson<String?>(json['localFilePath']),
      localThumbnailPath: serializer.fromJson<String?>(
        json['localThumbnailPath'],
      ),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      originalFilename: serializer.fromJson<String?>(json['originalFilename']),
      fileSize: serializer.fromJson<int?>(json['fileSize']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      uploadStatus: serializer.fromJson<String?>(json['uploadStatus']),
      uploadProgress: serializer.fromJson<double>(json['uploadProgress']),
      downloadStatus: serializer.fromJson<String?>(json['downloadStatus']),
      failureCode: serializer.fromJson<String?>(json['failureCode']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<String>(localId),
      'serverId': serializer.toJson<String?>(serverId),
      'uploadIntentId': serializer.toJson<String?>(uploadIntentId),
      'localMessageId': serializer.toJson<String>(localMessageId),
      'serverMessageId': serializer.toJson<String?>(serverMessageId),
      'conversationId': serializer.toJson<String>(conversationId),
      'attachmentKind': serializer.toJson<String>(attachmentKind),
      'storageBucket': serializer.toJson<String>(storageBucket),
      'storagePath': serializer.toJson<String?>(storagePath),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'localFilePath': serializer.toJson<String?>(localFilePath),
      'localThumbnailPath': serializer.toJson<String?>(localThumbnailPath),
      'mimeType': serializer.toJson<String?>(mimeType),
      'originalFilename': serializer.toJson<String?>(originalFilename),
      'fileSize': serializer.toJson<int?>(fileSize),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'durationMs': serializer.toJson<int?>(durationMs),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'uploadStatus': serializer.toJson<String?>(uploadStatus),
      'uploadProgress': serializer.toJson<double>(uploadProgress),
      'downloadStatus': serializer.toJson<String?>(downloadStatus),
      'failureCode': serializer.toJson<String?>(failureCode),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalMessageAttachment copyWith({
    String? localId,
    Value<String?> serverId = const Value.absent(),
    Value<String?> uploadIntentId = const Value.absent(),
    String? localMessageId,
    Value<String?> serverMessageId = const Value.absent(),
    String? conversationId,
    String? attachmentKind,
    String? storageBucket,
    Value<String?> storagePath = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    Value<String?> localFilePath = const Value.absent(),
    Value<String?> localThumbnailPath = const Value.absent(),
    Value<String?> mimeType = const Value.absent(),
    Value<String?> originalFilename = const Value.absent(),
    Value<int?> fileSize = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    int? sortOrder,
    Value<String?> uploadStatus = const Value.absent(),
    double? uploadProgress,
    Value<String?> downloadStatus = const Value.absent(),
    Value<String?> failureCode = const Value.absent(),
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalMessageAttachment(
    localId: localId ?? this.localId,
    serverId: serverId.present ? serverId.value : this.serverId,
    uploadIntentId: uploadIntentId.present
        ? uploadIntentId.value
        : this.uploadIntentId,
    localMessageId: localMessageId ?? this.localMessageId,
    serverMessageId: serverMessageId.present
        ? serverMessageId.value
        : this.serverMessageId,
    conversationId: conversationId ?? this.conversationId,
    attachmentKind: attachmentKind ?? this.attachmentKind,
    storageBucket: storageBucket ?? this.storageBucket,
    storagePath: storagePath.present ? storagePath.value : this.storagePath,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    localFilePath: localFilePath.present
        ? localFilePath.value
        : this.localFilePath,
    localThumbnailPath: localThumbnailPath.present
        ? localThumbnailPath.value
        : this.localThumbnailPath,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    originalFilename: originalFilename.present
        ? originalFilename.value
        : this.originalFilename,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    sortOrder: sortOrder ?? this.sortOrder,
    uploadStatus: uploadStatus.present ? uploadStatus.value : this.uploadStatus,
    uploadProgress: uploadProgress ?? this.uploadProgress,
    downloadStatus: downloadStatus.present
        ? downloadStatus.value
        : this.downloadStatus,
    failureCode: failureCode.present ? failureCode.value : this.failureCode,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalMessageAttachment copyWithCompanion(
    LocalMessageAttachmentsCompanion data,
  ) {
    return LocalMessageAttachment(
      localId: data.localId.present ? data.localId.value : this.localId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      uploadIntentId: data.uploadIntentId.present
          ? data.uploadIntentId.value
          : this.uploadIntentId,
      localMessageId: data.localMessageId.present
          ? data.localMessageId.value
          : this.localMessageId,
      serverMessageId: data.serverMessageId.present
          ? data.serverMessageId.value
          : this.serverMessageId,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      attachmentKind: data.attachmentKind.present
          ? data.attachmentKind.value
          : this.attachmentKind,
      storageBucket: data.storageBucket.present
          ? data.storageBucket.value
          : this.storageBucket,
      storagePath: data.storagePath.present
          ? data.storagePath.value
          : this.storagePath,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      localThumbnailPath: data.localThumbnailPath.present
          ? data.localThumbnailPath.value
          : this.localThumbnailPath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      originalFilename: data.originalFilename.present
          ? data.originalFilename.value
          : this.originalFilename,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      uploadStatus: data.uploadStatus.present
          ? data.uploadStatus.value
          : this.uploadStatus,
      uploadProgress: data.uploadProgress.present
          ? data.uploadProgress.value
          : this.uploadProgress,
      downloadStatus: data.downloadStatus.present
          ? data.downloadStatus.value
          : this.downloadStatus,
      failureCode: data.failureCode.present
          ? data.failureCode.value
          : this.failureCode,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessageAttachment(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('uploadIntentId: $uploadIntentId, ')
          ..write('localMessageId: $localMessageId, ')
          ..write('serverMessageId: $serverMessageId, ')
          ..write('conversationId: $conversationId, ')
          ..write('attachmentKind: $attachmentKind, ')
          ..write('storageBucket: $storageBucket, ')
          ..write('storagePath: $storagePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('localThumbnailPath: $localThumbnailPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('originalFilename: $originalFilename, ')
          ..write('fileSize: $fileSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('uploadProgress: $uploadProgress, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('failureCode: $failureCode, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    localId,
    serverId,
    uploadIntentId,
    localMessageId,
    serverMessageId,
    conversationId,
    attachmentKind,
    storageBucket,
    storagePath,
    thumbnailPath,
    localFilePath,
    localThumbnailPath,
    mimeType,
    originalFilename,
    fileSize,
    width,
    height,
    durationMs,
    sortOrder,
    uploadStatus,
    uploadProgress,
    downloadStatus,
    failureCode,
    serverUpdatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMessageAttachment &&
          other.localId == this.localId &&
          other.serverId == this.serverId &&
          other.uploadIntentId == this.uploadIntentId &&
          other.localMessageId == this.localMessageId &&
          other.serverMessageId == this.serverMessageId &&
          other.conversationId == this.conversationId &&
          other.attachmentKind == this.attachmentKind &&
          other.storageBucket == this.storageBucket &&
          other.storagePath == this.storagePath &&
          other.thumbnailPath == this.thumbnailPath &&
          other.localFilePath == this.localFilePath &&
          other.localThumbnailPath == this.localThumbnailPath &&
          other.mimeType == this.mimeType &&
          other.originalFilename == this.originalFilename &&
          other.fileSize == this.fileSize &&
          other.width == this.width &&
          other.height == this.height &&
          other.durationMs == this.durationMs &&
          other.sortOrder == this.sortOrder &&
          other.uploadStatus == this.uploadStatus &&
          other.uploadProgress == this.uploadProgress &&
          other.downloadStatus == this.downloadStatus &&
          other.failureCode == this.failureCode &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalMessageAttachmentsCompanion
    extends UpdateCompanion<LocalMessageAttachment> {
  final Value<String> localId;
  final Value<String?> serverId;
  final Value<String?> uploadIntentId;
  final Value<String> localMessageId;
  final Value<String?> serverMessageId;
  final Value<String> conversationId;
  final Value<String> attachmentKind;
  final Value<String> storageBucket;
  final Value<String?> storagePath;
  final Value<String?> thumbnailPath;
  final Value<String?> localFilePath;
  final Value<String?> localThumbnailPath;
  final Value<String?> mimeType;
  final Value<String?> originalFilename;
  final Value<int?> fileSize;
  final Value<int?> width;
  final Value<int?> height;
  final Value<int?> durationMs;
  final Value<int> sortOrder;
  final Value<String?> uploadStatus;
  final Value<double> uploadProgress;
  final Value<String?> downloadStatus;
  final Value<String?> failureCode;
  final Value<DateTime?> serverUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalMessageAttachmentsCompanion({
    this.localId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.uploadIntentId = const Value.absent(),
    this.localMessageId = const Value.absent(),
    this.serverMessageId = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.attachmentKind = const Value.absent(),
    this.storageBucket = const Value.absent(),
    this.storagePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.localThumbnailPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.originalFilename = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.uploadProgress = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.failureCode = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMessageAttachmentsCompanion.insert({
    required String localId,
    this.serverId = const Value.absent(),
    this.uploadIntentId = const Value.absent(),
    required String localMessageId,
    this.serverMessageId = const Value.absent(),
    required String conversationId,
    required String attachmentKind,
    this.storageBucket = const Value.absent(),
    this.storagePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.localThumbnailPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.originalFilename = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.uploadProgress = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.failureCode = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : localId = Value(localId),
       localMessageId = Value(localMessageId),
       conversationId = Value(conversationId),
       attachmentKind = Value(attachmentKind);
  static Insertable<LocalMessageAttachment> custom({
    Expression<String>? localId,
    Expression<String>? serverId,
    Expression<String>? uploadIntentId,
    Expression<String>? localMessageId,
    Expression<String>? serverMessageId,
    Expression<String>? conversationId,
    Expression<String>? attachmentKind,
    Expression<String>? storageBucket,
    Expression<String>? storagePath,
    Expression<String>? thumbnailPath,
    Expression<String>? localFilePath,
    Expression<String>? localThumbnailPath,
    Expression<String>? mimeType,
    Expression<String>? originalFilename,
    Expression<int>? fileSize,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? durationMs,
    Expression<int>? sortOrder,
    Expression<String>? uploadStatus,
    Expression<double>? uploadProgress,
    Expression<String>? downloadStatus,
    Expression<String>? failureCode,
    Expression<DateTime>? serverUpdatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (serverId != null) 'server_id': serverId,
      if (uploadIntentId != null) 'upload_intent_id': uploadIntentId,
      if (localMessageId != null) 'local_message_id': localMessageId,
      if (serverMessageId != null) 'server_message_id': serverMessageId,
      if (conversationId != null) 'conversation_id': conversationId,
      if (attachmentKind != null) 'attachment_kind': attachmentKind,
      if (storageBucket != null) 'storage_bucket': storageBucket,
      if (storagePath != null) 'storage_path': storagePath,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (localThumbnailPath != null)
        'local_thumbnail_path': localThumbnailPath,
      if (mimeType != null) 'mime_type': mimeType,
      if (originalFilename != null) 'original_filename': originalFilename,
      if (fileSize != null) 'file_size': fileSize,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (uploadStatus != null) 'upload_status': uploadStatus,
      if (uploadProgress != null) 'upload_progress': uploadProgress,
      if (downloadStatus != null) 'download_status': downloadStatus,
      if (failureCode != null) 'failure_code': failureCode,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMessageAttachmentsCompanion copyWith({
    Value<String>? localId,
    Value<String?>? serverId,
    Value<String?>? uploadIntentId,
    Value<String>? localMessageId,
    Value<String?>? serverMessageId,
    Value<String>? conversationId,
    Value<String>? attachmentKind,
    Value<String>? storageBucket,
    Value<String?>? storagePath,
    Value<String?>? thumbnailPath,
    Value<String?>? localFilePath,
    Value<String?>? localThumbnailPath,
    Value<String?>? mimeType,
    Value<String?>? originalFilename,
    Value<int?>? fileSize,
    Value<int?>? width,
    Value<int?>? height,
    Value<int?>? durationMs,
    Value<int>? sortOrder,
    Value<String?>? uploadStatus,
    Value<double>? uploadProgress,
    Value<String?>? downloadStatus,
    Value<String?>? failureCode,
    Value<DateTime?>? serverUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return LocalMessageAttachmentsCompanion(
      localId: localId ?? this.localId,
      serverId: serverId ?? this.serverId,
      uploadIntentId: uploadIntentId ?? this.uploadIntentId,
      localMessageId: localMessageId ?? this.localMessageId,
      serverMessageId: serverMessageId ?? this.serverMessageId,
      conversationId: conversationId ?? this.conversationId,
      attachmentKind: attachmentKind ?? this.attachmentKind,
      storageBucket: storageBucket ?? this.storageBucket,
      storagePath: storagePath ?? this.storagePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      localFilePath: localFilePath ?? this.localFilePath,
      localThumbnailPath: localThumbnailPath ?? this.localThumbnailPath,
      mimeType: mimeType ?? this.mimeType,
      originalFilename: originalFilename ?? this.originalFilename,
      fileSize: fileSize ?? this.fileSize,
      width: width ?? this.width,
      height: height ?? this.height,
      durationMs: durationMs ?? this.durationMs,
      sortOrder: sortOrder ?? this.sortOrder,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      failureCode: failureCode ?? this.failureCode,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (uploadIntentId.present) {
      map['upload_intent_id'] = Variable<String>(uploadIntentId.value);
    }
    if (localMessageId.present) {
      map['local_message_id'] = Variable<String>(localMessageId.value);
    }
    if (serverMessageId.present) {
      map['server_message_id'] = Variable<String>(serverMessageId.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (attachmentKind.present) {
      map['attachment_kind'] = Variable<String>(attachmentKind.value);
    }
    if (storageBucket.present) {
      map['storage_bucket'] = Variable<String>(storageBucket.value);
    }
    if (storagePath.present) {
      map['storage_path'] = Variable<String>(storagePath.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (localThumbnailPath.present) {
      map['local_thumbnail_path'] = Variable<String>(localThumbnailPath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (originalFilename.present) {
      map['original_filename'] = Variable<String>(originalFilename.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (uploadStatus.present) {
      map['upload_status'] = Variable<String>(uploadStatus.value);
    }
    if (uploadProgress.present) {
      map['upload_progress'] = Variable<double>(uploadProgress.value);
    }
    if (downloadStatus.present) {
      map['download_status'] = Variable<String>(downloadStatus.value);
    }
    if (failureCode.present) {
      map['failure_code'] = Variable<String>(failureCode.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessageAttachmentsCompanion(')
          ..write('localId: $localId, ')
          ..write('serverId: $serverId, ')
          ..write('uploadIntentId: $uploadIntentId, ')
          ..write('localMessageId: $localMessageId, ')
          ..write('serverMessageId: $serverMessageId, ')
          ..write('conversationId: $conversationId, ')
          ..write('attachmentKind: $attachmentKind, ')
          ..write('storageBucket: $storageBucket, ')
          ..write('storagePath: $storagePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('localThumbnailPath: $localThumbnailPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('originalFilename: $originalFilename, ')
          ..write('fileSize: $fileSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('durationMs: $durationMs, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('uploadProgress: $uploadProgress, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('failureCode: $failureCode, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupPermissionsTable extends LocalGroupPermissions
    with TableInfo<$LocalGroupPermissionsTable, LocalGroupPermission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupPermissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membersCanSendMessagesMeta =
      const VerificationMeta('membersCanSendMessages');
  @override
  late final GeneratedColumn<bool> membersCanSendMessages =
      GeneratedColumn<bool>(
        'members_can_send_messages',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("members_can_send_messages" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _membersCanSendMediaMeta =
      const VerificationMeta('membersCanSendMedia');
  @override
  late final GeneratedColumn<bool> membersCanSendMedia = GeneratedColumn<bool>(
    'members_can_send_media',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("members_can_send_media" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _membersCanAddMembersMeta =
      const VerificationMeta('membersCanAddMembers');
  @override
  late final GeneratedColumn<bool> membersCanAddMembers = GeneratedColumn<bool>(
    'members_can_add_members',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("members_can_add_members" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _membersCanEditGroupInfoMeta =
      const VerificationMeta('membersCanEditGroupInfo');
  @override
  late final GeneratedColumn<bool> membersCanEditGroupInfo =
      GeneratedColumn<bool>(
        'members_can_edit_group_info',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("members_can_edit_group_info" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _membersCanCreateInvitesMeta =
      const VerificationMeta('membersCanCreateInvites');
  @override
  late final GeneratedColumn<bool> membersCanCreateInvites =
      GeneratedColumn<bool>(
        'members_can_create_invites',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("members_can_create_invites" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _joinApprovalRequiredMeta =
      const VerificationMeta('joinApprovalRequired');
  @override
  late final GeneratedColumn<bool> joinApprovalRequired = GeneratedColumn<bool>(
    'join_approval_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("join_approval_required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _moderatorsCanRemoveMessagesMeta =
      const VerificationMeta('moderatorsCanRemoveMessages');
  @override
  late final GeneratedColumn<bool> moderatorsCanRemoveMessages =
      GeneratedColumn<bool>(
        'moderators_can_remove_messages',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("moderators_can_remove_messages" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _moderatorsCanPinMessagesMeta =
      const VerificationMeta('moderatorsCanPinMessages');
  @override
  late final GeneratedColumn<bool> moderatorsCanPinMessages =
      GeneratedColumn<bool>(
        'moderators_can_pin_messages',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("moderators_can_pin_messages" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _moderatorsCanApproveRequestsMeta =
      const VerificationMeta('moderatorsCanApproveRequests');
  @override
  late final GeneratedColumn<bool> moderatorsCanApproveRequests =
      GeneratedColumn<bool>(
        'moderators_can_approve_requests',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("moderators_can_approve_requests" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    conversationId,
    membersCanSendMessages,
    membersCanSendMedia,
    membersCanAddMembers,
    membersCanEditGroupInfo,
    membersCanCreateInvites,
    joinApprovalRequired,
    moderatorsCanRemoveMessages,
    moderatorsCanPinMessages,
    moderatorsCanApproveRequests,
    version,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_group_permissions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGroupPermission> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('members_can_send_messages')) {
      context.handle(
        _membersCanSendMessagesMeta,
        membersCanSendMessages.isAcceptableOrUnknown(
          data['members_can_send_messages']!,
          _membersCanSendMessagesMeta,
        ),
      );
    }
    if (data.containsKey('members_can_send_media')) {
      context.handle(
        _membersCanSendMediaMeta,
        membersCanSendMedia.isAcceptableOrUnknown(
          data['members_can_send_media']!,
          _membersCanSendMediaMeta,
        ),
      );
    }
    if (data.containsKey('members_can_add_members')) {
      context.handle(
        _membersCanAddMembersMeta,
        membersCanAddMembers.isAcceptableOrUnknown(
          data['members_can_add_members']!,
          _membersCanAddMembersMeta,
        ),
      );
    }
    if (data.containsKey('members_can_edit_group_info')) {
      context.handle(
        _membersCanEditGroupInfoMeta,
        membersCanEditGroupInfo.isAcceptableOrUnknown(
          data['members_can_edit_group_info']!,
          _membersCanEditGroupInfoMeta,
        ),
      );
    }
    if (data.containsKey('members_can_create_invites')) {
      context.handle(
        _membersCanCreateInvitesMeta,
        membersCanCreateInvites.isAcceptableOrUnknown(
          data['members_can_create_invites']!,
          _membersCanCreateInvitesMeta,
        ),
      );
    }
    if (data.containsKey('join_approval_required')) {
      context.handle(
        _joinApprovalRequiredMeta,
        joinApprovalRequired.isAcceptableOrUnknown(
          data['join_approval_required']!,
          _joinApprovalRequiredMeta,
        ),
      );
    }
    if (data.containsKey('moderators_can_remove_messages')) {
      context.handle(
        _moderatorsCanRemoveMessagesMeta,
        moderatorsCanRemoveMessages.isAcceptableOrUnknown(
          data['moderators_can_remove_messages']!,
          _moderatorsCanRemoveMessagesMeta,
        ),
      );
    }
    if (data.containsKey('moderators_can_pin_messages')) {
      context.handle(
        _moderatorsCanPinMessagesMeta,
        moderatorsCanPinMessages.isAcceptableOrUnknown(
          data['moderators_can_pin_messages']!,
          _moderatorsCanPinMessagesMeta,
        ),
      );
    }
    if (data.containsKey('moderators_can_approve_requests')) {
      context.handle(
        _moderatorsCanApproveRequestsMeta,
        moderatorsCanApproveRequests.isAcceptableOrUnknown(
          data['moderators_can_approve_requests']!,
          _moderatorsCanApproveRequestsMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {conversationId};
  @override
  LocalGroupPermission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupPermission(
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      membersCanSendMessages: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}members_can_send_messages'],
      )!,
      membersCanSendMedia: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}members_can_send_media'],
      )!,
      membersCanAddMembers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}members_can_add_members'],
      )!,
      membersCanEditGroupInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}members_can_edit_group_info'],
      )!,
      membersCanCreateInvites: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}members_can_create_invites'],
      )!,
      joinApprovalRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}join_approval_required'],
      )!,
      moderatorsCanRemoveMessages: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}moderators_can_remove_messages'],
      )!,
      moderatorsCanPinMessages: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}moderators_can_pin_messages'],
      )!,
      moderatorsCanApproveRequests: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}moderators_can_approve_requests'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $LocalGroupPermissionsTable createAlias(String alias) {
    return $LocalGroupPermissionsTable(attachedDatabase, alias);
  }
}

class LocalGroupPermission extends DataClass
    implements Insertable<LocalGroupPermission> {
  final String conversationId;
  final bool membersCanSendMessages;
  final bool membersCanSendMedia;
  final bool membersCanAddMembers;
  final bool membersCanEditGroupInfo;
  final bool membersCanCreateInvites;
  final bool joinApprovalRequired;
  final bool moderatorsCanRemoveMessages;
  final bool moderatorsCanPinMessages;
  final bool moderatorsCanApproveRequests;
  final int version;
  final DateTime? serverUpdatedAt;
  const LocalGroupPermission({
    required this.conversationId,
    required this.membersCanSendMessages,
    required this.membersCanSendMedia,
    required this.membersCanAddMembers,
    required this.membersCanEditGroupInfo,
    required this.membersCanCreateInvites,
    required this.joinApprovalRequired,
    required this.moderatorsCanRemoveMessages,
    required this.moderatorsCanPinMessages,
    required this.moderatorsCanApproveRequests,
    required this.version,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['conversation_id'] = Variable<String>(conversationId);
    map['members_can_send_messages'] = Variable<bool>(membersCanSendMessages);
    map['members_can_send_media'] = Variable<bool>(membersCanSendMedia);
    map['members_can_add_members'] = Variable<bool>(membersCanAddMembers);
    map['members_can_edit_group_info'] = Variable<bool>(
      membersCanEditGroupInfo,
    );
    map['members_can_create_invites'] = Variable<bool>(membersCanCreateInvites);
    map['join_approval_required'] = Variable<bool>(joinApprovalRequired);
    map['moderators_can_remove_messages'] = Variable<bool>(
      moderatorsCanRemoveMessages,
    );
    map['moderators_can_pin_messages'] = Variable<bool>(
      moderatorsCanPinMessages,
    );
    map['moderators_can_approve_requests'] = Variable<bool>(
      moderatorsCanApproveRequests,
    );
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  LocalGroupPermissionsCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupPermissionsCompanion(
      conversationId: Value(conversationId),
      membersCanSendMessages: Value(membersCanSendMessages),
      membersCanSendMedia: Value(membersCanSendMedia),
      membersCanAddMembers: Value(membersCanAddMembers),
      membersCanEditGroupInfo: Value(membersCanEditGroupInfo),
      membersCanCreateInvites: Value(membersCanCreateInvites),
      joinApprovalRequired: Value(joinApprovalRequired),
      moderatorsCanRemoveMessages: Value(moderatorsCanRemoveMessages),
      moderatorsCanPinMessages: Value(moderatorsCanPinMessages),
      moderatorsCanApproveRequests: Value(moderatorsCanApproveRequests),
      version: Value(version),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory LocalGroupPermission.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupPermission(
      conversationId: serializer.fromJson<String>(json['conversationId']),
      membersCanSendMessages: serializer.fromJson<bool>(
        json['membersCanSendMessages'],
      ),
      membersCanSendMedia: serializer.fromJson<bool>(
        json['membersCanSendMedia'],
      ),
      membersCanAddMembers: serializer.fromJson<bool>(
        json['membersCanAddMembers'],
      ),
      membersCanEditGroupInfo: serializer.fromJson<bool>(
        json['membersCanEditGroupInfo'],
      ),
      membersCanCreateInvites: serializer.fromJson<bool>(
        json['membersCanCreateInvites'],
      ),
      joinApprovalRequired: serializer.fromJson<bool>(
        json['joinApprovalRequired'],
      ),
      moderatorsCanRemoveMessages: serializer.fromJson<bool>(
        json['moderatorsCanRemoveMessages'],
      ),
      moderatorsCanPinMessages: serializer.fromJson<bool>(
        json['moderatorsCanPinMessages'],
      ),
      moderatorsCanApproveRequests: serializer.fromJson<bool>(
        json['moderatorsCanApproveRequests'],
      ),
      version: serializer.fromJson<int>(json['version']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conversationId': serializer.toJson<String>(conversationId),
      'membersCanSendMessages': serializer.toJson<bool>(membersCanSendMessages),
      'membersCanSendMedia': serializer.toJson<bool>(membersCanSendMedia),
      'membersCanAddMembers': serializer.toJson<bool>(membersCanAddMembers),
      'membersCanEditGroupInfo': serializer.toJson<bool>(
        membersCanEditGroupInfo,
      ),
      'membersCanCreateInvites': serializer.toJson<bool>(
        membersCanCreateInvites,
      ),
      'joinApprovalRequired': serializer.toJson<bool>(joinApprovalRequired),
      'moderatorsCanRemoveMessages': serializer.toJson<bool>(
        moderatorsCanRemoveMessages,
      ),
      'moderatorsCanPinMessages': serializer.toJson<bool>(
        moderatorsCanPinMessages,
      ),
      'moderatorsCanApproveRequests': serializer.toJson<bool>(
        moderatorsCanApproveRequests,
      ),
      'version': serializer.toJson<int>(version),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  LocalGroupPermission copyWith({
    String? conversationId,
    bool? membersCanSendMessages,
    bool? membersCanSendMedia,
    bool? membersCanAddMembers,
    bool? membersCanEditGroupInfo,
    bool? membersCanCreateInvites,
    bool? joinApprovalRequired,
    bool? moderatorsCanRemoveMessages,
    bool? moderatorsCanPinMessages,
    bool? moderatorsCanApproveRequests,
    int? version,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => LocalGroupPermission(
    conversationId: conversationId ?? this.conversationId,
    membersCanSendMessages:
        membersCanSendMessages ?? this.membersCanSendMessages,
    membersCanSendMedia: membersCanSendMedia ?? this.membersCanSendMedia,
    membersCanAddMembers: membersCanAddMembers ?? this.membersCanAddMembers,
    membersCanEditGroupInfo:
        membersCanEditGroupInfo ?? this.membersCanEditGroupInfo,
    membersCanCreateInvites:
        membersCanCreateInvites ?? this.membersCanCreateInvites,
    joinApprovalRequired: joinApprovalRequired ?? this.joinApprovalRequired,
    moderatorsCanRemoveMessages:
        moderatorsCanRemoveMessages ?? this.moderatorsCanRemoveMessages,
    moderatorsCanPinMessages:
        moderatorsCanPinMessages ?? this.moderatorsCanPinMessages,
    moderatorsCanApproveRequests:
        moderatorsCanApproveRequests ?? this.moderatorsCanApproveRequests,
    version: version ?? this.version,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  LocalGroupPermission copyWithCompanion(LocalGroupPermissionsCompanion data) {
    return LocalGroupPermission(
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      membersCanSendMessages: data.membersCanSendMessages.present
          ? data.membersCanSendMessages.value
          : this.membersCanSendMessages,
      membersCanSendMedia: data.membersCanSendMedia.present
          ? data.membersCanSendMedia.value
          : this.membersCanSendMedia,
      membersCanAddMembers: data.membersCanAddMembers.present
          ? data.membersCanAddMembers.value
          : this.membersCanAddMembers,
      membersCanEditGroupInfo: data.membersCanEditGroupInfo.present
          ? data.membersCanEditGroupInfo.value
          : this.membersCanEditGroupInfo,
      membersCanCreateInvites: data.membersCanCreateInvites.present
          ? data.membersCanCreateInvites.value
          : this.membersCanCreateInvites,
      joinApprovalRequired: data.joinApprovalRequired.present
          ? data.joinApprovalRequired.value
          : this.joinApprovalRequired,
      moderatorsCanRemoveMessages: data.moderatorsCanRemoveMessages.present
          ? data.moderatorsCanRemoveMessages.value
          : this.moderatorsCanRemoveMessages,
      moderatorsCanPinMessages: data.moderatorsCanPinMessages.present
          ? data.moderatorsCanPinMessages.value
          : this.moderatorsCanPinMessages,
      moderatorsCanApproveRequests: data.moderatorsCanApproveRequests.present
          ? data.moderatorsCanApproveRequests.value
          : this.moderatorsCanApproveRequests,
      version: data.version.present ? data.version.value : this.version,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupPermission(')
          ..write('conversationId: $conversationId, ')
          ..write('membersCanSendMessages: $membersCanSendMessages, ')
          ..write('membersCanSendMedia: $membersCanSendMedia, ')
          ..write('membersCanAddMembers: $membersCanAddMembers, ')
          ..write('membersCanEditGroupInfo: $membersCanEditGroupInfo, ')
          ..write('membersCanCreateInvites: $membersCanCreateInvites, ')
          ..write('joinApprovalRequired: $joinApprovalRequired, ')
          ..write('moderatorsCanRemoveMessages: $moderatorsCanRemoveMessages, ')
          ..write('moderatorsCanPinMessages: $moderatorsCanPinMessages, ')
          ..write(
            'moderatorsCanApproveRequests: $moderatorsCanApproveRequests, ',
          )
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    conversationId,
    membersCanSendMessages,
    membersCanSendMedia,
    membersCanAddMembers,
    membersCanEditGroupInfo,
    membersCanCreateInvites,
    joinApprovalRequired,
    moderatorsCanRemoveMessages,
    moderatorsCanPinMessages,
    moderatorsCanApproveRequests,
    version,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupPermission &&
          other.conversationId == this.conversationId &&
          other.membersCanSendMessages == this.membersCanSendMessages &&
          other.membersCanSendMedia == this.membersCanSendMedia &&
          other.membersCanAddMembers == this.membersCanAddMembers &&
          other.membersCanEditGroupInfo == this.membersCanEditGroupInfo &&
          other.membersCanCreateInvites == this.membersCanCreateInvites &&
          other.joinApprovalRequired == this.joinApprovalRequired &&
          other.moderatorsCanRemoveMessages ==
              this.moderatorsCanRemoveMessages &&
          other.moderatorsCanPinMessages == this.moderatorsCanPinMessages &&
          other.moderatorsCanApproveRequests ==
              this.moderatorsCanApproveRequests &&
          other.version == this.version &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class LocalGroupPermissionsCompanion
    extends UpdateCompanion<LocalGroupPermission> {
  final Value<String> conversationId;
  final Value<bool> membersCanSendMessages;
  final Value<bool> membersCanSendMedia;
  final Value<bool> membersCanAddMembers;
  final Value<bool> membersCanEditGroupInfo;
  final Value<bool> membersCanCreateInvites;
  final Value<bool> joinApprovalRequired;
  final Value<bool> moderatorsCanRemoveMessages;
  final Value<bool> moderatorsCanPinMessages;
  final Value<bool> moderatorsCanApproveRequests;
  final Value<int> version;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const LocalGroupPermissionsCompanion({
    this.conversationId = const Value.absent(),
    this.membersCanSendMessages = const Value.absent(),
    this.membersCanSendMedia = const Value.absent(),
    this.membersCanAddMembers = const Value.absent(),
    this.membersCanEditGroupInfo = const Value.absent(),
    this.membersCanCreateInvites = const Value.absent(),
    this.joinApprovalRequired = const Value.absent(),
    this.moderatorsCanRemoveMessages = const Value.absent(),
    this.moderatorsCanPinMessages = const Value.absent(),
    this.moderatorsCanApproveRequests = const Value.absent(),
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGroupPermissionsCompanion.insert({
    required String conversationId,
    this.membersCanSendMessages = const Value.absent(),
    this.membersCanSendMedia = const Value.absent(),
    this.membersCanAddMembers = const Value.absent(),
    this.membersCanEditGroupInfo = const Value.absent(),
    this.membersCanCreateInvites = const Value.absent(),
    this.joinApprovalRequired = const Value.absent(),
    this.moderatorsCanRemoveMessages = const Value.absent(),
    this.moderatorsCanPinMessages = const Value.absent(),
    this.moderatorsCanApproveRequests = const Value.absent(),
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : conversationId = Value(conversationId);
  static Insertable<LocalGroupPermission> custom({
    Expression<String>? conversationId,
    Expression<bool>? membersCanSendMessages,
    Expression<bool>? membersCanSendMedia,
    Expression<bool>? membersCanAddMembers,
    Expression<bool>? membersCanEditGroupInfo,
    Expression<bool>? membersCanCreateInvites,
    Expression<bool>? joinApprovalRequired,
    Expression<bool>? moderatorsCanRemoveMessages,
    Expression<bool>? moderatorsCanPinMessages,
    Expression<bool>? moderatorsCanApproveRequests,
    Expression<int>? version,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conversationId != null) 'conversation_id': conversationId,
      if (membersCanSendMessages != null)
        'members_can_send_messages': membersCanSendMessages,
      if (membersCanSendMedia != null)
        'members_can_send_media': membersCanSendMedia,
      if (membersCanAddMembers != null)
        'members_can_add_members': membersCanAddMembers,
      if (membersCanEditGroupInfo != null)
        'members_can_edit_group_info': membersCanEditGroupInfo,
      if (membersCanCreateInvites != null)
        'members_can_create_invites': membersCanCreateInvites,
      if (joinApprovalRequired != null)
        'join_approval_required': joinApprovalRequired,
      if (moderatorsCanRemoveMessages != null)
        'moderators_can_remove_messages': moderatorsCanRemoveMessages,
      if (moderatorsCanPinMessages != null)
        'moderators_can_pin_messages': moderatorsCanPinMessages,
      if (moderatorsCanApproveRequests != null)
        'moderators_can_approve_requests': moderatorsCanApproveRequests,
      if (version != null) 'version': version,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGroupPermissionsCompanion copyWith({
    Value<String>? conversationId,
    Value<bool>? membersCanSendMessages,
    Value<bool>? membersCanSendMedia,
    Value<bool>? membersCanAddMembers,
    Value<bool>? membersCanEditGroupInfo,
    Value<bool>? membersCanCreateInvites,
    Value<bool>? joinApprovalRequired,
    Value<bool>? moderatorsCanRemoveMessages,
    Value<bool>? moderatorsCanPinMessages,
    Value<bool>? moderatorsCanApproveRequests,
    Value<int>? version,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return LocalGroupPermissionsCompanion(
      conversationId: conversationId ?? this.conversationId,
      membersCanSendMessages:
          membersCanSendMessages ?? this.membersCanSendMessages,
      membersCanSendMedia: membersCanSendMedia ?? this.membersCanSendMedia,
      membersCanAddMembers: membersCanAddMembers ?? this.membersCanAddMembers,
      membersCanEditGroupInfo:
          membersCanEditGroupInfo ?? this.membersCanEditGroupInfo,
      membersCanCreateInvites:
          membersCanCreateInvites ?? this.membersCanCreateInvites,
      joinApprovalRequired: joinApprovalRequired ?? this.joinApprovalRequired,
      moderatorsCanRemoveMessages:
          moderatorsCanRemoveMessages ?? this.moderatorsCanRemoveMessages,
      moderatorsCanPinMessages:
          moderatorsCanPinMessages ?? this.moderatorsCanPinMessages,
      moderatorsCanApproveRequests:
          moderatorsCanApproveRequests ?? this.moderatorsCanApproveRequests,
      version: version ?? this.version,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (membersCanSendMessages.present) {
      map['members_can_send_messages'] = Variable<bool>(
        membersCanSendMessages.value,
      );
    }
    if (membersCanSendMedia.present) {
      map['members_can_send_media'] = Variable<bool>(membersCanSendMedia.value);
    }
    if (membersCanAddMembers.present) {
      map['members_can_add_members'] = Variable<bool>(
        membersCanAddMembers.value,
      );
    }
    if (membersCanEditGroupInfo.present) {
      map['members_can_edit_group_info'] = Variable<bool>(
        membersCanEditGroupInfo.value,
      );
    }
    if (membersCanCreateInvites.present) {
      map['members_can_create_invites'] = Variable<bool>(
        membersCanCreateInvites.value,
      );
    }
    if (joinApprovalRequired.present) {
      map['join_approval_required'] = Variable<bool>(
        joinApprovalRequired.value,
      );
    }
    if (moderatorsCanRemoveMessages.present) {
      map['moderators_can_remove_messages'] = Variable<bool>(
        moderatorsCanRemoveMessages.value,
      );
    }
    if (moderatorsCanPinMessages.present) {
      map['moderators_can_pin_messages'] = Variable<bool>(
        moderatorsCanPinMessages.value,
      );
    }
    if (moderatorsCanApproveRequests.present) {
      map['moderators_can_approve_requests'] = Variable<bool>(
        moderatorsCanApproveRequests.value,
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupPermissionsCompanion(')
          ..write('conversationId: $conversationId, ')
          ..write('membersCanSendMessages: $membersCanSendMessages, ')
          ..write('membersCanSendMedia: $membersCanSendMedia, ')
          ..write('membersCanAddMembers: $membersCanAddMembers, ')
          ..write('membersCanEditGroupInfo: $membersCanEditGroupInfo, ')
          ..write('membersCanCreateInvites: $membersCanCreateInvites, ')
          ..write('joinApprovalRequired: $joinApprovalRequired, ')
          ..write('moderatorsCanRemoveMessages: $moderatorsCanRemoveMessages, ')
          ..write('moderatorsCanPinMessages: $moderatorsCanPinMessages, ')
          ..write(
            'moderatorsCanApproveRequests: $moderatorsCanApproveRequests, ',
          )
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupInviteLinksTable extends LocalGroupInviteLinks
    with TableInfo<$LocalGroupInviteLinksTable, LocalGroupInviteLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupInviteLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenHashMeta = const VerificationMeta(
    'tokenHash',
  );
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentUsesMeta = const VerificationMeta(
    'currentUses',
  );
  @override
  late final GeneratedColumn<int> currentUses = GeneratedColumn<int>(
    'current_uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maximumUsesMeta = const VerificationMeta(
    'maximumUses',
  );
  @override
  late final GeneratedColumn<int> maximumUses = GeneratedColumn<int>(
    'maximum_uses',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRevokedMeta = const VerificationMeta(
    'isRevoked',
  );
  @override
  late final GeneratedColumn<bool> isRevoked = GeneratedColumn<bool>(
    'is_revoked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_revoked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _requiresApprovalMeta = const VerificationMeta(
    'requiresApproval',
  );
  @override
  late final GeneratedColumn<bool> requiresApproval = GeneratedColumn<bool>(
    'requires_approval',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("requires_approval" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    tokenHash,
    expiresAt,
    currentUses,
    maximumUses,
    isRevoked,
    requiresApproval,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_group_invite_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGroupInviteLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('token_hash')) {
      context.handle(
        _tokenHashMeta,
        tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenHashMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('current_uses')) {
      context.handle(
        _currentUsesMeta,
        currentUses.isAcceptableOrUnknown(
          data['current_uses']!,
          _currentUsesMeta,
        ),
      );
    }
    if (data.containsKey('maximum_uses')) {
      context.handle(
        _maximumUsesMeta,
        maximumUses.isAcceptableOrUnknown(
          data['maximum_uses']!,
          _maximumUsesMeta,
        ),
      );
    }
    if (data.containsKey('is_revoked')) {
      context.handle(
        _isRevokedMeta,
        isRevoked.isAcceptableOrUnknown(data['is_revoked']!, _isRevokedMeta),
      );
    }
    if (data.containsKey('requires_approval')) {
      context.handle(
        _requiresApprovalMeta,
        requiresApproval.isAcceptableOrUnknown(
          data['requires_approval']!,
          _requiresApprovalMeta,
        ),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalGroupInviteLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupInviteLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      tokenHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_hash'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      currentUses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_uses'],
      )!,
      maximumUses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maximum_uses'],
      ),
      isRevoked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_revoked'],
      )!,
      requiresApproval: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}requires_approval'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $LocalGroupInviteLinksTable createAlias(String alias) {
    return $LocalGroupInviteLinksTable(attachedDatabase, alias);
  }
}

class LocalGroupInviteLink extends DataClass
    implements Insertable<LocalGroupInviteLink> {
  final String id;
  final String conversationId;
  final String tokenHash;
  final DateTime? expiresAt;
  final int currentUses;
  final int? maximumUses;
  final bool isRevoked;
  final bool requiresApproval;
  final DateTime? serverUpdatedAt;
  const LocalGroupInviteLink({
    required this.id,
    required this.conversationId,
    required this.tokenHash,
    this.expiresAt,
    required this.currentUses,
    this.maximumUses,
    required this.isRevoked,
    required this.requiresApproval,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['token_hash'] = Variable<String>(tokenHash);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['current_uses'] = Variable<int>(currentUses);
    if (!nullToAbsent || maximumUses != null) {
      map['maximum_uses'] = Variable<int>(maximumUses);
    }
    map['is_revoked'] = Variable<bool>(isRevoked);
    map['requires_approval'] = Variable<bool>(requiresApproval);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  LocalGroupInviteLinksCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupInviteLinksCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      tokenHash: Value(tokenHash),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      currentUses: Value(currentUses),
      maximumUses: maximumUses == null && nullToAbsent
          ? const Value.absent()
          : Value(maximumUses),
      isRevoked: Value(isRevoked),
      requiresApproval: Value(requiresApproval),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory LocalGroupInviteLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupInviteLink(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      tokenHash: serializer.fromJson<String>(json['tokenHash']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      currentUses: serializer.fromJson<int>(json['currentUses']),
      maximumUses: serializer.fromJson<int?>(json['maximumUses']),
      isRevoked: serializer.fromJson<bool>(json['isRevoked']),
      requiresApproval: serializer.fromJson<bool>(json['requiresApproval']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'tokenHash': serializer.toJson<String>(tokenHash),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'currentUses': serializer.toJson<int>(currentUses),
      'maximumUses': serializer.toJson<int?>(maximumUses),
      'isRevoked': serializer.toJson<bool>(isRevoked),
      'requiresApproval': serializer.toJson<bool>(requiresApproval),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  LocalGroupInviteLink copyWith({
    String? id,
    String? conversationId,
    String? tokenHash,
    Value<DateTime?> expiresAt = const Value.absent(),
    int? currentUses,
    Value<int?> maximumUses = const Value.absent(),
    bool? isRevoked,
    bool? requiresApproval,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => LocalGroupInviteLink(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    tokenHash: tokenHash ?? this.tokenHash,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    currentUses: currentUses ?? this.currentUses,
    maximumUses: maximumUses.present ? maximumUses.value : this.maximumUses,
    isRevoked: isRevoked ?? this.isRevoked,
    requiresApproval: requiresApproval ?? this.requiresApproval,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  LocalGroupInviteLink copyWithCompanion(LocalGroupInviteLinksCompanion data) {
    return LocalGroupInviteLink(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      currentUses: data.currentUses.present
          ? data.currentUses.value
          : this.currentUses,
      maximumUses: data.maximumUses.present
          ? data.maximumUses.value
          : this.maximumUses,
      isRevoked: data.isRevoked.present ? data.isRevoked.value : this.isRevoked,
      requiresApproval: data.requiresApproval.present
          ? data.requiresApproval.value
          : this.requiresApproval,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupInviteLink(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('currentUses: $currentUses, ')
          ..write('maximumUses: $maximumUses, ')
          ..write('isRevoked: $isRevoked, ')
          ..write('requiresApproval: $requiresApproval, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    tokenHash,
    expiresAt,
    currentUses,
    maximumUses,
    isRevoked,
    requiresApproval,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupInviteLink &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.tokenHash == this.tokenHash &&
          other.expiresAt == this.expiresAt &&
          other.currentUses == this.currentUses &&
          other.maximumUses == this.maximumUses &&
          other.isRevoked == this.isRevoked &&
          other.requiresApproval == this.requiresApproval &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class LocalGroupInviteLinksCompanion
    extends UpdateCompanion<LocalGroupInviteLink> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> tokenHash;
  final Value<DateTime?> expiresAt;
  final Value<int> currentUses;
  final Value<int?> maximumUses;
  final Value<bool> isRevoked;
  final Value<bool> requiresApproval;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const LocalGroupInviteLinksCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.currentUses = const Value.absent(),
    this.maximumUses = const Value.absent(),
    this.isRevoked = const Value.absent(),
    this.requiresApproval = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGroupInviteLinksCompanion.insert({
    required String id,
    required String conversationId,
    required String tokenHash,
    this.expiresAt = const Value.absent(),
    this.currentUses = const Value.absent(),
    this.maximumUses = const Value.absent(),
    this.isRevoked = const Value.absent(),
    this.requiresApproval = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       tokenHash = Value(tokenHash);
  static Insertable<LocalGroupInviteLink> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? tokenHash,
    Expression<DateTime>? expiresAt,
    Expression<int>? currentUses,
    Expression<int>? maximumUses,
    Expression<bool>? isRevoked,
    Expression<bool>? requiresApproval,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (tokenHash != null) 'token_hash': tokenHash,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (currentUses != null) 'current_uses': currentUses,
      if (maximumUses != null) 'maximum_uses': maximumUses,
      if (isRevoked != null) 'is_revoked': isRevoked,
      if (requiresApproval != null) 'requires_approval': requiresApproval,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGroupInviteLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? tokenHash,
    Value<DateTime?>? expiresAt,
    Value<int>? currentUses,
    Value<int?>? maximumUses,
    Value<bool>? isRevoked,
    Value<bool>? requiresApproval,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return LocalGroupInviteLinksCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      tokenHash: tokenHash ?? this.tokenHash,
      expiresAt: expiresAt ?? this.expiresAt,
      currentUses: currentUses ?? this.currentUses,
      maximumUses: maximumUses ?? this.maximumUses,
      isRevoked: isRevoked ?? this.isRevoked,
      requiresApproval: requiresApproval ?? this.requiresApproval,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (currentUses.present) {
      map['current_uses'] = Variable<int>(currentUses.value);
    }
    if (maximumUses.present) {
      map['maximum_uses'] = Variable<int>(maximumUses.value);
    }
    if (isRevoked.present) {
      map['is_revoked'] = Variable<bool>(isRevoked.value);
    }
    if (requiresApproval.present) {
      map['requires_approval'] = Variable<bool>(requiresApproval.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupInviteLinksCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('currentUses: $currentUses, ')
          ..write('maximumUses: $maximumUses, ')
          ..write('isRevoked: $isRevoked, ')
          ..write('requiresApproval: $requiresApproval, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupJoinRequestsTable extends LocalGroupJoinRequests
    with TableInfo<$LocalGroupJoinRequestsTable, LocalGroupJoinRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupJoinRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    userId,
    status,
    createdAt,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_group_join_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGroupJoinRequest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalGroupJoinRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupJoinRequest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $LocalGroupJoinRequestsTable createAlias(String alias) {
    return $LocalGroupJoinRequestsTable(attachedDatabase, alias);
  }
}

class LocalGroupJoinRequest extends DataClass
    implements Insertable<LocalGroupJoinRequest> {
  final String id;
  final String conversationId;
  final String userId;
  final String status;
  final DateTime createdAt;
  final DateTime? serverUpdatedAt;
  const LocalGroupJoinRequest({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.status,
    required this.createdAt,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['user_id'] = Variable<String>(userId);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  LocalGroupJoinRequestsCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupJoinRequestsCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      userId: Value(userId),
      status: Value(status),
      createdAt: Value(createdAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory LocalGroupJoinRequest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupJoinRequest(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      userId: serializer.fromJson<String>(json['userId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'userId': serializer.toJson<String>(userId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  LocalGroupJoinRequest copyWith({
    String? id,
    String? conversationId,
    String? userId,
    String? status,
    DateTime? createdAt,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => LocalGroupJoinRequest(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    userId: userId ?? this.userId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  LocalGroupJoinRequest copyWithCompanion(
    LocalGroupJoinRequestsCompanion data,
  ) {
    return LocalGroupJoinRequest(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      userId: data.userId.present ? data.userId.value : this.userId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupJoinRequest(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('userId: $userId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    userId,
    status,
    createdAt,
    serverUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupJoinRequest &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.userId == this.userId &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class LocalGroupJoinRequestsCompanion
    extends UpdateCompanion<LocalGroupJoinRequest> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> userId;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const LocalGroupJoinRequestsCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.userId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGroupJoinRequestsCompanion.insert({
    required String id,
    required String conversationId,
    required String userId,
    required String status,
    required DateTime createdAt,
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       userId = Value(userId),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<LocalGroupJoinRequest> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? userId,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (userId != null) 'user_id': userId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGroupJoinRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? userId,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return LocalGroupJoinRequestsCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupJoinRequestsCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('userId: $userId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMessageMentionsTable extends LocalMessageMentions
    with TableInfo<$LocalMessageMentionsTable, LocalMessageMention> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMessageMentionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mentionedUserIdMeta = const VerificationMeta(
    'mentionedUserId',
  );
  @override
  late final GeneratedColumn<String> mentionedUserId = GeneratedColumn<String>(
    'mentioned_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [messageId, mentionedUserId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_message_mentions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMessageMention> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('mentioned_user_id')) {
      context.handle(
        _mentionedUserIdMeta,
        mentionedUserId.isAcceptableOrUnknown(
          data['mentioned_user_id']!,
          _mentionedUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mentionedUserIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId, mentionedUserId};
  @override
  LocalMessageMention map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMessageMention(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      mentionedUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mentioned_user_id'],
      )!,
    );
  }

  @override
  $LocalMessageMentionsTable createAlias(String alias) {
    return $LocalMessageMentionsTable(attachedDatabase, alias);
  }
}

class LocalMessageMention extends DataClass
    implements Insertable<LocalMessageMention> {
  final String messageId;
  final String mentionedUserId;
  const LocalMessageMention({
    required this.messageId,
    required this.mentionedUserId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['mentioned_user_id'] = Variable<String>(mentionedUserId);
    return map;
  }

  LocalMessageMentionsCompanion toCompanion(bool nullToAbsent) {
    return LocalMessageMentionsCompanion(
      messageId: Value(messageId),
      mentionedUserId: Value(mentionedUserId),
    );
  }

  factory LocalMessageMention.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMessageMention(
      messageId: serializer.fromJson<String>(json['messageId']),
      mentionedUserId: serializer.fromJson<String>(json['mentionedUserId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'mentionedUserId': serializer.toJson<String>(mentionedUserId),
    };
  }

  LocalMessageMention copyWith({String? messageId, String? mentionedUserId}) =>
      LocalMessageMention(
        messageId: messageId ?? this.messageId,
        mentionedUserId: mentionedUserId ?? this.mentionedUserId,
      );
  LocalMessageMention copyWithCompanion(LocalMessageMentionsCompanion data) {
    return LocalMessageMention(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      mentionedUserId: data.mentionedUserId.present
          ? data.mentionedUserId.value
          : this.mentionedUserId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessageMention(')
          ..write('messageId: $messageId, ')
          ..write('mentionedUserId: $mentionedUserId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(messageId, mentionedUserId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMessageMention &&
          other.messageId == this.messageId &&
          other.mentionedUserId == this.mentionedUserId);
}

class LocalMessageMentionsCompanion
    extends UpdateCompanion<LocalMessageMention> {
  final Value<String> messageId;
  final Value<String> mentionedUserId;
  final Value<int> rowid;
  const LocalMessageMentionsCompanion({
    this.messageId = const Value.absent(),
    this.mentionedUserId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMessageMentionsCompanion.insert({
    required String messageId,
    required String mentionedUserId,
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       mentionedUserId = Value(mentionedUserId);
  static Insertable<LocalMessageMention> custom({
    Expression<String>? messageId,
    Expression<String>? mentionedUserId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (mentionedUserId != null) 'mentioned_user_id': mentionedUserId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMessageMentionsCompanion copyWith({
    Value<String>? messageId,
    Value<String>? mentionedUserId,
    Value<int>? rowid,
  }) {
    return LocalMessageMentionsCompanion(
      messageId: messageId ?? this.messageId,
      mentionedUserId: mentionedUserId ?? this.mentionedUserId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (mentionedUserId.present) {
      map['mentioned_user_id'] = Variable<String>(mentionedUserId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessageMentionsCompanion(')
          ..write('messageId: $messageId, ')
          ..write('mentionedUserId: $mentionedUserId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPinnedMessagesTable extends LocalPinnedMessages
    with TableInfo<$LocalPinnedMessagesTable, LocalPinnedMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPinnedMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedByMeta = const VerificationMeta(
    'pinnedBy',
  );
  @override
  late final GeneratedColumn<String> pinnedBy = GeneratedColumn<String>(
    'pinned_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta(
    'pinnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pinnedAt = GeneratedColumn<DateTime>(
    'pinned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    conversationId,
    messageId,
    pinnedBy,
    pinnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_pinned_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPinnedMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('pinned_by')) {
      context.handle(
        _pinnedByMeta,
        pinnedBy.isAcceptableOrUnknown(data['pinned_by']!, _pinnedByMeta),
      );
    } else if (isInserting) {
      context.missing(_pinnedByMeta);
    }
    if (data.containsKey('pinned_at')) {
      context.handle(
        _pinnedAtMeta,
        pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pinnedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {conversationId, messageId};
  @override
  LocalPinnedMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPinnedMessage(
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      pinnedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pinned_by'],
      )!,
      pinnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pinned_at'],
      )!,
    );
  }

  @override
  $LocalPinnedMessagesTable createAlias(String alias) {
    return $LocalPinnedMessagesTable(attachedDatabase, alias);
  }
}

class LocalPinnedMessage extends DataClass
    implements Insertable<LocalPinnedMessage> {
  final String conversationId;
  final String messageId;
  final String pinnedBy;
  final DateTime pinnedAt;
  const LocalPinnedMessage({
    required this.conversationId,
    required this.messageId,
    required this.pinnedBy,
    required this.pinnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['conversation_id'] = Variable<String>(conversationId);
    map['message_id'] = Variable<String>(messageId);
    map['pinned_by'] = Variable<String>(pinnedBy);
    map['pinned_at'] = Variable<DateTime>(pinnedAt);
    return map;
  }

  LocalPinnedMessagesCompanion toCompanion(bool nullToAbsent) {
    return LocalPinnedMessagesCompanion(
      conversationId: Value(conversationId),
      messageId: Value(messageId),
      pinnedBy: Value(pinnedBy),
      pinnedAt: Value(pinnedAt),
    );
  }

  factory LocalPinnedMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPinnedMessage(
      conversationId: serializer.fromJson<String>(json['conversationId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      pinnedBy: serializer.fromJson<String>(json['pinnedBy']),
      pinnedAt: serializer.fromJson<DateTime>(json['pinnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conversationId': serializer.toJson<String>(conversationId),
      'messageId': serializer.toJson<String>(messageId),
      'pinnedBy': serializer.toJson<String>(pinnedBy),
      'pinnedAt': serializer.toJson<DateTime>(pinnedAt),
    };
  }

  LocalPinnedMessage copyWith({
    String? conversationId,
    String? messageId,
    String? pinnedBy,
    DateTime? pinnedAt,
  }) => LocalPinnedMessage(
    conversationId: conversationId ?? this.conversationId,
    messageId: messageId ?? this.messageId,
    pinnedBy: pinnedBy ?? this.pinnedBy,
    pinnedAt: pinnedAt ?? this.pinnedAt,
  );
  LocalPinnedMessage copyWithCompanion(LocalPinnedMessagesCompanion data) {
    return LocalPinnedMessage(
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      pinnedBy: data.pinnedBy.present ? data.pinnedBy.value : this.pinnedBy,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPinnedMessage(')
          ..write('conversationId: $conversationId, ')
          ..write('messageId: $messageId, ')
          ..write('pinnedBy: $pinnedBy, ')
          ..write('pinnedAt: $pinnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(conversationId, messageId, pinnedBy, pinnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPinnedMessage &&
          other.conversationId == this.conversationId &&
          other.messageId == this.messageId &&
          other.pinnedBy == this.pinnedBy &&
          other.pinnedAt == this.pinnedAt);
}

class LocalPinnedMessagesCompanion extends UpdateCompanion<LocalPinnedMessage> {
  final Value<String> conversationId;
  final Value<String> messageId;
  final Value<String> pinnedBy;
  final Value<DateTime> pinnedAt;
  final Value<int> rowid;
  const LocalPinnedMessagesCompanion({
    this.conversationId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.pinnedBy = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPinnedMessagesCompanion.insert({
    required String conversationId,
    required String messageId,
    required String pinnedBy,
    required DateTime pinnedAt,
    this.rowid = const Value.absent(),
  }) : conversationId = Value(conversationId),
       messageId = Value(messageId),
       pinnedBy = Value(pinnedBy),
       pinnedAt = Value(pinnedAt);
  static Insertable<LocalPinnedMessage> custom({
    Expression<String>? conversationId,
    Expression<String>? messageId,
    Expression<String>? pinnedBy,
    Expression<DateTime>? pinnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conversationId != null) 'conversation_id': conversationId,
      if (messageId != null) 'message_id': messageId,
      if (pinnedBy != null) 'pinned_by': pinnedBy,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPinnedMessagesCompanion copyWith({
    Value<String>? conversationId,
    Value<String>? messageId,
    Value<String>? pinnedBy,
    Value<DateTime>? pinnedAt,
    Value<int>? rowid,
  }) {
    return LocalPinnedMessagesCompanion(
      conversationId: conversationId ?? this.conversationId,
      messageId: messageId ?? this.messageId,
      pinnedBy: pinnedBy ?? this.pinnedBy,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (pinnedBy.present) {
      map['pinned_by'] = Variable<String>(pinnedBy.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPinnedMessagesCompanion(')
          ..write('conversationId: $conversationId, ')
          ..write('messageId: $messageId, ')
          ..write('pinnedBy: $pinnedBy, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMessageReactionsTable extends LocalMessageReactions
    with TableInfo<$LocalMessageReactionsTable, LocalMessageReaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMessageReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reactionMeta = const VerificationMeta(
    'reaction',
  );
  @override
  late final GeneratedColumn<String> reaction = GeneratedColumn<String>(
    'reaction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> serverUpdatedAt =
      GeneratedColumn<DateTime>(
        'server_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    messageId,
    userId,
    reaction,
    serverUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_message_reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMessageReaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('reaction')) {
      context.handle(
        _reactionMeta,
        reaction.isAcceptableOrUnknown(data['reaction']!, _reactionMeta),
      );
    } else if (isInserting) {
      context.missing(_reactionMeta);
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId, userId};
  @override
  LocalMessageReaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMessageReaction(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      reaction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reaction'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_updated_at'],
      ),
    );
  }

  @override
  $LocalMessageReactionsTable createAlias(String alias) {
    return $LocalMessageReactionsTable(attachedDatabase, alias);
  }
}

class LocalMessageReaction extends DataClass
    implements Insertable<LocalMessageReaction> {
  final String messageId;
  final String userId;
  final String reaction;
  final DateTime? serverUpdatedAt;
  const LocalMessageReaction({
    required this.messageId,
    required this.userId,
    required this.reaction,
    this.serverUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['user_id'] = Variable<String>(userId);
    map['reaction'] = Variable<String>(reaction);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt);
    }
    return map;
  }

  LocalMessageReactionsCompanion toCompanion(bool nullToAbsent) {
    return LocalMessageReactionsCompanion(
      messageId: Value(messageId),
      userId: Value(userId),
      reaction: Value(reaction),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
    );
  }

  factory LocalMessageReaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMessageReaction(
      messageId: serializer.fromJson<String>(json['messageId']),
      userId: serializer.fromJson<String>(json['userId']),
      reaction: serializer.fromJson<String>(json['reaction']),
      serverUpdatedAt: serializer.fromJson<DateTime?>(json['serverUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'userId': serializer.toJson<String>(userId),
      'reaction': serializer.toJson<String>(reaction),
      'serverUpdatedAt': serializer.toJson<DateTime?>(serverUpdatedAt),
    };
  }

  LocalMessageReaction copyWith({
    String? messageId,
    String? userId,
    String? reaction,
    Value<DateTime?> serverUpdatedAt = const Value.absent(),
  }) => LocalMessageReaction(
    messageId: messageId ?? this.messageId,
    userId: userId ?? this.userId,
    reaction: reaction ?? this.reaction,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
  );
  LocalMessageReaction copyWithCompanion(LocalMessageReactionsCompanion data) {
    return LocalMessageReaction(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      userId: data.userId.present ? data.userId.value : this.userId,
      reaction: data.reaction.present ? data.reaction.value : this.reaction,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessageReaction(')
          ..write('messageId: $messageId, ')
          ..write('userId: $userId, ')
          ..write('reaction: $reaction, ')
          ..write('serverUpdatedAt: $serverUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(messageId, userId, reaction, serverUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMessageReaction &&
          other.messageId == this.messageId &&
          other.userId == this.userId &&
          other.reaction == this.reaction &&
          other.serverUpdatedAt == this.serverUpdatedAt);
}

class LocalMessageReactionsCompanion
    extends UpdateCompanion<LocalMessageReaction> {
  final Value<String> messageId;
  final Value<String> userId;
  final Value<String> reaction;
  final Value<DateTime?> serverUpdatedAt;
  final Value<int> rowid;
  const LocalMessageReactionsCompanion({
    this.messageId = const Value.absent(),
    this.userId = const Value.absent(),
    this.reaction = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMessageReactionsCompanion.insert({
    required String messageId,
    required String userId,
    required String reaction,
    this.serverUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       userId = Value(userId),
       reaction = Value(reaction);
  static Insertable<LocalMessageReaction> custom({
    Expression<String>? messageId,
    Expression<String>? userId,
    Expression<String>? reaction,
    Expression<DateTime>? serverUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (userId != null) 'user_id': userId,
      if (reaction != null) 'reaction': reaction,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMessageReactionsCompanion copyWith({
    Value<String>? messageId,
    Value<String>? userId,
    Value<String>? reaction,
    Value<DateTime?>? serverUpdatedAt,
    Value<int>? rowid,
  }) {
    return LocalMessageReactionsCompanion(
      messageId: messageId ?? this.messageId,
      userId: userId ?? this.userId,
      reaction: reaction ?? this.reaction,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (reaction.present) {
      map['reaction'] = Variable<String>(reaction.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<DateTime>(serverUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessageReactionsCompanion(')
          ..write('messageId: $messageId, ')
          ..write('userId: $userId, ')
          ..write('reaction: $reaction, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalConversationsTable localConversations =
      $LocalConversationsTable(this);
  late final $LocalMessagesTable localMessages = $LocalMessagesTable(this);
  late final $LocalMembersTable localMembers = $LocalMembersTable(this);
  late final $LocalSyncStateTable localSyncState = $LocalSyncStateTable(this);
  late final $LocalProfilesTable localProfiles = $LocalProfilesTable(this);
  late final $LocalConnectionRequestsTable localConnectionRequests =
      $LocalConnectionRequestsTable(this);
  late final $LocalConnectionsTable localConnections = $LocalConnectionsTable(
    this,
  );
  late final $LocalBlockedUsersTable localBlockedUsers =
      $LocalBlockedUsersTable(this);
  late final $LocalContactMatchesTable localContactMatches =
      $LocalContactMatchesTable(this);
  late final $LocalHypesTable localHypes = $LocalHypesTable(this);
  late final $LocalSocialSyncStateTable localSocialSyncState =
      $LocalSocialSyncStateTable(this);
  late final $LocalMessageAttachmentsTable localMessageAttachments =
      $LocalMessageAttachmentsTable(this);
  late final $LocalGroupPermissionsTable localGroupPermissions =
      $LocalGroupPermissionsTable(this);
  late final $LocalGroupInviteLinksTable localGroupInviteLinks =
      $LocalGroupInviteLinksTable(this);
  late final $LocalGroupJoinRequestsTable localGroupJoinRequests =
      $LocalGroupJoinRequestsTable(this);
  late final $LocalMessageMentionsTable localMessageMentions =
      $LocalMessageMentionsTable(this);
  late final $LocalPinnedMessagesTable localPinnedMessages =
      $LocalPinnedMessagesTable(this);
  late final $LocalMessageReactionsTable localMessageReactions =
      $LocalMessageReactionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localConversations,
    localMessages,
    localMembers,
    localSyncState,
    localProfiles,
    localConnectionRequests,
    localConnections,
    localBlockedUsers,
    localContactMatches,
    localHypes,
    localSocialSyncState,
    localMessageAttachments,
    localGroupPermissions,
    localGroupInviteLinks,
    localGroupJoinRequests,
    localMessageMentions,
    localPinnedMessages,
    localMessageReactions,
  ];
}

typedef $$LocalConversationsTableCreateCompanionBuilder =
    LocalConversationsCompanion Function({
      required String id,
      required String conversationType,
      Value<String?> displayName,
      Value<String?> avatarPath,
      Value<String?> lastMessageId,
      Value<String?> lastMessagePreview,
      Value<DateTime?> lastActivityAt,
      Value<int> unreadCount,
      Value<bool> isMuted,
      Value<bool> isArchived,
      Value<bool> isPinned,
      Value<String?> membershipStatus,
      Value<DateTime?> serverUpdatedAt,
      Value<int> realtimeEpoch,
      Value<int> rowid,
    });
typedef $$LocalConversationsTableUpdateCompanionBuilder =
    LocalConversationsCompanion Function({
      Value<String> id,
      Value<String> conversationType,
      Value<String?> displayName,
      Value<String?> avatarPath,
      Value<String?> lastMessageId,
      Value<String?> lastMessagePreview,
      Value<DateTime?> lastActivityAt,
      Value<int> unreadCount,
      Value<bool> isMuted,
      Value<bool> isArchived,
      Value<bool> isPinned,
      Value<String?> membershipStatus,
      Value<DateTime?> serverUpdatedAt,
      Value<int> realtimeEpoch,
      Value<int> rowid,
    });

class $$LocalConversationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalConversationsTable> {
  $$LocalConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationType => $composableBuilder(
    column: $table.conversationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastMessageId => $composableBuilder(
    column: $table.lastMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastMessagePreview => $composableBuilder(
    column: $table.lastMessagePreview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastActivityAt => $composableBuilder(
    column: $table.lastActivityAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMuted => $composableBuilder(
    column: $table.isMuted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipStatus => $composableBuilder(
    column: $table.membershipStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get realtimeEpoch => $composableBuilder(
    column: $table.realtimeEpoch,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalConversationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalConversationsTable> {
  $$LocalConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationType => $composableBuilder(
    column: $table.conversationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastMessageId => $composableBuilder(
    column: $table.lastMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastMessagePreview => $composableBuilder(
    column: $table.lastMessagePreview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastActivityAt => $composableBuilder(
    column: $table.lastActivityAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMuted => $composableBuilder(
    column: $table.isMuted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipStatus => $composableBuilder(
    column: $table.membershipStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get realtimeEpoch => $composableBuilder(
    column: $table.realtimeEpoch,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalConversationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalConversationsTable> {
  $$LocalConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversationType => $composableBuilder(
    column: $table.conversationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastMessageId => $composableBuilder(
    column: $table.lastMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastMessagePreview => $composableBuilder(
    column: $table.lastMessagePreview,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastActivityAt => $composableBuilder(
    column: $table.lastActivityAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMuted =>
      $composableBuilder(column: $table.isMuted, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<String> get membershipStatus => $composableBuilder(
    column: $table.membershipStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get realtimeEpoch => $composableBuilder(
    column: $table.realtimeEpoch,
    builder: (column) => column,
  );
}

class $$LocalConversationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalConversationsTable,
          LocalConversation,
          $$LocalConversationsTableFilterComposer,
          $$LocalConversationsTableOrderingComposer,
          $$LocalConversationsTableAnnotationComposer,
          $$LocalConversationsTableCreateCompanionBuilder,
          $$LocalConversationsTableUpdateCompanionBuilder,
          (
            LocalConversation,
            BaseReferences<
              _$AppDatabase,
              $LocalConversationsTable,
              LocalConversation
            >,
          ),
          LocalConversation,
          PrefetchHooks Function()
        > {
  $$LocalConversationsTableTableManager(
    _$AppDatabase db,
    $LocalConversationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalConversationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationType = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> lastMessageId = const Value.absent(),
                Value<String?> lastMessagePreview = const Value.absent(),
                Value<DateTime?> lastActivityAt = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<bool> isMuted = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<String?> membershipStatus = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> realtimeEpoch = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalConversationsCompanion(
                id: id,
                conversationType: conversationType,
                displayName: displayName,
                avatarPath: avatarPath,
                lastMessageId: lastMessageId,
                lastMessagePreview: lastMessagePreview,
                lastActivityAt: lastActivityAt,
                unreadCount: unreadCount,
                isMuted: isMuted,
                isArchived: isArchived,
                isPinned: isPinned,
                membershipStatus: membershipStatus,
                serverUpdatedAt: serverUpdatedAt,
                realtimeEpoch: realtimeEpoch,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationType,
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> lastMessageId = const Value.absent(),
                Value<String?> lastMessagePreview = const Value.absent(),
                Value<DateTime?> lastActivityAt = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<bool> isMuted = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<String?> membershipStatus = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> realtimeEpoch = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalConversationsCompanion.insert(
                id: id,
                conversationType: conversationType,
                displayName: displayName,
                avatarPath: avatarPath,
                lastMessageId: lastMessageId,
                lastMessagePreview: lastMessagePreview,
                lastActivityAt: lastActivityAt,
                unreadCount: unreadCount,
                isMuted: isMuted,
                isArchived: isArchived,
                isPinned: isPinned,
                membershipStatus: membershipStatus,
                serverUpdatedAt: serverUpdatedAt,
                realtimeEpoch: realtimeEpoch,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalConversationsTable,
      LocalConversation,
      $$LocalConversationsTableFilterComposer,
      $$LocalConversationsTableOrderingComposer,
      $$LocalConversationsTableAnnotationComposer,
      $$LocalConversationsTableCreateCompanionBuilder,
      $$LocalConversationsTableUpdateCompanionBuilder,
      (
        LocalConversation,
        BaseReferences<
          _$AppDatabase,
          $LocalConversationsTable,
          LocalConversation
        >,
      ),
      LocalConversation,
      PrefetchHooks Function()
    >;
typedef $$LocalMessagesTableCreateCompanionBuilder =
    LocalMessagesCompanion Function({
      required String localId,
      Value<String?> serverId,
      required String clientMessageId,
      required String conversationId,
      required String senderId,
      required String messageType,
      Value<String?> textContent,
      Value<String> metadata,
      Value<String?> replyToMessageId,
      required DateTime createdAt,
      Value<DateTime?> serverUpdatedAt,
      required String deliveryStatus,
      Value<bool> isOptimistic,
      Value<DateTime?> deletedForEveryoneAt,
      Value<DateTime?> editedAt,
      Value<int> editCount,
      Value<String?> failureCode,
      Value<int> rowid,
    });
typedef $$LocalMessagesTableUpdateCompanionBuilder =
    LocalMessagesCompanion Function({
      Value<String> localId,
      Value<String?> serverId,
      Value<String> clientMessageId,
      Value<String> conversationId,
      Value<String> senderId,
      Value<String> messageType,
      Value<String?> textContent,
      Value<String> metadata,
      Value<String?> replyToMessageId,
      Value<DateTime> createdAt,
      Value<DateTime?> serverUpdatedAt,
      Value<String> deliveryStatus,
      Value<bool> isOptimistic,
      Value<DateTime?> deletedForEveryoneAt,
      Value<DateTime?> editedAt,
      Value<int> editCount,
      Value<String?> failureCode,
      Value<int> rowid,
    });

class $$LocalMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMessagesTable> {
  $$LocalMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientMessageId => $composableBuilder(
    column: $table.clientMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadata => $composableBuilder(
    column: $table.metadata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replyToMessageId => $composableBuilder(
    column: $table.replyToMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOptimistic => $composableBuilder(
    column: $table.isOptimistic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedForEveryoneAt => $composableBuilder(
    column: $table.deletedForEveryoneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editCount => $composableBuilder(
    column: $table.editCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureCode => $composableBuilder(
    column: $table.failureCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMessagesTable> {
  $$LocalMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientMessageId => $composableBuilder(
    column: $table.clientMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadata => $composableBuilder(
    column: $table.metadata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replyToMessageId => $composableBuilder(
    column: $table.replyToMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOptimistic => $composableBuilder(
    column: $table.isOptimistic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedForEveryoneAt => $composableBuilder(
    column: $table.deletedForEveryoneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editCount => $composableBuilder(
    column: $table.editCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureCode => $composableBuilder(
    column: $table.failureCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMessagesTable> {
  $$LocalMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get clientMessageId => $composableBuilder(
    column: $table.clientMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get messageType => $composableBuilder(
    column: $table.messageType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textContent => $composableBuilder(
    column: $table.textContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadata =>
      $composableBuilder(column: $table.metadata, builder: (column) => column);

  GeneratedColumn<String> get replyToMessageId => $composableBuilder(
    column: $table.replyToMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOptimistic => $composableBuilder(
    column: $table.isOptimistic,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedForEveryoneAt => $composableBuilder(
    column: $table.deletedForEveryoneAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get editedAt =>
      $composableBuilder(column: $table.editedAt, builder: (column) => column);

  GeneratedColumn<int> get editCount =>
      $composableBuilder(column: $table.editCount, builder: (column) => column);

  GeneratedColumn<String> get failureCode => $composableBuilder(
    column: $table.failureCode,
    builder: (column) => column,
  );
}

class $$LocalMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMessagesTable,
          LocalMessage,
          $$LocalMessagesTableFilterComposer,
          $$LocalMessagesTableOrderingComposer,
          $$LocalMessagesTableAnnotationComposer,
          $$LocalMessagesTableCreateCompanionBuilder,
          $$LocalMessagesTableUpdateCompanionBuilder,
          (
            LocalMessage,
            BaseReferences<_$AppDatabase, $LocalMessagesTable, LocalMessage>,
          ),
          LocalMessage,
          PrefetchHooks Function()
        > {
  $$LocalMessagesTableTableManager(_$AppDatabase db, $LocalMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> localId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> clientMessageId = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String> messageType = const Value.absent(),
                Value<String?> textContent = const Value.absent(),
                Value<String> metadata = const Value.absent(),
                Value<String?> replyToMessageId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<String> deliveryStatus = const Value.absent(),
                Value<bool> isOptimistic = const Value.absent(),
                Value<DateTime?> deletedForEveryoneAt = const Value.absent(),
                Value<DateTime?> editedAt = const Value.absent(),
                Value<int> editCount = const Value.absent(),
                Value<String?> failureCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessagesCompanion(
                localId: localId,
                serverId: serverId,
                clientMessageId: clientMessageId,
                conversationId: conversationId,
                senderId: senderId,
                messageType: messageType,
                textContent: textContent,
                metadata: metadata,
                replyToMessageId: replyToMessageId,
                createdAt: createdAt,
                serverUpdatedAt: serverUpdatedAt,
                deliveryStatus: deliveryStatus,
                isOptimistic: isOptimistic,
                deletedForEveryoneAt: deletedForEveryoneAt,
                editedAt: editedAt,
                editCount: editCount,
                failureCode: failureCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String localId,
                Value<String?> serverId = const Value.absent(),
                required String clientMessageId,
                required String conversationId,
                required String senderId,
                required String messageType,
                Value<String?> textContent = const Value.absent(),
                Value<String> metadata = const Value.absent(),
                Value<String?> replyToMessageId = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                required String deliveryStatus,
                Value<bool> isOptimistic = const Value.absent(),
                Value<DateTime?> deletedForEveryoneAt = const Value.absent(),
                Value<DateTime?> editedAt = const Value.absent(),
                Value<int> editCount = const Value.absent(),
                Value<String?> failureCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessagesCompanion.insert(
                localId: localId,
                serverId: serverId,
                clientMessageId: clientMessageId,
                conversationId: conversationId,
                senderId: senderId,
                messageType: messageType,
                textContent: textContent,
                metadata: metadata,
                replyToMessageId: replyToMessageId,
                createdAt: createdAt,
                serverUpdatedAt: serverUpdatedAt,
                deliveryStatus: deliveryStatus,
                isOptimistic: isOptimistic,
                deletedForEveryoneAt: deletedForEveryoneAt,
                editedAt: editedAt,
                editCount: editCount,
                failureCode: failureCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMessagesTable,
      LocalMessage,
      $$LocalMessagesTableFilterComposer,
      $$LocalMessagesTableOrderingComposer,
      $$LocalMessagesTableAnnotationComposer,
      $$LocalMessagesTableCreateCompanionBuilder,
      $$LocalMessagesTableUpdateCompanionBuilder,
      (
        LocalMessage,
        BaseReferences<_$AppDatabase, $LocalMessagesTable, LocalMessage>,
      ),
      LocalMessage,
      PrefetchHooks Function()
    >;
typedef $$LocalMembersTableCreateCompanionBuilder =
    LocalMembersCompanion Function({
      required String userId,
      required String conversationId,
      Value<String?> role,
      Value<String?> displayName,
      Value<String?> avatarPath,
      Value<int> rowid,
    });
typedef $$LocalMembersTableUpdateCompanionBuilder =
    LocalMembersCompanion Function({
      Value<String> userId,
      Value<String> conversationId,
      Value<String?> role,
      Value<String?> displayName,
      Value<String?> avatarPath,
      Value<int> rowid,
    });

class $$LocalMembersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMembersTable> {
  $$LocalMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMembersTable> {
  $$LocalMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMembersTable> {
  $$LocalMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );
}

class $$LocalMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMembersTable,
          LocalMember,
          $$LocalMembersTableFilterComposer,
          $$LocalMembersTableOrderingComposer,
          $$LocalMembersTableAnnotationComposer,
          $$LocalMembersTableCreateCompanionBuilder,
          $$LocalMembersTableUpdateCompanionBuilder,
          (
            LocalMember,
            BaseReferences<_$AppDatabase, $LocalMembersTable, LocalMember>,
          ),
          LocalMember,
          PrefetchHooks Function()
        > {
  $$LocalMembersTableTableManager(_$AppDatabase db, $LocalMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMembersCompanion(
                userId: userId,
                conversationId: conversationId,
                role: role,
                displayName: displayName,
                avatarPath: avatarPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String conversationId,
                Value<String?> role = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMembersCompanion.insert(
                userId: userId,
                conversationId: conversationId,
                role: role,
                displayName: displayName,
                avatarPath: avatarPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMembersTable,
      LocalMember,
      $$LocalMembersTableFilterComposer,
      $$LocalMembersTableOrderingComposer,
      $$LocalMembersTableAnnotationComposer,
      $$LocalMembersTableCreateCompanionBuilder,
      $$LocalMembersTableUpdateCompanionBuilder,
      (
        LocalMember,
        BaseReferences<_$AppDatabase, $LocalMembersTable, LocalMember>,
      ),
      LocalMember,
      PrefetchHooks Function()
    >;
typedef $$LocalSyncStateTableCreateCompanionBuilder =
    LocalSyncStateCompanion Function({
      required String userId,
      required String entityType,
      Value<String?> syncCursor,
      Value<DateTime?> lastSuccessfulSyncAt,
      Value<String?> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalSyncStateTableUpdateCompanionBuilder =
    LocalSyncStateCompanion Function({
      Value<String> userId,
      Value<String> entityType,
      Value<String?> syncCursor,
      Value<DateTime?> lastSuccessfulSyncAt,
      Value<String?> syncStatus,
      Value<int> rowid,
    });

class $$LocalSyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSyncStateTable> {
  $$LocalSyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncCursor => $composableBuilder(
    column: $table.syncCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSyncStateTable> {
  $$LocalSyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncCursor => $composableBuilder(
    column: $table.syncCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSyncStateTable> {
  $$LocalSyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncCursor => $composableBuilder(
    column: $table.syncCursor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalSyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSyncStateTable,
          LocalSyncStateData,
          $$LocalSyncStateTableFilterComposer,
          $$LocalSyncStateTableOrderingComposer,
          $$LocalSyncStateTableAnnotationComposer,
          $$LocalSyncStateTableCreateCompanionBuilder,
          $$LocalSyncStateTableUpdateCompanionBuilder,
          (
            LocalSyncStateData,
            BaseReferences<
              _$AppDatabase,
              $LocalSyncStateTable,
              LocalSyncStateData
            >,
          ),
          LocalSyncStateData,
          PrefetchHooks Function()
        > {
  $$LocalSyncStateTableTableManager(
    _$AppDatabase db,
    $LocalSyncStateTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String?> syncCursor = const Value.absent(),
                Value<DateTime?> lastSuccessfulSyncAt = const Value.absent(),
                Value<String?> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSyncStateCompanion(
                userId: userId,
                entityType: entityType,
                syncCursor: syncCursor,
                lastSuccessfulSyncAt: lastSuccessfulSyncAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String entityType,
                Value<String?> syncCursor = const Value.absent(),
                Value<DateTime?> lastSuccessfulSyncAt = const Value.absent(),
                Value<String?> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSyncStateCompanion.insert(
                userId: userId,
                entityType: entityType,
                syncCursor: syncCursor,
                lastSuccessfulSyncAt: lastSuccessfulSyncAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSyncStateTable,
      LocalSyncStateData,
      $$LocalSyncStateTableFilterComposer,
      $$LocalSyncStateTableOrderingComposer,
      $$LocalSyncStateTableAnnotationComposer,
      $$LocalSyncStateTableCreateCompanionBuilder,
      $$LocalSyncStateTableUpdateCompanionBuilder,
      (
        LocalSyncStateData,
        BaseReferences<_$AppDatabase, $LocalSyncStateTable, LocalSyncStateData>,
      ),
      LocalSyncStateData,
      PrefetchHooks Function()
    >;
typedef $$LocalProfilesTableCreateCompanionBuilder =
    LocalProfilesCompanion Function({
      required String id,
      Value<String?> username,
      Value<String?> displayName,
      Value<String?> avatarPath,
      Value<String?> bio,
      Value<int> rowid,
    });
typedef $$LocalProfilesTableUpdateCompanionBuilder =
    LocalProfilesCompanion Function({
      Value<String> id,
      Value<String?> username,
      Value<String?> displayName,
      Value<String?> avatarPath,
      Value<String?> bio,
      Value<int> rowid,
    });

class $$LocalProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);
}

class $$LocalProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalProfilesTable,
          LocalProfile,
          $$LocalProfilesTableFilterComposer,
          $$LocalProfilesTableOrderingComposer,
          $$LocalProfilesTableAnnotationComposer,
          $$LocalProfilesTableCreateCompanionBuilder,
          $$LocalProfilesTableUpdateCompanionBuilder,
          (
            LocalProfile,
            BaseReferences<_$AppDatabase, $LocalProfilesTable, LocalProfile>,
          ),
          LocalProfile,
          PrefetchHooks Function()
        > {
  $$LocalProfilesTableTableManager(_$AppDatabase db, $LocalProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalProfilesCompanion(
                id: id,
                username: username,
                displayName: displayName,
                avatarPath: avatarPath,
                bio: bio,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> username = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalProfilesCompanion.insert(
                id: id,
                username: username,
                displayName: displayName,
                avatarPath: avatarPath,
                bio: bio,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalProfilesTable,
      LocalProfile,
      $$LocalProfilesTableFilterComposer,
      $$LocalProfilesTableOrderingComposer,
      $$LocalProfilesTableAnnotationComposer,
      $$LocalProfilesTableCreateCompanionBuilder,
      $$LocalProfilesTableUpdateCompanionBuilder,
      (
        LocalProfile,
        BaseReferences<_$AppDatabase, $LocalProfilesTable, LocalProfile>,
      ),
      LocalProfile,
      PrefetchHooks Function()
    >;
typedef $$LocalConnectionRequestsTableCreateCompanionBuilder =
    LocalConnectionRequestsCompanion Function({
      required String id,
      required String requesterId,
      required String recipientId,
      required String direction,
      required String status,
      required DateTime createdAt,
      Value<DateTime?> respondedAt,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$LocalConnectionRequestsTableUpdateCompanionBuilder =
    LocalConnectionRequestsCompanion Function({
      Value<String> id,
      Value<String> requesterId,
      Value<String> recipientId,
      Value<String> direction,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime?> respondedAt,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$LocalConnectionRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalConnectionRequestsTable> {
  $$LocalConnectionRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requesterId => $composableBuilder(
    column: $table.requesterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalConnectionRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalConnectionRequestsTable> {
  $$LocalConnectionRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requesterId => $composableBuilder(
    column: $table.requesterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalConnectionRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalConnectionRequestsTable> {
  $$LocalConnectionRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get requesterId => $composableBuilder(
    column: $table.requesterId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$LocalConnectionRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalConnectionRequestsTable,
          LocalConnectionRequest,
          $$LocalConnectionRequestsTableFilterComposer,
          $$LocalConnectionRequestsTableOrderingComposer,
          $$LocalConnectionRequestsTableAnnotationComposer,
          $$LocalConnectionRequestsTableCreateCompanionBuilder,
          $$LocalConnectionRequestsTableUpdateCompanionBuilder,
          (
            LocalConnectionRequest,
            BaseReferences<
              _$AppDatabase,
              $LocalConnectionRequestsTable,
              LocalConnectionRequest
            >,
          ),
          LocalConnectionRequest,
          PrefetchHooks Function()
        > {
  $$LocalConnectionRequestsTableTableManager(
    _$AppDatabase db,
    $LocalConnectionRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalConnectionRequestsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalConnectionRequestsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalConnectionRequestsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> requesterId = const Value.absent(),
                Value<String> recipientId = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> respondedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalConnectionRequestsCompanion(
                id: id,
                requesterId: requesterId,
                recipientId: recipientId,
                direction: direction,
                status: status,
                createdAt: createdAt,
                respondedAt: respondedAt,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String requesterId,
                required String recipientId,
                required String direction,
                required String status,
                required DateTime createdAt,
                Value<DateTime?> respondedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalConnectionRequestsCompanion.insert(
                id: id,
                requesterId: requesterId,
                recipientId: recipientId,
                direction: direction,
                status: status,
                createdAt: createdAt,
                respondedAt: respondedAt,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalConnectionRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalConnectionRequestsTable,
      LocalConnectionRequest,
      $$LocalConnectionRequestsTableFilterComposer,
      $$LocalConnectionRequestsTableOrderingComposer,
      $$LocalConnectionRequestsTableAnnotationComposer,
      $$LocalConnectionRequestsTableCreateCompanionBuilder,
      $$LocalConnectionRequestsTableUpdateCompanionBuilder,
      (
        LocalConnectionRequest,
        BaseReferences<
          _$AppDatabase,
          $LocalConnectionRequestsTable,
          LocalConnectionRequest
        >,
      ),
      LocalConnectionRequest,
      PrefetchHooks Function()
    >;
typedef $$LocalConnectionsTableCreateCompanionBuilder =
    LocalConnectionsCompanion Function({
      required String connectionId,
      required String otherUserId,
      required DateTime acceptedAt,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$LocalConnectionsTableUpdateCompanionBuilder =
    LocalConnectionsCompanion Function({
      Value<String> connectionId,
      Value<String> otherUserId,
      Value<DateTime> acceptedAt,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$LocalConnectionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalConnectionsTable> {
  $$LocalConnectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get connectionId => $composableBuilder(
    column: $table.connectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get otherUserId => $composableBuilder(
    column: $table.otherUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalConnectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalConnectionsTable> {
  $$LocalConnectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get connectionId => $composableBuilder(
    column: $table.connectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get otherUserId => $composableBuilder(
    column: $table.otherUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalConnectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalConnectionsTable> {
  $$LocalConnectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get connectionId => $composableBuilder(
    column: $table.connectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get otherUserId => $composableBuilder(
    column: $table.otherUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$LocalConnectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalConnectionsTable,
          LocalConnection,
          $$LocalConnectionsTableFilterComposer,
          $$LocalConnectionsTableOrderingComposer,
          $$LocalConnectionsTableAnnotationComposer,
          $$LocalConnectionsTableCreateCompanionBuilder,
          $$LocalConnectionsTableUpdateCompanionBuilder,
          (
            LocalConnection,
            BaseReferences<
              _$AppDatabase,
              $LocalConnectionsTable,
              LocalConnection
            >,
          ),
          LocalConnection,
          PrefetchHooks Function()
        > {
  $$LocalConnectionsTableTableManager(
    _$AppDatabase db,
    $LocalConnectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalConnectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalConnectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalConnectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> connectionId = const Value.absent(),
                Value<String> otherUserId = const Value.absent(),
                Value<DateTime> acceptedAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalConnectionsCompanion(
                connectionId: connectionId,
                otherUserId: otherUserId,
                acceptedAt: acceptedAt,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String connectionId,
                required String otherUserId,
                required DateTime acceptedAt,
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalConnectionsCompanion.insert(
                connectionId: connectionId,
                otherUserId: otherUserId,
                acceptedAt: acceptedAt,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalConnectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalConnectionsTable,
      LocalConnection,
      $$LocalConnectionsTableFilterComposer,
      $$LocalConnectionsTableOrderingComposer,
      $$LocalConnectionsTableAnnotationComposer,
      $$LocalConnectionsTableCreateCompanionBuilder,
      $$LocalConnectionsTableUpdateCompanionBuilder,
      (
        LocalConnection,
        BaseReferences<_$AppDatabase, $LocalConnectionsTable, LocalConnection>,
      ),
      LocalConnection,
      PrefetchHooks Function()
    >;
typedef $$LocalBlockedUsersTableCreateCompanionBuilder =
    LocalBlockedUsersCompanion Function({
      required String blockedUserId,
      required DateTime blockedAt,
      Value<int> rowid,
    });
typedef $$LocalBlockedUsersTableUpdateCompanionBuilder =
    LocalBlockedUsersCompanion Function({
      Value<String> blockedUserId,
      Value<DateTime> blockedAt,
      Value<int> rowid,
    });

class $$LocalBlockedUsersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalBlockedUsersTable> {
  $$LocalBlockedUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get blockedUserId => $composableBuilder(
    column: $table.blockedUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get blockedAt => $composableBuilder(
    column: $table.blockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalBlockedUsersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalBlockedUsersTable> {
  $$LocalBlockedUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get blockedUserId => $composableBuilder(
    column: $table.blockedUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get blockedAt => $composableBuilder(
    column: $table.blockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalBlockedUsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalBlockedUsersTable> {
  $$LocalBlockedUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get blockedUserId => $composableBuilder(
    column: $table.blockedUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get blockedAt =>
      $composableBuilder(column: $table.blockedAt, builder: (column) => column);
}

class $$LocalBlockedUsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalBlockedUsersTable,
          LocalBlockedUser,
          $$LocalBlockedUsersTableFilterComposer,
          $$LocalBlockedUsersTableOrderingComposer,
          $$LocalBlockedUsersTableAnnotationComposer,
          $$LocalBlockedUsersTableCreateCompanionBuilder,
          $$LocalBlockedUsersTableUpdateCompanionBuilder,
          (
            LocalBlockedUser,
            BaseReferences<
              _$AppDatabase,
              $LocalBlockedUsersTable,
              LocalBlockedUser
            >,
          ),
          LocalBlockedUser,
          PrefetchHooks Function()
        > {
  $$LocalBlockedUsersTableTableManager(
    _$AppDatabase db,
    $LocalBlockedUsersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalBlockedUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalBlockedUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalBlockedUsersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> blockedUserId = const Value.absent(),
                Value<DateTime> blockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalBlockedUsersCompanion(
                blockedUserId: blockedUserId,
                blockedAt: blockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String blockedUserId,
                required DateTime blockedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalBlockedUsersCompanion.insert(
                blockedUserId: blockedUserId,
                blockedAt: blockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalBlockedUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalBlockedUsersTable,
      LocalBlockedUser,
      $$LocalBlockedUsersTableFilterComposer,
      $$LocalBlockedUsersTableOrderingComposer,
      $$LocalBlockedUsersTableAnnotationComposer,
      $$LocalBlockedUsersTableCreateCompanionBuilder,
      $$LocalBlockedUsersTableUpdateCompanionBuilder,
      (
        LocalBlockedUser,
        BaseReferences<
          _$AppDatabase,
          $LocalBlockedUsersTable,
          LocalBlockedUser
        >,
      ),
      LocalBlockedUser,
      PrefetchHooks Function()
    >;
typedef $$LocalContactMatchesTableCreateCompanionBuilder =
    LocalContactMatchesCompanion Function({
      required String matchedUserId,
      Value<String?> optionalLocalContactLabel,
      required DateTime matchedAt,
      Value<int> rowid,
    });
typedef $$LocalContactMatchesTableUpdateCompanionBuilder =
    LocalContactMatchesCompanion Function({
      Value<String> matchedUserId,
      Value<String?> optionalLocalContactLabel,
      Value<DateTime> matchedAt,
      Value<int> rowid,
    });

class $$LocalContactMatchesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalContactMatchesTable> {
  $$LocalContactMatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get matchedUserId => $composableBuilder(
    column: $table.matchedUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionalLocalContactLabel => $composableBuilder(
    column: $table.optionalLocalContactLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get matchedAt => $composableBuilder(
    column: $table.matchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalContactMatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalContactMatchesTable> {
  $$LocalContactMatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get matchedUserId => $composableBuilder(
    column: $table.matchedUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionalLocalContactLabel => $composableBuilder(
    column: $table.optionalLocalContactLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get matchedAt => $composableBuilder(
    column: $table.matchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalContactMatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalContactMatchesTable> {
  $$LocalContactMatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get matchedUserId => $composableBuilder(
    column: $table.matchedUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionalLocalContactLabel => $composableBuilder(
    column: $table.optionalLocalContactLabel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get matchedAt =>
      $composableBuilder(column: $table.matchedAt, builder: (column) => column);
}

class $$LocalContactMatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalContactMatchesTable,
          LocalContactMatche,
          $$LocalContactMatchesTableFilterComposer,
          $$LocalContactMatchesTableOrderingComposer,
          $$LocalContactMatchesTableAnnotationComposer,
          $$LocalContactMatchesTableCreateCompanionBuilder,
          $$LocalContactMatchesTableUpdateCompanionBuilder,
          (
            LocalContactMatche,
            BaseReferences<
              _$AppDatabase,
              $LocalContactMatchesTable,
              LocalContactMatche
            >,
          ),
          LocalContactMatche,
          PrefetchHooks Function()
        > {
  $$LocalContactMatchesTableTableManager(
    _$AppDatabase db,
    $LocalContactMatchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalContactMatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalContactMatchesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalContactMatchesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> matchedUserId = const Value.absent(),
                Value<String?> optionalLocalContactLabel = const Value.absent(),
                Value<DateTime> matchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalContactMatchesCompanion(
                matchedUserId: matchedUserId,
                optionalLocalContactLabel: optionalLocalContactLabel,
                matchedAt: matchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String matchedUserId,
                Value<String?> optionalLocalContactLabel = const Value.absent(),
                required DateTime matchedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalContactMatchesCompanion.insert(
                matchedUserId: matchedUserId,
                optionalLocalContactLabel: optionalLocalContactLabel,
                matchedAt: matchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalContactMatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalContactMatchesTable,
      LocalContactMatche,
      $$LocalContactMatchesTableFilterComposer,
      $$LocalContactMatchesTableOrderingComposer,
      $$LocalContactMatchesTableAnnotationComposer,
      $$LocalContactMatchesTableCreateCompanionBuilder,
      $$LocalContactMatchesTableUpdateCompanionBuilder,
      (
        LocalContactMatche,
        BaseReferences<
          _$AppDatabase,
          $LocalContactMatchesTable,
          LocalContactMatche
        >,
      ),
      LocalContactMatche,
      PrefetchHooks Function()
    >;
typedef $$LocalHypesTableCreateCompanionBuilder =
    LocalHypesCompanion Function({
      required String id,
      required String senderId,
      required String recipientId,
      required DateTime createdAt,
      Value<DateTime?> seenAt,
      Value<int> rowid,
    });
typedef $$LocalHypesTableUpdateCompanionBuilder =
    LocalHypesCompanion Function({
      Value<String> id,
      Value<String> senderId,
      Value<String> recipientId,
      Value<DateTime> createdAt,
      Value<DateTime?> seenAt,
      Value<int> rowid,
    });

class $$LocalHypesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalHypesTable> {
  $$LocalHypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalHypesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalHypesTable> {
  $$LocalHypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalHypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalHypesTable> {
  $$LocalHypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get seenAt =>
      $composableBuilder(column: $table.seenAt, builder: (column) => column);
}

class $$LocalHypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalHypesTable,
          LocalHype,
          $$LocalHypesTableFilterComposer,
          $$LocalHypesTableOrderingComposer,
          $$LocalHypesTableAnnotationComposer,
          $$LocalHypesTableCreateCompanionBuilder,
          $$LocalHypesTableUpdateCompanionBuilder,
          (
            LocalHype,
            BaseReferences<_$AppDatabase, $LocalHypesTable, LocalHype>,
          ),
          LocalHype,
          PrefetchHooks Function()
        > {
  $$LocalHypesTableTableManager(_$AppDatabase db, $LocalHypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalHypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalHypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalHypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String> recipientId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> seenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalHypesCompanion(
                id: id,
                senderId: senderId,
                recipientId: recipientId,
                createdAt: createdAt,
                seenAt: seenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String senderId,
                required String recipientId,
                required DateTime createdAt,
                Value<DateTime?> seenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalHypesCompanion.insert(
                id: id,
                senderId: senderId,
                recipientId: recipientId,
                createdAt: createdAt,
                seenAt: seenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalHypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalHypesTable,
      LocalHype,
      $$LocalHypesTableFilterComposer,
      $$LocalHypesTableOrderingComposer,
      $$LocalHypesTableAnnotationComposer,
      $$LocalHypesTableCreateCompanionBuilder,
      $$LocalHypesTableUpdateCompanionBuilder,
      (LocalHype, BaseReferences<_$AppDatabase, $LocalHypesTable, LocalHype>),
      LocalHype,
      PrefetchHooks Function()
    >;
typedef $$LocalSocialSyncStateTableCreateCompanionBuilder =
    LocalSocialSyncStateCompanion Function({
      required String userId,
      Value<String?> syncCursor,
      Value<DateTime?> lastSuccessfulSyncAt,
      Value<String?> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalSocialSyncStateTableUpdateCompanionBuilder =
    LocalSocialSyncStateCompanion Function({
      Value<String> userId,
      Value<String?> syncCursor,
      Value<DateTime?> lastSuccessfulSyncAt,
      Value<String?> syncStatus,
      Value<int> rowid,
    });

class $$LocalSocialSyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSocialSyncStateTable> {
  $$LocalSocialSyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncCursor => $composableBuilder(
    column: $table.syncCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSocialSyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSocialSyncStateTable> {
  $$LocalSocialSyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncCursor => $composableBuilder(
    column: $table.syncCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSocialSyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSocialSyncStateTable> {
  $$LocalSocialSyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get syncCursor => $composableBuilder(
    column: $table.syncCursor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessfulSyncAt => $composableBuilder(
    column: $table.lastSuccessfulSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalSocialSyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSocialSyncStateTable,
          LocalSocialSyncStateData,
          $$LocalSocialSyncStateTableFilterComposer,
          $$LocalSocialSyncStateTableOrderingComposer,
          $$LocalSocialSyncStateTableAnnotationComposer,
          $$LocalSocialSyncStateTableCreateCompanionBuilder,
          $$LocalSocialSyncStateTableUpdateCompanionBuilder,
          (
            LocalSocialSyncStateData,
            BaseReferences<
              _$AppDatabase,
              $LocalSocialSyncStateTable,
              LocalSocialSyncStateData
            >,
          ),
          LocalSocialSyncStateData,
          PrefetchHooks Function()
        > {
  $$LocalSocialSyncStateTableTableManager(
    _$AppDatabase db,
    $LocalSocialSyncStateTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSocialSyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSocialSyncStateTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalSocialSyncStateTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String?> syncCursor = const Value.absent(),
                Value<DateTime?> lastSuccessfulSyncAt = const Value.absent(),
                Value<String?> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSocialSyncStateCompanion(
                userId: userId,
                syncCursor: syncCursor,
                lastSuccessfulSyncAt: lastSuccessfulSyncAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<String?> syncCursor = const Value.absent(),
                Value<DateTime?> lastSuccessfulSyncAt = const Value.absent(),
                Value<String?> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSocialSyncStateCompanion.insert(
                userId: userId,
                syncCursor: syncCursor,
                lastSuccessfulSyncAt: lastSuccessfulSyncAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSocialSyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSocialSyncStateTable,
      LocalSocialSyncStateData,
      $$LocalSocialSyncStateTableFilterComposer,
      $$LocalSocialSyncStateTableOrderingComposer,
      $$LocalSocialSyncStateTableAnnotationComposer,
      $$LocalSocialSyncStateTableCreateCompanionBuilder,
      $$LocalSocialSyncStateTableUpdateCompanionBuilder,
      (
        LocalSocialSyncStateData,
        BaseReferences<
          _$AppDatabase,
          $LocalSocialSyncStateTable,
          LocalSocialSyncStateData
        >,
      ),
      LocalSocialSyncStateData,
      PrefetchHooks Function()
    >;
typedef $$LocalMessageAttachmentsTableCreateCompanionBuilder =
    LocalMessageAttachmentsCompanion Function({
      required String localId,
      Value<String?> serverId,
      Value<String?> uploadIntentId,
      required String localMessageId,
      Value<String?> serverMessageId,
      required String conversationId,
      required String attachmentKind,
      Value<String> storageBucket,
      Value<String?> storagePath,
      Value<String?> thumbnailPath,
      Value<String?> localFilePath,
      Value<String?> localThumbnailPath,
      Value<String?> mimeType,
      Value<String?> originalFilename,
      Value<int?> fileSize,
      Value<int?> width,
      Value<int?> height,
      Value<int?> durationMs,
      Value<int> sortOrder,
      Value<String?> uploadStatus,
      Value<double> uploadProgress,
      Value<String?> downloadStatus,
      Value<String?> failureCode,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$LocalMessageAttachmentsTableUpdateCompanionBuilder =
    LocalMessageAttachmentsCompanion Function({
      Value<String> localId,
      Value<String?> serverId,
      Value<String?> uploadIntentId,
      Value<String> localMessageId,
      Value<String?> serverMessageId,
      Value<String> conversationId,
      Value<String> attachmentKind,
      Value<String> storageBucket,
      Value<String?> storagePath,
      Value<String?> thumbnailPath,
      Value<String?> localFilePath,
      Value<String?> localThumbnailPath,
      Value<String?> mimeType,
      Value<String?> originalFilename,
      Value<int?> fileSize,
      Value<int?> width,
      Value<int?> height,
      Value<int?> durationMs,
      Value<int> sortOrder,
      Value<String?> uploadStatus,
      Value<double> uploadProgress,
      Value<String?> downloadStatus,
      Value<String?> failureCode,
      Value<DateTime?> serverUpdatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$LocalMessageAttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMessageAttachmentsTable> {
  $$LocalMessageAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadIntentId => $composableBuilder(
    column: $table.uploadIntentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localMessageId => $composableBuilder(
    column: $table.localMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverMessageId => $composableBuilder(
    column: $table.serverMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentKind => $composableBuilder(
    column: $table.attachmentKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storageBucket => $composableBuilder(
    column: $table.storageBucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storagePath => $composableBuilder(
    column: $table.storagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localThumbnailPath => $composableBuilder(
    column: $table.localThumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFilename => $composableBuilder(
    column: $table.originalFilename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get uploadProgress => $composableBuilder(
    column: $table.uploadProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureCode => $composableBuilder(
    column: $table.failureCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMessageAttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMessageAttachmentsTable> {
  $$LocalMessageAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadIntentId => $composableBuilder(
    column: $table.uploadIntentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localMessageId => $composableBuilder(
    column: $table.localMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverMessageId => $composableBuilder(
    column: $table.serverMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentKind => $composableBuilder(
    column: $table.attachmentKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storageBucket => $composableBuilder(
    column: $table.storageBucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storagePath => $composableBuilder(
    column: $table.storagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localThumbnailPath => $composableBuilder(
    column: $table.localThumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFilename => $composableBuilder(
    column: $table.originalFilename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get uploadProgress => $composableBuilder(
    column: $table.uploadProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureCode => $composableBuilder(
    column: $table.failureCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMessageAttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMessageAttachmentsTable> {
  $$LocalMessageAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get uploadIntentId => $composableBuilder(
    column: $table.uploadIntentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localMessageId => $composableBuilder(
    column: $table.localMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverMessageId => $composableBuilder(
    column: $table.serverMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attachmentKind => $composableBuilder(
    column: $table.attachmentKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storageBucket => $composableBuilder(
    column: $table.storageBucket,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storagePath => $composableBuilder(
    column: $table.storagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localThumbnailPath => $composableBuilder(
    column: $table.localThumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get originalFilename => $composableBuilder(
    column: $table.originalFilename,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get uploadStatus => $composableBuilder(
    column: $table.uploadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<double> get uploadProgress => $composableBuilder(
    column: $table.uploadProgress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get failureCode => $composableBuilder(
    column: $table.failureCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalMessageAttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMessageAttachmentsTable,
          LocalMessageAttachment,
          $$LocalMessageAttachmentsTableFilterComposer,
          $$LocalMessageAttachmentsTableOrderingComposer,
          $$LocalMessageAttachmentsTableAnnotationComposer,
          $$LocalMessageAttachmentsTableCreateCompanionBuilder,
          $$LocalMessageAttachmentsTableUpdateCompanionBuilder,
          (
            LocalMessageAttachment,
            BaseReferences<
              _$AppDatabase,
              $LocalMessageAttachmentsTable,
              LocalMessageAttachment
            >,
          ),
          LocalMessageAttachment,
          PrefetchHooks Function()
        > {
  $$LocalMessageAttachmentsTableTableManager(
    _$AppDatabase db,
    $LocalMessageAttachmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMessageAttachmentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalMessageAttachmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalMessageAttachmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> localId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String?> uploadIntentId = const Value.absent(),
                Value<String> localMessageId = const Value.absent(),
                Value<String?> serverMessageId = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> attachmentKind = const Value.absent(),
                Value<String> storageBucket = const Value.absent(),
                Value<String?> storagePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> localThumbnailPath = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<String?> originalFilename = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> uploadStatus = const Value.absent(),
                Value<double> uploadProgress = const Value.absent(),
                Value<String?> downloadStatus = const Value.absent(),
                Value<String?> failureCode = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessageAttachmentsCompanion(
                localId: localId,
                serverId: serverId,
                uploadIntentId: uploadIntentId,
                localMessageId: localMessageId,
                serverMessageId: serverMessageId,
                conversationId: conversationId,
                attachmentKind: attachmentKind,
                storageBucket: storageBucket,
                storagePath: storagePath,
                thumbnailPath: thumbnailPath,
                localFilePath: localFilePath,
                localThumbnailPath: localThumbnailPath,
                mimeType: mimeType,
                originalFilename: originalFilename,
                fileSize: fileSize,
                width: width,
                height: height,
                durationMs: durationMs,
                sortOrder: sortOrder,
                uploadStatus: uploadStatus,
                uploadProgress: uploadProgress,
                downloadStatus: downloadStatus,
                failureCode: failureCode,
                serverUpdatedAt: serverUpdatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String localId,
                Value<String?> serverId = const Value.absent(),
                Value<String?> uploadIntentId = const Value.absent(),
                required String localMessageId,
                Value<String?> serverMessageId = const Value.absent(),
                required String conversationId,
                required String attachmentKind,
                Value<String> storageBucket = const Value.absent(),
                Value<String?> storagePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> localThumbnailPath = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<String?> originalFilename = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> uploadStatus = const Value.absent(),
                Value<double> uploadProgress = const Value.absent(),
                Value<String?> downloadStatus = const Value.absent(),
                Value<String?> failureCode = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessageAttachmentsCompanion.insert(
                localId: localId,
                serverId: serverId,
                uploadIntentId: uploadIntentId,
                localMessageId: localMessageId,
                serverMessageId: serverMessageId,
                conversationId: conversationId,
                attachmentKind: attachmentKind,
                storageBucket: storageBucket,
                storagePath: storagePath,
                thumbnailPath: thumbnailPath,
                localFilePath: localFilePath,
                localThumbnailPath: localThumbnailPath,
                mimeType: mimeType,
                originalFilename: originalFilename,
                fileSize: fileSize,
                width: width,
                height: height,
                durationMs: durationMs,
                sortOrder: sortOrder,
                uploadStatus: uploadStatus,
                uploadProgress: uploadProgress,
                downloadStatus: downloadStatus,
                failureCode: failureCode,
                serverUpdatedAt: serverUpdatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMessageAttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMessageAttachmentsTable,
      LocalMessageAttachment,
      $$LocalMessageAttachmentsTableFilterComposer,
      $$LocalMessageAttachmentsTableOrderingComposer,
      $$LocalMessageAttachmentsTableAnnotationComposer,
      $$LocalMessageAttachmentsTableCreateCompanionBuilder,
      $$LocalMessageAttachmentsTableUpdateCompanionBuilder,
      (
        LocalMessageAttachment,
        BaseReferences<
          _$AppDatabase,
          $LocalMessageAttachmentsTable,
          LocalMessageAttachment
        >,
      ),
      LocalMessageAttachment,
      PrefetchHooks Function()
    >;
typedef $$LocalGroupPermissionsTableCreateCompanionBuilder =
    LocalGroupPermissionsCompanion Function({
      required String conversationId,
      Value<bool> membersCanSendMessages,
      Value<bool> membersCanSendMedia,
      Value<bool> membersCanAddMembers,
      Value<bool> membersCanEditGroupInfo,
      Value<bool> membersCanCreateInvites,
      Value<bool> joinApprovalRequired,
      Value<bool> moderatorsCanRemoveMessages,
      Value<bool> moderatorsCanPinMessages,
      Value<bool> moderatorsCanApproveRequests,
      Value<int> version,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$LocalGroupPermissionsTableUpdateCompanionBuilder =
    LocalGroupPermissionsCompanion Function({
      Value<String> conversationId,
      Value<bool> membersCanSendMessages,
      Value<bool> membersCanSendMedia,
      Value<bool> membersCanAddMembers,
      Value<bool> membersCanEditGroupInfo,
      Value<bool> membersCanCreateInvites,
      Value<bool> joinApprovalRequired,
      Value<bool> moderatorsCanRemoveMessages,
      Value<bool> moderatorsCanPinMessages,
      Value<bool> moderatorsCanApproveRequests,
      Value<int> version,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$LocalGroupPermissionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalGroupPermissionsTable> {
  $$LocalGroupPermissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get membersCanSendMessages => $composableBuilder(
    column: $table.membersCanSendMessages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get membersCanSendMedia => $composableBuilder(
    column: $table.membersCanSendMedia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get membersCanAddMembers => $composableBuilder(
    column: $table.membersCanAddMembers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get membersCanEditGroupInfo => $composableBuilder(
    column: $table.membersCanEditGroupInfo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get membersCanCreateInvites => $composableBuilder(
    column: $table.membersCanCreateInvites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get joinApprovalRequired => $composableBuilder(
    column: $table.joinApprovalRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moderatorsCanRemoveMessages => $composableBuilder(
    column: $table.moderatorsCanRemoveMessages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moderatorsCanPinMessages => $composableBuilder(
    column: $table.moderatorsCanPinMessages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moderatorsCanApproveRequests => $composableBuilder(
    column: $table.moderatorsCanApproveRequests,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGroupPermissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalGroupPermissionsTable> {
  $$LocalGroupPermissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get membersCanSendMessages => $composableBuilder(
    column: $table.membersCanSendMessages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get membersCanSendMedia => $composableBuilder(
    column: $table.membersCanSendMedia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get membersCanAddMembers => $composableBuilder(
    column: $table.membersCanAddMembers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get membersCanEditGroupInfo => $composableBuilder(
    column: $table.membersCanEditGroupInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get membersCanCreateInvites => $composableBuilder(
    column: $table.membersCanCreateInvites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get joinApprovalRequired => $composableBuilder(
    column: $table.joinApprovalRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moderatorsCanRemoveMessages => $composableBuilder(
    column: $table.moderatorsCanRemoveMessages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moderatorsCanPinMessages => $composableBuilder(
    column: $table.moderatorsCanPinMessages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moderatorsCanApproveRequests => $composableBuilder(
    column: $table.moderatorsCanApproveRequests,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGroupPermissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalGroupPermissionsTable> {
  $$LocalGroupPermissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get membersCanSendMessages => $composableBuilder(
    column: $table.membersCanSendMessages,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get membersCanSendMedia => $composableBuilder(
    column: $table.membersCanSendMedia,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get membersCanAddMembers => $composableBuilder(
    column: $table.membersCanAddMembers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get membersCanEditGroupInfo => $composableBuilder(
    column: $table.membersCanEditGroupInfo,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get membersCanCreateInvites => $composableBuilder(
    column: $table.membersCanCreateInvites,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get joinApprovalRequired => $composableBuilder(
    column: $table.joinApprovalRequired,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get moderatorsCanRemoveMessages => $composableBuilder(
    column: $table.moderatorsCanRemoveMessages,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get moderatorsCanPinMessages => $composableBuilder(
    column: $table.moderatorsCanPinMessages,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get moderatorsCanApproveRequests => $composableBuilder(
    column: $table.moderatorsCanApproveRequests,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$LocalGroupPermissionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalGroupPermissionsTable,
          LocalGroupPermission,
          $$LocalGroupPermissionsTableFilterComposer,
          $$LocalGroupPermissionsTableOrderingComposer,
          $$LocalGroupPermissionsTableAnnotationComposer,
          $$LocalGroupPermissionsTableCreateCompanionBuilder,
          $$LocalGroupPermissionsTableUpdateCompanionBuilder,
          (
            LocalGroupPermission,
            BaseReferences<
              _$AppDatabase,
              $LocalGroupPermissionsTable,
              LocalGroupPermission
            >,
          ),
          LocalGroupPermission,
          PrefetchHooks Function()
        > {
  $$LocalGroupPermissionsTableTableManager(
    _$AppDatabase db,
    $LocalGroupPermissionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGroupPermissionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalGroupPermissionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalGroupPermissionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> conversationId = const Value.absent(),
                Value<bool> membersCanSendMessages = const Value.absent(),
                Value<bool> membersCanSendMedia = const Value.absent(),
                Value<bool> membersCanAddMembers = const Value.absent(),
                Value<bool> membersCanEditGroupInfo = const Value.absent(),
                Value<bool> membersCanCreateInvites = const Value.absent(),
                Value<bool> joinApprovalRequired = const Value.absent(),
                Value<bool> moderatorsCanRemoveMessages = const Value.absent(),
                Value<bool> moderatorsCanPinMessages = const Value.absent(),
                Value<bool> moderatorsCanApproveRequests = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupPermissionsCompanion(
                conversationId: conversationId,
                membersCanSendMessages: membersCanSendMessages,
                membersCanSendMedia: membersCanSendMedia,
                membersCanAddMembers: membersCanAddMembers,
                membersCanEditGroupInfo: membersCanEditGroupInfo,
                membersCanCreateInvites: membersCanCreateInvites,
                joinApprovalRequired: joinApprovalRequired,
                moderatorsCanRemoveMessages: moderatorsCanRemoveMessages,
                moderatorsCanPinMessages: moderatorsCanPinMessages,
                moderatorsCanApproveRequests: moderatorsCanApproveRequests,
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conversationId,
                Value<bool> membersCanSendMessages = const Value.absent(),
                Value<bool> membersCanSendMedia = const Value.absent(),
                Value<bool> membersCanAddMembers = const Value.absent(),
                Value<bool> membersCanEditGroupInfo = const Value.absent(),
                Value<bool> membersCanCreateInvites = const Value.absent(),
                Value<bool> joinApprovalRequired = const Value.absent(),
                Value<bool> moderatorsCanRemoveMessages = const Value.absent(),
                Value<bool> moderatorsCanPinMessages = const Value.absent(),
                Value<bool> moderatorsCanApproveRequests = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupPermissionsCompanion.insert(
                conversationId: conversationId,
                membersCanSendMessages: membersCanSendMessages,
                membersCanSendMedia: membersCanSendMedia,
                membersCanAddMembers: membersCanAddMembers,
                membersCanEditGroupInfo: membersCanEditGroupInfo,
                membersCanCreateInvites: membersCanCreateInvites,
                joinApprovalRequired: joinApprovalRequired,
                moderatorsCanRemoveMessages: moderatorsCanRemoveMessages,
                moderatorsCanPinMessages: moderatorsCanPinMessages,
                moderatorsCanApproveRequests: moderatorsCanApproveRequests,
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGroupPermissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalGroupPermissionsTable,
      LocalGroupPermission,
      $$LocalGroupPermissionsTableFilterComposer,
      $$LocalGroupPermissionsTableOrderingComposer,
      $$LocalGroupPermissionsTableAnnotationComposer,
      $$LocalGroupPermissionsTableCreateCompanionBuilder,
      $$LocalGroupPermissionsTableUpdateCompanionBuilder,
      (
        LocalGroupPermission,
        BaseReferences<
          _$AppDatabase,
          $LocalGroupPermissionsTable,
          LocalGroupPermission
        >,
      ),
      LocalGroupPermission,
      PrefetchHooks Function()
    >;
typedef $$LocalGroupInviteLinksTableCreateCompanionBuilder =
    LocalGroupInviteLinksCompanion Function({
      required String id,
      required String conversationId,
      required String tokenHash,
      Value<DateTime?> expiresAt,
      Value<int> currentUses,
      Value<int?> maximumUses,
      Value<bool> isRevoked,
      Value<bool> requiresApproval,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$LocalGroupInviteLinksTableUpdateCompanionBuilder =
    LocalGroupInviteLinksCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> tokenHash,
      Value<DateTime?> expiresAt,
      Value<int> currentUses,
      Value<int?> maximumUses,
      Value<bool> isRevoked,
      Value<bool> requiresApproval,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$LocalGroupInviteLinksTableFilterComposer
    extends Composer<_$AppDatabase, $LocalGroupInviteLinksTable> {
  $$LocalGroupInviteLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentUses => $composableBuilder(
    column: $table.currentUses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maximumUses => $composableBuilder(
    column: $table.maximumUses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRevoked => $composableBuilder(
    column: $table.isRevoked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requiresApproval => $composableBuilder(
    column: $table.requiresApproval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGroupInviteLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalGroupInviteLinksTable> {
  $$LocalGroupInviteLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentUses => $composableBuilder(
    column: $table.currentUses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maximumUses => $composableBuilder(
    column: $table.maximumUses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRevoked => $composableBuilder(
    column: $table.isRevoked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requiresApproval => $composableBuilder(
    column: $table.requiresApproval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGroupInviteLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalGroupInviteLinksTable> {
  $$LocalGroupInviteLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get currentUses => $composableBuilder(
    column: $table.currentUses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maximumUses => $composableBuilder(
    column: $table.maximumUses,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRevoked =>
      $composableBuilder(column: $table.isRevoked, builder: (column) => column);

  GeneratedColumn<bool> get requiresApproval => $composableBuilder(
    column: $table.requiresApproval,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$LocalGroupInviteLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalGroupInviteLinksTable,
          LocalGroupInviteLink,
          $$LocalGroupInviteLinksTableFilterComposer,
          $$LocalGroupInviteLinksTableOrderingComposer,
          $$LocalGroupInviteLinksTableAnnotationComposer,
          $$LocalGroupInviteLinksTableCreateCompanionBuilder,
          $$LocalGroupInviteLinksTableUpdateCompanionBuilder,
          (
            LocalGroupInviteLink,
            BaseReferences<
              _$AppDatabase,
              $LocalGroupInviteLinksTable,
              LocalGroupInviteLink
            >,
          ),
          LocalGroupInviteLink,
          PrefetchHooks Function()
        > {
  $$LocalGroupInviteLinksTableTableManager(
    _$AppDatabase db,
    $LocalGroupInviteLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGroupInviteLinksTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalGroupInviteLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalGroupInviteLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> tokenHash = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<int> currentUses = const Value.absent(),
                Value<int?> maximumUses = const Value.absent(),
                Value<bool> isRevoked = const Value.absent(),
                Value<bool> requiresApproval = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupInviteLinksCompanion(
                id: id,
                conversationId: conversationId,
                tokenHash: tokenHash,
                expiresAt: expiresAt,
                currentUses: currentUses,
                maximumUses: maximumUses,
                isRevoked: isRevoked,
                requiresApproval: requiresApproval,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String tokenHash,
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<int> currentUses = const Value.absent(),
                Value<int?> maximumUses = const Value.absent(),
                Value<bool> isRevoked = const Value.absent(),
                Value<bool> requiresApproval = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupInviteLinksCompanion.insert(
                id: id,
                conversationId: conversationId,
                tokenHash: tokenHash,
                expiresAt: expiresAt,
                currentUses: currentUses,
                maximumUses: maximumUses,
                isRevoked: isRevoked,
                requiresApproval: requiresApproval,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGroupInviteLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalGroupInviteLinksTable,
      LocalGroupInviteLink,
      $$LocalGroupInviteLinksTableFilterComposer,
      $$LocalGroupInviteLinksTableOrderingComposer,
      $$LocalGroupInviteLinksTableAnnotationComposer,
      $$LocalGroupInviteLinksTableCreateCompanionBuilder,
      $$LocalGroupInviteLinksTableUpdateCompanionBuilder,
      (
        LocalGroupInviteLink,
        BaseReferences<
          _$AppDatabase,
          $LocalGroupInviteLinksTable,
          LocalGroupInviteLink
        >,
      ),
      LocalGroupInviteLink,
      PrefetchHooks Function()
    >;
typedef $$LocalGroupJoinRequestsTableCreateCompanionBuilder =
    LocalGroupJoinRequestsCompanion Function({
      required String id,
      required String conversationId,
      required String userId,
      required String status,
      required DateTime createdAt,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$LocalGroupJoinRequestsTableUpdateCompanionBuilder =
    LocalGroupJoinRequestsCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> userId,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$LocalGroupJoinRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalGroupJoinRequestsTable> {
  $$LocalGroupJoinRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGroupJoinRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalGroupJoinRequestsTable> {
  $$LocalGroupJoinRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGroupJoinRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalGroupJoinRequestsTable> {
  $$LocalGroupJoinRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$LocalGroupJoinRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalGroupJoinRequestsTable,
          LocalGroupJoinRequest,
          $$LocalGroupJoinRequestsTableFilterComposer,
          $$LocalGroupJoinRequestsTableOrderingComposer,
          $$LocalGroupJoinRequestsTableAnnotationComposer,
          $$LocalGroupJoinRequestsTableCreateCompanionBuilder,
          $$LocalGroupJoinRequestsTableUpdateCompanionBuilder,
          (
            LocalGroupJoinRequest,
            BaseReferences<
              _$AppDatabase,
              $LocalGroupJoinRequestsTable,
              LocalGroupJoinRequest
            >,
          ),
          LocalGroupJoinRequest,
          PrefetchHooks Function()
        > {
  $$LocalGroupJoinRequestsTableTableManager(
    _$AppDatabase db,
    $LocalGroupJoinRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGroupJoinRequestsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalGroupJoinRequestsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalGroupJoinRequestsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupJoinRequestsCompanion(
                id: id,
                conversationId: conversationId,
                userId: userId,
                status: status,
                createdAt: createdAt,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String userId,
                required String status,
                required DateTime createdAt,
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupJoinRequestsCompanion.insert(
                id: id,
                conversationId: conversationId,
                userId: userId,
                status: status,
                createdAt: createdAt,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGroupJoinRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalGroupJoinRequestsTable,
      LocalGroupJoinRequest,
      $$LocalGroupJoinRequestsTableFilterComposer,
      $$LocalGroupJoinRequestsTableOrderingComposer,
      $$LocalGroupJoinRequestsTableAnnotationComposer,
      $$LocalGroupJoinRequestsTableCreateCompanionBuilder,
      $$LocalGroupJoinRequestsTableUpdateCompanionBuilder,
      (
        LocalGroupJoinRequest,
        BaseReferences<
          _$AppDatabase,
          $LocalGroupJoinRequestsTable,
          LocalGroupJoinRequest
        >,
      ),
      LocalGroupJoinRequest,
      PrefetchHooks Function()
    >;
typedef $$LocalMessageMentionsTableCreateCompanionBuilder =
    LocalMessageMentionsCompanion Function({
      required String messageId,
      required String mentionedUserId,
      Value<int> rowid,
    });
typedef $$LocalMessageMentionsTableUpdateCompanionBuilder =
    LocalMessageMentionsCompanion Function({
      Value<String> messageId,
      Value<String> mentionedUserId,
      Value<int> rowid,
    });

class $$LocalMessageMentionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMessageMentionsTable> {
  $$LocalMessageMentionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mentionedUserId => $composableBuilder(
    column: $table.mentionedUserId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMessageMentionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMessageMentionsTable> {
  $$LocalMessageMentionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mentionedUserId => $composableBuilder(
    column: $table.mentionedUserId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMessageMentionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMessageMentionsTable> {
  $$LocalMessageMentionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get mentionedUserId => $composableBuilder(
    column: $table.mentionedUserId,
    builder: (column) => column,
  );
}

class $$LocalMessageMentionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMessageMentionsTable,
          LocalMessageMention,
          $$LocalMessageMentionsTableFilterComposer,
          $$LocalMessageMentionsTableOrderingComposer,
          $$LocalMessageMentionsTableAnnotationComposer,
          $$LocalMessageMentionsTableCreateCompanionBuilder,
          $$LocalMessageMentionsTableUpdateCompanionBuilder,
          (
            LocalMessageMention,
            BaseReferences<
              _$AppDatabase,
              $LocalMessageMentionsTable,
              LocalMessageMention
            >,
          ),
          LocalMessageMention,
          PrefetchHooks Function()
        > {
  $$LocalMessageMentionsTableTableManager(
    _$AppDatabase db,
    $LocalMessageMentionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMessageMentionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMessageMentionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalMessageMentionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<String> mentionedUserId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessageMentionsCompanion(
                messageId: messageId,
                mentionedUserId: mentionedUserId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required String mentionedUserId,
                Value<int> rowid = const Value.absent(),
              }) => LocalMessageMentionsCompanion.insert(
                messageId: messageId,
                mentionedUserId: mentionedUserId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMessageMentionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMessageMentionsTable,
      LocalMessageMention,
      $$LocalMessageMentionsTableFilterComposer,
      $$LocalMessageMentionsTableOrderingComposer,
      $$LocalMessageMentionsTableAnnotationComposer,
      $$LocalMessageMentionsTableCreateCompanionBuilder,
      $$LocalMessageMentionsTableUpdateCompanionBuilder,
      (
        LocalMessageMention,
        BaseReferences<
          _$AppDatabase,
          $LocalMessageMentionsTable,
          LocalMessageMention
        >,
      ),
      LocalMessageMention,
      PrefetchHooks Function()
    >;
typedef $$LocalPinnedMessagesTableCreateCompanionBuilder =
    LocalPinnedMessagesCompanion Function({
      required String conversationId,
      required String messageId,
      required String pinnedBy,
      required DateTime pinnedAt,
      Value<int> rowid,
    });
typedef $$LocalPinnedMessagesTableUpdateCompanionBuilder =
    LocalPinnedMessagesCompanion Function({
      Value<String> conversationId,
      Value<String> messageId,
      Value<String> pinnedBy,
      Value<DateTime> pinnedAt,
      Value<int> rowid,
    });

class $$LocalPinnedMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPinnedMessagesTable> {
  $$LocalPinnedMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinnedBy => $composableBuilder(
    column: $table.pinnedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPinnedMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPinnedMessagesTable> {
  $$LocalPinnedMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinnedBy => $composableBuilder(
    column: $table.pinnedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPinnedMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPinnedMessagesTable> {
  $$LocalPinnedMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get pinnedBy =>
      $composableBuilder(column: $table.pinnedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get pinnedAt =>
      $composableBuilder(column: $table.pinnedAt, builder: (column) => column);
}

class $$LocalPinnedMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPinnedMessagesTable,
          LocalPinnedMessage,
          $$LocalPinnedMessagesTableFilterComposer,
          $$LocalPinnedMessagesTableOrderingComposer,
          $$LocalPinnedMessagesTableAnnotationComposer,
          $$LocalPinnedMessagesTableCreateCompanionBuilder,
          $$LocalPinnedMessagesTableUpdateCompanionBuilder,
          (
            LocalPinnedMessage,
            BaseReferences<
              _$AppDatabase,
              $LocalPinnedMessagesTable,
              LocalPinnedMessage
            >,
          ),
          LocalPinnedMessage,
          PrefetchHooks Function()
        > {
  $$LocalPinnedMessagesTableTableManager(
    _$AppDatabase db,
    $LocalPinnedMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPinnedMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPinnedMessagesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalPinnedMessagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> conversationId = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<String> pinnedBy = const Value.absent(),
                Value<DateTime> pinnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPinnedMessagesCompanion(
                conversationId: conversationId,
                messageId: messageId,
                pinnedBy: pinnedBy,
                pinnedAt: pinnedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conversationId,
                required String messageId,
                required String pinnedBy,
                required DateTime pinnedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalPinnedMessagesCompanion.insert(
                conversationId: conversationId,
                messageId: messageId,
                pinnedBy: pinnedBy,
                pinnedAt: pinnedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPinnedMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPinnedMessagesTable,
      LocalPinnedMessage,
      $$LocalPinnedMessagesTableFilterComposer,
      $$LocalPinnedMessagesTableOrderingComposer,
      $$LocalPinnedMessagesTableAnnotationComposer,
      $$LocalPinnedMessagesTableCreateCompanionBuilder,
      $$LocalPinnedMessagesTableUpdateCompanionBuilder,
      (
        LocalPinnedMessage,
        BaseReferences<
          _$AppDatabase,
          $LocalPinnedMessagesTable,
          LocalPinnedMessage
        >,
      ),
      LocalPinnedMessage,
      PrefetchHooks Function()
    >;
typedef $$LocalMessageReactionsTableCreateCompanionBuilder =
    LocalMessageReactionsCompanion Function({
      required String messageId,
      required String userId,
      required String reaction,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });
typedef $$LocalMessageReactionsTableUpdateCompanionBuilder =
    LocalMessageReactionsCompanion Function({
      Value<String> messageId,
      Value<String> userId,
      Value<String> reaction,
      Value<DateTime?> serverUpdatedAt,
      Value<int> rowid,
    });

class $$LocalMessageReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMessageReactionsTable> {
  $$LocalMessageReactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMessageReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMessageReactionsTable> {
  $$LocalMessageReactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMessageReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMessageReactionsTable> {
  $$LocalMessageReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get reaction =>
      $composableBuilder(column: $table.reaction, builder: (column) => column);

  GeneratedColumn<DateTime> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );
}

class $$LocalMessageReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMessageReactionsTable,
          LocalMessageReaction,
          $$LocalMessageReactionsTableFilterComposer,
          $$LocalMessageReactionsTableOrderingComposer,
          $$LocalMessageReactionsTableAnnotationComposer,
          $$LocalMessageReactionsTableCreateCompanionBuilder,
          $$LocalMessageReactionsTableUpdateCompanionBuilder,
          (
            LocalMessageReaction,
            BaseReferences<
              _$AppDatabase,
              $LocalMessageReactionsTable,
              LocalMessageReaction
            >,
          ),
          LocalMessageReaction,
          PrefetchHooks Function()
        > {
  $$LocalMessageReactionsTableTableManager(
    _$AppDatabase db,
    $LocalMessageReactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMessageReactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalMessageReactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalMessageReactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> reaction = const Value.absent(),
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessageReactionsCompanion(
                messageId: messageId,
                userId: userId,
                reaction: reaction,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required String userId,
                required String reaction,
                Value<DateTime?> serverUpdatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMessageReactionsCompanion.insert(
                messageId: messageId,
                userId: userId,
                reaction: reaction,
                serverUpdatedAt: serverUpdatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMessageReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMessageReactionsTable,
      LocalMessageReaction,
      $$LocalMessageReactionsTableFilterComposer,
      $$LocalMessageReactionsTableOrderingComposer,
      $$LocalMessageReactionsTableAnnotationComposer,
      $$LocalMessageReactionsTableCreateCompanionBuilder,
      $$LocalMessageReactionsTableUpdateCompanionBuilder,
      (
        LocalMessageReaction,
        BaseReferences<
          _$AppDatabase,
          $LocalMessageReactionsTable,
          LocalMessageReaction
        >,
      ),
      LocalMessageReaction,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalConversationsTableTableManager get localConversations =>
      $$LocalConversationsTableTableManager(_db, _db.localConversations);
  $$LocalMessagesTableTableManager get localMessages =>
      $$LocalMessagesTableTableManager(_db, _db.localMessages);
  $$LocalMembersTableTableManager get localMembers =>
      $$LocalMembersTableTableManager(_db, _db.localMembers);
  $$LocalSyncStateTableTableManager get localSyncState =>
      $$LocalSyncStateTableTableManager(_db, _db.localSyncState);
  $$LocalProfilesTableTableManager get localProfiles =>
      $$LocalProfilesTableTableManager(_db, _db.localProfiles);
  $$LocalConnectionRequestsTableTableManager get localConnectionRequests =>
      $$LocalConnectionRequestsTableTableManager(
        _db,
        _db.localConnectionRequests,
      );
  $$LocalConnectionsTableTableManager get localConnections =>
      $$LocalConnectionsTableTableManager(_db, _db.localConnections);
  $$LocalBlockedUsersTableTableManager get localBlockedUsers =>
      $$LocalBlockedUsersTableTableManager(_db, _db.localBlockedUsers);
  $$LocalContactMatchesTableTableManager get localContactMatches =>
      $$LocalContactMatchesTableTableManager(_db, _db.localContactMatches);
  $$LocalHypesTableTableManager get localHypes =>
      $$LocalHypesTableTableManager(_db, _db.localHypes);
  $$LocalSocialSyncStateTableTableManager get localSocialSyncState =>
      $$LocalSocialSyncStateTableTableManager(_db, _db.localSocialSyncState);
  $$LocalMessageAttachmentsTableTableManager get localMessageAttachments =>
      $$LocalMessageAttachmentsTableTableManager(
        _db,
        _db.localMessageAttachments,
      );
  $$LocalGroupPermissionsTableTableManager get localGroupPermissions =>
      $$LocalGroupPermissionsTableTableManager(_db, _db.localGroupPermissions);
  $$LocalGroupInviteLinksTableTableManager get localGroupInviteLinks =>
      $$LocalGroupInviteLinksTableTableManager(_db, _db.localGroupInviteLinks);
  $$LocalGroupJoinRequestsTableTableManager get localGroupJoinRequests =>
      $$LocalGroupJoinRequestsTableTableManager(
        _db,
        _db.localGroupJoinRequests,
      );
  $$LocalMessageMentionsTableTableManager get localMessageMentions =>
      $$LocalMessageMentionsTableTableManager(_db, _db.localMessageMentions);
  $$LocalPinnedMessagesTableTableManager get localPinnedMessages =>
      $$LocalPinnedMessagesTableTableManager(_db, _db.localPinnedMessages);
  $$LocalMessageReactionsTableTableManager get localMessageReactions =>
      $$LocalMessageReactionsTableTableManager(_db, _db.localMessageReactions);
}
