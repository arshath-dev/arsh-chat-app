import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/repositories/connections_repository.dart';
import '../providers/connections_providers.dart';

class ConnectionsScreen extends ConsumerWidget {
  const ConnectionsScreen({super.key});

  Future<void> _run(BuildContext context, Future<void> Function() action, {String? done}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  /// Asks before an action that cannot be undone from here.
  Future<bool> _confirm(BuildContext context, String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _openChat(BuildContext context, WidgetRef ref, String userId) async {
    try {
      final chatId = await ref.read(connectionsRepositoryProvider).getOrCreateDirectConversation(userId);
      if (context.mounted) ChatDetailRoute(chatId: chatId).go(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open chat. ${friendlyError(e)}')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(connectionsRepositoryProvider);
    final incoming = ref.watch(incomingRequestsProvider);
    final outgoing = ref.watch(outgoingRequestsProvider);
    final accepted = ref.watch(acceptedConnectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connections'),
        actions: [
          IconButton(tooltip: 'Find people', icon: const Icon(Icons.person_add_alt_1), onPressed: () => const DiscoverRoute().go(context)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(connectionsSyncServiceProvider).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            ..._section(
              context,
              title: 'Requests',
              value: incoming,
              hideWhenEmpty: true,
              itemBuilder: (e) => ListTile(
                leading: UserAvatar(avatarPath: e.profile?.avatarPath, name: e.name),
                title: Text(e.name),
                subtitle: e.username == null ? null : Text('@${e.username} wants to connect'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Accept',
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      onPressed: () => _run(context, () => repo.acceptRequest(e.id), done: 'You are now connected with ${e.name}'),
                    ),
                    IconButton(
                      tooltip: 'Decline',
                      icon: const Icon(Icons.cancel_outlined),
                      onPressed: () => _run(context, () => repo.rejectRequest(e.id)),
                    ),
                  ],
                ),
              ),
            ),
            ..._section(
              context,
              title: 'Sent requests',
              value: outgoing,
              hideWhenEmpty: true,
              itemBuilder: (e) => ListTile(
                leading: UserAvatar(avatarPath: e.profile?.avatarPath, name: e.name),
                title: Text(e.name),
                subtitle: const Text('Pending'),
                trailing: TextButton(onPressed: () => _run(context, () => repo.cancelRequest(e.id)), child: const Text('Cancel')),
              ),
            ),
            ..._section(
              context,
              title: 'My connections',
              value: accepted,
              emptyText: 'No connections yet. Tap the add-person icon to find people.',
              itemBuilder: (e) => ListTile(
                leading: UserAvatar(avatarPath: e.profile?.avatarPath, name: e.name),
                title: Text(e.name),
                subtitle: e.username == null ? null : Text('@${e.username}'),
                onTap: () => _openChat(context, ref, e.userId),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) async {
                    switch (v) {
                      case 'message':
                        await _openChat(context, ref, e.userId);
                      case 'remove':
                        final ok = await _confirm(
                          context,
                          'Remove ${e.name}?',
                          'You will no longer be connected. You can send a new request later.',
                          'Remove',
                        );
                        if (ok && context.mounted) await _run(context, () => repo.removeConnection(e.id), done: 'Connection removed');
                      case 'block':
                        final ok = await _confirm(
                          context,
                          'Block ${e.name}?',
                          'They will not be able to message you or see your stories.',
                          'Block',
                        );
                        if (ok && context.mounted) await _run(context, () => repo.blockUser(e.userId), done: '${e.name} blocked');
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'message', child: Text('Message')),
                    PopupMenuItem(value: 'remove', child: Text('Remove connection')),
                    PopupMenuItem(value: 'block', child: Text('Block')),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(
    BuildContext context, {
    required String title,
    required AsyncValue<List<SocialEntry>> value,
    required Widget Function(SocialEntry) itemBuilder,
    String emptyText = '',
    bool hideWhenEmpty = false,
  }) {
    final list = value.value;
    if (hideWhenEmpty && (list == null || list.isEmpty)) return const [];
    final header = SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(
          list == null || list.isEmpty ? title : '$title (${list.length})',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
    if (value.hasError && list == null) {
      return [
        header,
        SliverToBoxAdapter(
          child: Padding(padding: const EdgeInsets.all(16), child: Text(friendlyError(value.error!))),
        ),
      ];
    }
    if (list == null) {
      return [
        header,
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ];
    }
    if (list.isEmpty) {
      return [
        header,
        SliverToBoxAdapter(
          child: Padding(padding: const EdgeInsets.all(16), child: Text(emptyText)),
        ),
      ];
    }
    return [header, SliverList.builder(itemCount: list.length, itemBuilder: (_, i) => itemBuilder(list[i]))];
  }
}
