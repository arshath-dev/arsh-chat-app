import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/logging/app_logger.dart';
import '../../../../core/providers/current_user_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../groups/presentation/create_group_screen.dart';
import '../providers/chat_providers.dart';

class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  Future<void> _newChat(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('New chat'),
            subtitle: const Text('Message one of your connections'),
            onTap: () => Navigator.pop(ctx, 'chat'),
          ),
          ListTile(
            leading: const Icon(Icons.group_add_outlined),
            title: const Text('New group'),
            onTap: () => Navigator.pop(ctx, 'group'),
          ),
          ListTile(
            leading: const Icon(Icons.link),
            title: const Text('Join a group'),
            subtitle: const Text('With an invite link'),
            onTap: () => Navigator.pop(ctx, 'join'),
          ),
        ]),
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'chat':
        const ConnectionsRoute().go(context);
      case 'group':
        const CreateGroupRoute().go(context);
      case 'join':
        await showJoinGroupDialog(context, ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(chatsProvider);
    final me = ref.watch(currentUserProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => const SettingsRoute().push(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => const ProfileRoute().push(context),
              child: UserAvatar(avatarPath: me?.avatarPath, name: me?.nameOrUsername ?? '?', radius: 16),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New chat',
        onPressed: () => _newChat(context, ref),
        child: const Icon(Icons.edit_outlined),
      ),
      body: chatsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.forum_outlined, size: 64),
                  const SizedBox(height: 12),
                  const Text('No conversations yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  const Text('Connect with people, then start a chat from your connections.', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Find people'),
                    onPressed: () => const DiscoverRoute().go(context),
                  ),
                ]),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(chatSyncServiceProvider).refreshConversations(),
            child: ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 76),
              itemBuilder: (context, index) {
                final chat = conversations[index];
                final name = chat.displayName ?? 'Unknown';
                final unread = chat.unreadCount > 0;
                return ListTile(
                  leading: chat.conversationType == 'group' && chat.avatarPath == null
                      ? CircleAvatar(
                          radius: 24,
                          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                          child: Icon(Icons.group, color: Theme.of(context).colorScheme.onSecondaryContainer),
                        )
                      : UserAvatar(avatarPath: chat.avatarPath, name: name, radius: 24),
                  title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    chat.lastMessagePreview ?? 'No messages yet',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: unread ? const TextStyle(fontWeight: FontWeight.w600) : null,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (chat.lastActivityAt != null)
                        Text(
                          timeago.format(chat.lastActivityAt!, locale: 'en_short'),
                          style: TextStyle(fontSize: 12, color: unread ? Theme.of(context).colorScheme.primary : Colors.grey),
                        ),
                      if (unread)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            chat.unreadCount > 99 ? '99+' : chat.unreadCount.toString(),
                            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onPrimary),
                          ),
                        ),
                    ],
                  ),
                  onTap: () => ChatDetailRoute(chatId: chat.id).go(context),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text(friendlyError(err), textAlign: TextAlign.center)),
      ),
    );
  }
}
