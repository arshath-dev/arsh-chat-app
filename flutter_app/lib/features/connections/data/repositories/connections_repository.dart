import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/storage/app_database.dart';

class ConnectionsRepository {
  final SupabaseClient _client;
  final AppDatabase _db;

  ConnectionsRepository(this._client, this._db);

  Stream<List<LocalConnectionRequest>> watchIncomingRequests() {
    return (_db.select(_db.localConnectionRequests)
      ..where((t) => t.direction.equals('incoming') & t.status.equals('pending'))
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
    ).watch();
  }

  Stream<List<LocalConnection>> watchAcceptedConnections() {
    return (_db.select(_db.localConnections)
      ..orderBy([(t) => OrderingTerm(expression: t.acceptedAt, mode: OrderingMode.desc)])
    ).watch();
  }

  Stream<List<LocalBlockedUser>> watchBlockedUsers() {
    return (_db.select(_db.localBlockedUsers)
      ..orderBy([(t) => OrderingTerm(expression: t.blockedAt, mode: OrderingMode.desc)])
    ).watch();
  }

  Future<void> sendRequest(String targetUserId) async {
    await _client.rpc('send_connection_request', params: {'p_target_user_id': targetUserId});
    // Sync service handles drifting it in
  }

  Future<void> acceptRequest(String requestId) async {
    await _client.rpc('accept_connection_request', params: {'p_request_id': requestId});
  }

  Future<void> rejectRequest(String requestId) async {
    await _client.rpc('reject_connection_request', params: {'p_request_id': requestId});
  }

  Future<void> blockUser(String targetUserId) async {
    await _client.rpc('block_user', params: {'p_target_user_id': targetUserId});
  }

  Future<void> unblockUser(String targetUserId) async {
    await _client.rpc('unblock_user', params: {'p_target_user_id': targetUserId});
  }

  Future<String> getOrCreateDirectConversation(String targetUserId) async {
    final response = await _client.rpc('get_or_create_direct_conversation', params: {'p_target_user_id': targetUserId});
    return response as String;
  }
}
