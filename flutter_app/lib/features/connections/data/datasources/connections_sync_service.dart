import 'dart:async';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/storage/app_database.dart';

/// Mirrors the user's connection requests, connections and blocks (plus the
/// profiles involved) into the local cache and keeps them fresh via Realtime.
class ConnectionsSyncService {
  final SupabaseClient _client;
  final AppDatabase _db;
  final String _userId;

  RealtimeChannel? _channel;
  Timer? _debounce;
  bool _disposed = false;

  ConnectionsSyncService(this._client, this._db, this._userId);

  static const _profileCols = 'id, username, display_name, avatar_path, bio';

  Future<void> start() async {
    _channel = _client
        .channel('social:$_userId')
        // RLS limits these to rows involving us.
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'connections',
          callback: (_) => _schedule(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'blocked_users',
          callback: (_) => _schedule(),
        )
        .subscribe((status, [error]) {
      if (status == RealtimeSubscribeStatus.subscribed) _schedule();
      if (error != null) appLogger.error('Social realtime error', error);
    });
    await refresh();
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), refresh);
  }

  Future<void> refresh() async {
    if (_disposed) return;
    try {
      final connections = (await _client
              .from('connections')
              .select('id, requester_id, recipient_id, status, created_at, responded_at, updated_at, '
                  'requester:profiles!connections_requester_id_fkey($_profileCols), '
                  'recipient:profiles!connections_recipient_id_fkey($_profileCols)')
              .inFilter('status', ['pending', 'accepted']))
          .cast<Map<String, dynamic>>();

      final blocks = (await _client
              .from('blocked_users')
              .select('blocked_user_id, created_at, '
                  'blocked:profiles!blocked_users_blocked_user_id_fkey($_profileCols)')
              .eq('blocker_id', _userId))
          .cast<Map<String, dynamic>>();

      DateTime date(dynamic v) => DateTime.parse(v as String).toLocal();
      DateTime? dateOrNull(dynamic v) => v == null ? null : date(v);

      final profiles = <String, LocalProfilesCompanion>{};
      void addProfile(dynamic p) {
        if (p is! Map<String, dynamic>) return;
        profiles[p['id'] as String] = LocalProfilesCompanion.insert(
          id: p['id'] as String,
          username: Value(p['username'] as String?),
          displayName: Value(p['display_name'] as String?),
          avatarPath: Value(p['avatar_path'] as String?),
          bio: Value(p['bio'] as String?),
        );
      }

      final requests = <LocalConnectionRequestsCompanion>[];
      final accepted = <LocalConnectionsCompanion>[];
      for (final c in connections) {
        addProfile(c['requester']);
        addProfile(c['recipient']);
        final requesterId = c['requester_id'] as String;
        final recipientId = c['recipient_id'] as String;
        if (c['status'] == 'accepted') {
          accepted.add(LocalConnectionsCompanion.insert(
            connectionId: c['id'] as String,
            otherUserId: requesterId == _userId ? recipientId : requesterId,
            acceptedAt: dateOrNull(c['responded_at']) ?? date(c['created_at']),
            serverUpdatedAt: Value(dateOrNull(c['updated_at'])),
          ));
        } else {
          requests.add(LocalConnectionRequestsCompanion.insert(
            id: c['id'] as String,
            requesterId: requesterId,
            recipientId: recipientId,
            direction: requesterId == _userId ? 'outgoing' : 'incoming',
            status: 'pending',
            createdAt: date(c['created_at']),
            serverUpdatedAt: Value(dateOrNull(c['updated_at'])),
          ));
        }
      }

      final blocked = <LocalBlockedUsersCompanion>[];
      for (final b in blocks) {
        addProfile(b['blocked']);
        blocked.add(LocalBlockedUsersCompanion.insert(
          blockedUserId: b['blocked_user_id'] as String,
          blockedAt: date(b['created_at']),
        ));
      }

      if (_disposed) return;
      // Snapshot replace: anything not on the server anymore is removed.
      await _db.transaction(() async {
        await _db.delete(_db.localConnectionRequests).go();
        await _db.delete(_db.localConnections).go();
        await _db.delete(_db.localBlockedUsers).go();
        await _db.batch((b) {
          b.insertAllOnConflictUpdate(_db.localProfiles, profiles.values.toList());
          b.insertAll(_db.localConnectionRequests, requests);
          b.insertAll(_db.localConnections, accepted);
          b.insertAll(_db.localBlockedUsers, blocked);
        });
      });
    } catch (e, st) {
      appLogger.error('Failed to refresh connections', e, st);
    }
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    if (_channel != null) _client.removeChannel(_channel!);
  }
}
