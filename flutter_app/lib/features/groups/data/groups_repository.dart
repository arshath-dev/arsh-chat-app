import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/storage/app_database.dart';

/// Prefix of group invite links / QR codes.
const groupInvitePrefix = 'arsh://group/';

class GroupMember {
  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarPath;
  final String role; // owner | admin | member

  const GroupMember({required this.userId, this.username, this.displayName, this.avatarPath, required this.role});

  String get name => (displayName ?? '').isNotEmpty ? displayName! : (username ?? 'Unknown');
  bool get isAdmin => role == 'owner' || role == 'admin';

  factory GroupMember.fromJson(Map<String, dynamic> j) => GroupMember(
        userId: j['user_id'] as String,
        username: j['username'] as String?,
        displayName: j['display_name'] as String?,
        avatarPath: j['avatar_path'] as String?,
        role: j['role'] as String? ?? 'member',
      );
}

class GroupInfo {
  final String id;
  final String title;
  final String? description;
  final String? avatarPath;
  final String myRole;
  final bool hasInviteLink;
  final List<GroupMember> members;

  const GroupInfo({
    required this.id,
    required this.title,
    this.description,
    this.avatarPath,
    required this.myRole,
    required this.hasInviteLink,
    required this.members,
  });

  bool get amOwner => myRole == 'owner';
  bool get amAdmin => myRole == 'owner' || myRole == 'admin';

  factory GroupInfo.fromJson(Map<String, dynamic> j) => GroupInfo(
        id: j['id'] as String,
        title: j['title'] as String? ?? 'Group',
        description: j['description'] as String?,
        avatarPath: j['avatar_path'] as String?,
        myRole: j['my_role'] as String? ?? 'member',
        hasInviteLink: j['has_invite_link'] as bool? ?? false,
        members: ((j['members'] as List?) ?? const [])
            .map((m) => GroupMember.fromJson((m as Map).cast<String, dynamic>()))
            .toList(),
      );
}

class GroupInvitePreview {
  final String conversationId;
  final String title;
  final String? avatarPath;
  final int memberCount;
  final bool alreadyMember;
  const GroupInvitePreview({
    required this.conversationId,
    required this.title,
    this.avatarPath,
    required this.memberCount,
    required this.alreadyMember,
  });
}

/// Turns a server error into a short sentence for a snackbar.
String groupErrorMessage(Object error) {
  if (error is PostgrestException) return error.message;
  return 'Something went wrong. Please try again.';
}

/// Accepts a full invite link, a QR value or the bare token.
String? parseInviteToken(String input) {
  var s = input.trim();
  if (s.startsWith(groupInvitePrefix)) s = s.substring(groupInvitePrefix.length);
  s = s.split(RegExp(r'[/?#\s]')).first;
  return RegExp(r'^[0-9a-f]{36}$').hasMatch(s) ? s : null;
}

class GroupsRepository {
  final SupabaseClient _client;
  final AppDatabase _db;

  GroupsRepository(this._client, this._db);

  Future<String> createGroup({required String title, String? description, required List<String> memberIds}) async {
    final id = await _client.rpc('create_group', params: {
      'p_title': title,
      'p_description': description ?? '',
      'p_selected_user_ids': memberIds,
    });
    return id as String;
  }

  Future<GroupInfo> getInfo(String conversationId) async {
    final res = await _client.rpc('get_group_info', params: {'p_conversation_id': conversationId});
    final info = GroupInfo.fromJson((res as Map).cast<String, dynamic>());
    await _cacheMembers(conversationId, info.members);
    return info;
  }

  Future<void> updateDetails(String conversationId, {required String title, String? description}) =>
      _client.rpc('update_group_details', params: {
        'p_conversation_id': conversationId,
        'p_title': title,
        'p_description': description ?? '',
      });

  Future<void> addMember(String conversationId, String userId) =>
      _client.rpc('add_group_member', params: {'p_conversation_id': conversationId, 'p_target_user_id': userId});

  Future<void> removeMember(String conversationId, String userId) =>
      _client.rpc('remove_group_member', params: {'p_conversation_id': conversationId, 'p_target_user_id': userId});

  Future<void> setRole(String conversationId, String userId, {required bool admin}) =>
      _client.rpc('change_group_member_role', params: {
        'p_conversation_id': conversationId,
        'p_target_user_id': userId,
        'p_new_role': admin ? 'admin' : 'member',
      });

  Future<void> transferOwnership(String conversationId, String userId) =>
      _client.rpc('transfer_group_ownership', params: {'p_conversation_id': conversationId, 'p_new_owner_id': userId});

  Future<void> leave(String conversationId) async {
    await _client.rpc('leave_group', params: {'p_conversation_id': conversationId});
    await _forget(conversationId);
  }

  Future<void> delete(String conversationId) async {
    await _client.rpc('delete_group', params: {'p_conversation_id': conversationId, 'p_reason': 'deleted by owner'});
    await _forget(conversationId);
  }

  /// Creates a fresh invite link (the old one stops working) and returns it.
  Future<String> createInviteLink(String conversationId) async {
    final token = await _client.rpc('create_group_invite_link', params: {
      'p_conversation_id': conversationId,
      'p_expires_in_hours': 24 * 7,
      'p_maximum_uses': null,
      'p_requires_approval': false,
    });
    return '$groupInvitePrefix$token';
  }

  Future<void> resetInviteLinks(String conversationId) =>
      _client.rpc('revoke_group_invite_links', params: {'p_conversation_id': conversationId});

  Future<GroupInvitePreview> previewInvite(String token) async {
    final res = await _client.rpc('preview_group_invite', params: {'p_raw_token': token});
    final row = ((res as List).first as Map).cast<String, dynamic>();
    return GroupInvitePreview(
      conversationId: row['conversation_id'] as String,
      title: row['title'] as String? ?? 'Group',
      avatarPath: row['avatar_path'] as String?,
      memberCount: (row['member_count'] as num?)?.toInt() ?? 0,
      alreadyMember: row['already_member'] as bool? ?? false,
    );
  }

  /// Returns the conversation id of the joined group.
  Future<String> joinWithInvite(String token) async {
    final id = await _client.rpc('join_group_with_invite', params: {'p_raw_token': token});
    return id as String;
  }

  /// Refreshes the cached member names used to label group messages.
  Future<void> syncMembers(String conversationId) async {
    final res = await _client.rpc('get_conversation_members', params: {'p_conversation_id': conversationId});
    final members = (res as List)
        .map((m) => GroupMember.fromJson((m as Map).cast<String, dynamic>()))
        .toList();
    await _cacheMembers(conversationId, members);
  }

  /// userId -> member, for one conversation, from the local cache.
  Stream<Map<String, LocalMember>> watchMembers(String conversationId) {
    final q = _db.select(_db.localMembers)..where((m) => m.conversationId.equals(conversationId));
    return q.watch().map((rows) => {for (final r in rows) r.userId: r});
  }

  Future<void> _cacheMembers(String conversationId, List<GroupMember> members) async {
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(
        _db.localMembers,
        members
            .map((m) => LocalMembersCompanion.insert(
                  userId: m.userId,
                  conversationId: conversationId,
                  role: Value(m.role),
                  displayName: Value(m.name),
                  avatarPath: Value(m.avatarPath),
                ))
            .toList(),
      );
    });
  }

  Future<void> _forget(String conversationId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.localConversations)..where((c) => c.id.equals(conversationId))).go();
      await (_db.delete(_db.localMembers)..where((m) => m.conversationId.equals(conversationId))).go();
    });
  }
}
