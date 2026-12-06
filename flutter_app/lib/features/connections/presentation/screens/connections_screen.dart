import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/app_routes.dart';
import '../providers/connections_providers.dart';

class ConnectionsScreen extends ConsumerWidget {
  const ConnectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incomingAsync = ref.watch(incomingRequestsProvider);
    final acceptedAsync = ref.watch(acceptedConnectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connections'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () {
              const DiscoverRoute().push(context);
            },
          )
        ],
      ),
      body: CustomScrollView(
        slivers: [
          _buildSectionHeader('Incoming Requests'),
          incomingAsync.when(
            data: (requests) {
              if (requests.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No pending requests.'),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final req = requests[index];
                    return ListTile(
                      title: Text('User ${req.requesterId}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () {
                              ref.read(connectionsRepositoryProvider).acceptRequest(req.id);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () {
                              ref.read(connectionsRepositoryProvider).rejectRequest(req.id);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: requests.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
            error: (err, st) => SliverToBoxAdapter(child: Text('Error: $err')),
          ),
          
          _buildSectionHeader('My Connections'),
          acceptedAsync.when(
            data: (connections) {
              if (connections.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No connections yet. Tap the + icon to discover people!'),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final conn = connections[index];
                    return ListTile(
                      title: Text('User ${conn.otherUserId}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.message),
                        onPressed: () async {
                          final chatId = await ref.read(connectionsRepositoryProvider).getOrCreateDirectConversation(conn.otherUserId);
                          if (context.mounted) {
                            ChatDetailRoute(chatId: chatId).push(context);
                          }
                        },
                      ),
                    );
                  },
                  childCount: connections.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
            error: (err, st) => SliverToBoxAdapter(child: Text('Error: $err')),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
