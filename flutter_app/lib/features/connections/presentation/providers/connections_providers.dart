import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../data/datasources/connections_sync_service.dart';
import '../../data/repositories/connections_repository.dart';

final connectionsRepositoryProvider = Provider<ConnectionsRepository>((ref) {
  return ConnectionsRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(databaseProvider),
  );
});

final connectionsSyncServiceProvider = Provider<ConnectionsSyncService>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) throw StateError('Not signed in');
  final service = ConnectionsSyncService(
    ref.watch(supabaseClientProvider),
    ref.watch(databaseProvider),
    userId,
  );
  service.start();
  ref.onDispose(service.dispose);
  return service;
});

final incomingRequestsProvider = StreamProvider<List<SocialEntry>>((ref) {
  ref.watch(connectionsSyncServiceProvider);
  return ref.watch(connectionsRepositoryProvider).watchRequests(direction: 'incoming');
});

final outgoingRequestsProvider = StreamProvider<List<SocialEntry>>((ref) {
  ref.watch(connectionsSyncServiceProvider);
  return ref.watch(connectionsRepositoryProvider).watchRequests(direction: 'outgoing');
});

final acceptedConnectionsProvider = StreamProvider<List<SocialEntry>>((ref) {
  ref.watch(connectionsSyncServiceProvider);
  return ref.watch(connectionsRepositoryProvider).watchAcceptedConnections();
});

final blockedUsersProvider = StreamProvider<List<SocialEntry>>((ref) {
  ref.watch(connectionsSyncServiceProvider);
  return ref.watch(connectionsRepositoryProvider).watchBlockedUsers();
});
