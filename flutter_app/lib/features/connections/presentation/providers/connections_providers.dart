import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../../../core/providers/database_provider.dart';
import '../../data/repositories/connections_repository.dart';
import '../../data/datasources/connections_sync_service.dart';

final connectionsRepositoryProvider = Provider<ConnectionsRepository>((ref) {
  return ConnectionsRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(databaseProvider),
  );
});

final connectionsSyncServiceProvider = Provider<ConnectionsSyncService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final db = ref.watch(databaseProvider);
  final userId = client.auth.currentUser?.id;
  
  if (userId == null) {
    throw Exception('Cannot initialize ConnectionsSyncService without user ID');
  }

  final service = ConnectionsSyncService(client, db, userId);
  service.startSync();

  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

final incomingRequestsProvider = StreamProvider((ref) {
  ref.watch(connectionsSyncServiceProvider); // keep alive
  return ref.watch(connectionsRepositoryProvider).watchIncomingRequests();
});

final acceptedConnectionsProvider = StreamProvider((ref) {
  ref.watch(connectionsSyncServiceProvider);
  return ref.watch(connectionsRepositoryProvider).watchAcceptedConnections();
});

final blockedUsersProvider = StreamProvider((ref) {
  ref.watch(connectionsSyncServiceProvider);
  return ref.watch(connectionsRepositoryProvider).watchBlockedUsers();
});
