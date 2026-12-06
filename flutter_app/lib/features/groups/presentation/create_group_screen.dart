import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../chat/presentation/providers/chat_providers.dart';
import '../../connections/presentation/providers/connections_providers.dart';
import '../data/groups_repository.dart';
import 'groups_providers.dart';

/// Checkbox list of my connections. Used to create a group and to add people.
class ConnectionPicker extends ConsumerWidget {
  final Set<String> selected;
  final Set<String> excluded;
  final ValueChanged<String> onToggle;

  const ConnectionPicker({super.key, required this.selected, this.excluded = const {}, required this.onToggle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(acceptedConnectionsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load connections. ${friendlyError(e)}', textAlign: TextAlign.center)),
      data: (all) {
        final people = all.where((c) => !excluded.contains(c.userId)).toList();
        if (people.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('No one to add. Groups can include your connections only.', textAlign: TextAlign.center),
            ),
          );
        }
        return ListView.builder(
          itemCount: people.length,
          itemBuilder: (context, i) {
            final p = people[i];
            return CheckboxListTile(
              value: selected.contains(p.userId),
              onChanged: (_) => onToggle(p.userId),
              secondary: UserAvatar(avatarPath: p.profile?.avatarPath, name: p.name),
              title: Text(p.name),
              subtitle: p.username == null ? null : Text('@${p.username}'),
            );
          },
        );
      },
    );
  }
}

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _selected = <String>{};
  final _name = TextEditingController();
  final _description = TextEditingController();
  bool _pickingDone = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _saving = true);
    try {
      final id = await ref.read(groupsRepositoryProvider).createGroup(
            title: _name.text.trim(),
            description: _description.text.trim(),
            memberIds: _selected.toList(),
          );
      // Load the new group into the chat list first, so the chat opens with
      // its name and group header.
      await ref.read(chatSyncServiceProvider).refreshConversations();
      if (!mounted) return;
      ChatDetailRoute(chatId: id).go(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(groupErrorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_pickingDone) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_selected.isEmpty ? 'New group' : 'New group · ${_selected.length} selected'),
        ),
        body: ConnectionPicker(
          selected: _selected,
          onToggle: (id) => setState(() => _selected.contains(id) ? _selected.remove(id) : _selected.add(id)),
        ),
        floatingActionButton: _selected.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => setState(() => _pickingDone = true),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Next'),
              ),
      );
    }

    final canCreate = _name.text.trim().isNotEmpty && !_saving;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) setState(() => _pickingDone = false);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Name your group')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Group name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              maxLength: 300,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            Text('${_selected.length + 1} members including you', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: canCreate ? _create : null,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Create group'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for an invite link, shows which group it is, and joins it.
Future<void> showJoinGroupDialog(BuildContext context, WidgetRef ref, {String? initialLink}) async {
  final repo = ref.read(groupsRepositoryProvider);
  final sync = ref.read(chatSyncServiceProvider);
  final messenger = ScaffoldMessenger.of(context);
  final router = context;

  String? link = initialLink;
  if (link == null) {
    final controller = TextEditingController();
    link = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Join a group'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Invite link', hintText: '$groupInvitePrefix…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Next')),
        ],
      ),
    );
    if (link == null) return;
  }

  final token = parseInviteToken(link);
  if (token == null) {
    messenger.showSnackBar(const SnackBar(content: Text('That is not a valid invite link.')));
    return;
  }

  GroupInvitePreview preview;
  try {
    preview = await repo.previewInvite(token);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(groupErrorMessage(e))));
    return;
  }
  if (!router.mounted) return;

  if (preview.alreadyMember) {
    ChatDetailRoute(chatId: preview.conversationId).go(router);
    return;
  }

  final ok = await showDialog<bool>(
    context: router,
    builder: (ctx) => AlertDialog(
      icon: UserAvatar(avatarPath: preview.avatarPath, name: preview.title, radius: 28),
      title: Text(preview.title),
      content: Text('${preview.memberCount} members. Join this group?', textAlign: TextAlign.center),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Join')),
      ],
    ),
  );
  if (ok != true) return;

  try {
    final id = await repo.joinWithInvite(token);
    await sync.refreshConversations();
    if (router.mounted) ChatDetailRoute(chatId: id).go(router);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(groupErrorMessage(e))));
  }
}
