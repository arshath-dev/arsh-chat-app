import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/storage/app_database.dart';

/// A person shown in a connections list, with the related row id
/// (request id or connection id).
class SocialEntry {
  final String id;
  final String userId;
  final LocalProfile? profile;
  final DateTime at;
  const SocialEntry({required this.id, required this.userId, required this.profile, required this.at});

  String get name {
    final p = profile;
    if (p == null) return 'Unknown';
    if ((p.displayName ?? '').isNotEmpty) return p.displayName!;
    return p.username ?? 'Unknown';
  }

  String? get username => profile?.username;
}

class ConnectionsRepository {
  final SupabaseClient _client;
  final AppDatabase _db;

  ConnectionsRepository(this._client, this._db);

  Stream<List<SocialEntry>> watchRequests({required String direction}) {
    final q = _db.select(_db.localConnectionRequests).join([
      leftOuterJoin(
        _db.localProfiles,
        _db.localProfiles.id.equalsExp(direction == 'incoming'
            ? _db.localConnectionRequests.requesterId
            : _db.localConnectionRequests.recipientId),
      ),
    ])
      ..where(_db.localConnectionRequests.direction.equals(direction) &
          _db.localConnectionRequests.status.equals('pending'))
      ..orderBy([OrderingTerm.desc(_db.localConnectionRequests.createdAt)]);
    return q.watch().map((rows) => rows.map((r) {
          final req = r.readTable(_db.localConnectionRequests);
          return SocialEntry(
            id: req.id,
            userId: direction == 'incoming' ? req.requesterId : req.recipientId,
            profile: r.readTableOrNull(_db.localProfiles),
            at: req.createdAt,
          );
        }).toList());
  }

  Stream<List<SocialEntry>> watchAcceptedConnections() {
    final q = _db.select(_db.localConnections).join([
      leftOuterJoin(_db.localProfiles, _db.localProfiles.id.equalsExp(_db.localConnections.otherUserId)),
    ])
      ..orderBy([OrderingTerm.desc(_db.localConnections.acceptedAt)]);
    return q.watch().map((rows) => rows.map((r) {
          final c = r.readTable(_db.localConnections);
          return SocialEntry(
            id: c.connectionId,
            userId: c.otherUserId,
            profile: r.readTableOrNull(_db.localProfiles),
            at: c.acceptedAt,
          );
        }).toList());
  }

  Stream<List<SocialEntry>> watchBlockedUsers() {
    final q = _db.select(_db.localBlockedUsers).join([
      leftOuterJoin(_db.localProfiles, _db.localProfiles.id.equalsExp(_db.localBlockedUsers.blockedUserId)),
    ])
      ..orderBy([OrderingTerm.desc(_db.localBlockedUsers.blockedAt)]);
    return q.watch().map((rows) => rows.map((r) {
          final b = r.readTable(_db.localBlockedUsers);
          return SocialEntry(
            id: b.blockedUserId,
            userId: b.blockedUserId,
            profile: r.readTableOrNull(_db.localProfiles),
            at: b.blockedAt,
          );
        }).toList());
  }

  /// Pending incoming request id from [userId], if any.
  Future<String?> incomingRequestIdFrom(String userId) async {
    final row = await (_db.select(_db.localConnectionRequests)
          ..where((t) => t.requesterId.equals(userId) & t.direction.equals('incoming') & t.status.equals('pending')))
        .getSingleOrNull();
    return row?.id;
  }

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final response = await _client.rpc('search_users', params: {
      'p_search_query': query,
      'p_limit': 20,
    });
    return (response as List).cast<Map<String, dynamic>>();
  }

  /// Resolves a profile QR token to a user (id, username, display_name, avatar_path).
  Future<Map<String, dynamic>?> findByShareToken(String token) async {
    return _client
        .from('profiles')
        .select('id, username, display_name, avatar_path')
        .eq('profile_share_token', token)
        .eq('profile_share_enabled', true)
        .maybeSingle();
  }

  Future<void> sendRequest(String targetUserId) =>
      _client.rpc('send_connection_request', params: {'p_target_user_id': targetUserId});

  Future<void> acceptRequest(String requestId) =>
      _client.rpc('accept_connection_request', params: {'p_request_id': requestId});

  Future<void> rejectRequest(String requestId) =>
      _client.rpc('reject_connection_request', params: {'p_request_id': requestId});

  Future<void> cancelRequest(String requestId) =>
      _client.rpc('cancel_connection_request', params: {'p_request_id': requestId});

  Future<void> removeConnection(String connectionId) =>
      _client.rpc('remove_connection', params: {'p_connection_id': connectionId});

  Future<void> blockUser(String targetUserId) =>
      _client.rpc('block_user', params: {'p_target_user_id': targetUserId});

  Future<void> unblockUser(String targetUserId) =>
      _client.rpc('unblock_user', params: {'p_target_user_id': targetUserId});

  Future<String> getOrCreateDirectConversation(String targetUserId) async {
    final response = await _client.rpc('get_or_create_direct_conversation',
        params: {'p_target_user_id': targetUserId});
    return response as String;
  }
}
