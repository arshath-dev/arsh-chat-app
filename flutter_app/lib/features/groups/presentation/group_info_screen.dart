import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../data/groups_repository.dart';
import 'create_group_screen.dart';
import 'groups_providers.dart';

class GroupInfoScreen extends ConsumerStatefulWidget {
  final String conversationId;
  const GroupInfoScreen({super.key, required this.conversationId});

  @override
  ConsumerState<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends ConsumerState<GroupInfoScreen> {
  bool _busy = false;

  String get _id => widget.conversationId;
  GroupsRepository get _repo => ref.read(groupsRepositoryProvider);

  /// Runs a server action, shows errors, and reloads the info.
  Future<bool> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return true;
      if (done != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
      ref.invalidate(groupInfoProvider(_id));
      return true;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(groupErrorMessage(e))));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm(String title, String body, String action, {bool danger = false}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: danger ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error, foregroundColor: Colors.white) : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _edit(GroupInfo info) async {
    final name = TextEditingController(text: info.title);
    final desc = TextEditingController(text: info.description ?? '');
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Group name'),
            ),
            TextField(
              controller: desc,
              maxLength: 300,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    final title = name.text.trim();
    final description = desc.text.trim();
    // Dispose after the dialog's closing animation has finished with them.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Future.delayed(const Duration(milliseconds: 400), () {
        name.dispose();
        desc.dispose();
      }),
    );
    if (save != true) return;
    await _run(
      () => _repo.updateDetails(_id, title: title, description: description),
      done: 'Group updated',
    );
  }

  Future<void> _addPeople(GroupInfo info) async {
    final picked = await Navigator.of(
      context,
    ).push<Set<String>>(MaterialPageRoute(builder: (_) => _AddPeoplePage(excluded: info.members.map((m) => m.userId).toSet())));
    if (picked == null || picked.isEmpty) return;
    await _run(() async {
      for (final id in picked) {
        await _repo.addMember(_id, id);
      }
    }, done: picked.length == 1 ? 'Added 1 person' : 'Added ${picked.length} people');
  }

  Future<void> _showInvite({required bool fresh}) async {
    if (fresh && !await _confirm('New invite link', 'Anyone with the link can join for 7 days. Any older link stops working.', 'Create')) {
      return;
    }
    String? link;
    final ok = await _run(() async => link = await _repo.createInviteLink(_id));
    if (!ok || link == null || !mounted) return;
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Invite link', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(8),
                child: QrImageView(data: link!, size: 200),
              ),
              const SizedBox(height: 12),
              SelectableText(link!, textAlign: TextAlign.center, style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                'Scan it in Find people, or paste it in Chats → Join a group. Valid for 7 days.',
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copy link'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: link!));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied')));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _memberActions(GroupInfo info, GroupMember m) async {
    final canRemove = info.amOwner || (info.amAdmin && m.role == 'member');
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: UserAvatar(avatarPath: m.avatarPath, name: m.name),
              title: Text(m.name),
              subtitle: m.username == null ? null : Text('@${m.username}'),
            ),
            const Divider(height: 1),
            if (info.amOwner && m.role == 'member')
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: const Text('Make admin'),
                onTap: () => Navigator.pop(ctx, 'admin'),
              ),
            if (info.amOwner && m.role == 'admin')
              ListTile(
                leading: const Icon(Icons.remove_moderator_outlined),
                title: const Text('Remove as admin'),
                onTap: () => Navigator.pop(ctx, 'member'),
              ),
            if (info.amOwner)
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Make owner'),
                onTap: () => Navigator.pop(ctx, 'owner'),
              ),
            if (canRemove)
              ListTile(
                leading: Icon(Icons.person_remove_outlined, color: Theme.of(ctx).colorScheme.error),
                title: Text('Remove from group', style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    switch (action) {
      case 'admin':
        await _run(() => _repo.setRole(_id, m.userId, admin: true), done: '${m.name} is now an admin');
      case 'member':
        await _run(() => _repo.setRole(_id, m.userId, admin: false), done: '${m.name} is no longer an admin');
      case 'owner':
        if (await _confirm('Make ${m.name} the owner?', 'You will become an admin. Only the owner can delete the group.', 'Make owner')) {
          await _run(() => _repo.transferOwnership(_id, m.userId), done: '${m.name} is now the owner');
        }
      case 'remove':
        if (await _confirm('Remove ${m.name}?', 'They will no longer get messages from this group.', 'Remove', danger: true)) {
          await _run(() => _repo.removeMember(_id, m.userId), done: '${m.name} removed');
        }
    }
  }

  Future<void> _leave(GroupInfo info) async {
    if (info.amOwner) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Make someone else the owner first (tap a member), or delete the group.')));
      return;
    }
    if (!await _confirm('Leave ${info.title}?', 'You will stop getting messages from this group.', 'Leave', danger: true)) return;
    if (await _run(() => _repo.leave(_id)) && mounted) const ChatsRoute().go(context);
  }

  Future<void> _delete(GroupInfo info) async {
    if (!await _confirm('Delete ${info.title}?', 'The group is removed for everyone.', 'Delete', danger: true)) return;
    if (await _run(() => _repo.delete(_id)) && mounted) const ChatsRoute().go(context);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(groupInfoProvider(_id));
    final me = ref.watch(currentUserIdProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group info'),
        bottom: _busy ? const PreferredSize(preferredSize: Size.fromHeight(2), child: LinearProgressIndicator(minHeight: 2)) : null,
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(groupErrorMessage(e), textAlign: TextAlign.center),
          ),
        ),
        data: (info) => RefreshIndicator(
          onRefresh: () => ref.refresh(groupInfoProvider(_id).future),
          child: ListView(
            children: [
              const SizedBox(height: 16),
              Center(
                child: info.avatarPath == null
                    ? CircleAvatar(
                        radius: 44,
                        backgroundColor: scheme.secondaryContainer,
                        child: Icon(Icons.group, size: 44, color: scheme.onSecondaryContainer),
                      )
                    : UserAvatar(avatarPath: info.avatarPath, name: info.title, radius: 44),
              ),
              const SizedBox(height: 12),
              Text(info.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              Text(
                'Group · ${info.members.length} members',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              if ((info.description ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Text(info.description!, textAlign: TextAlign.center),
                ),
              if (info.amAdmin)
                Center(
                  child: TextButton.icon(onPressed: () => _edit(info), icon: const Icon(Icons.edit_outlined), label: const Text('Edit')),
                ),
              const Divider(),
              if (info.amAdmin) ...[
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: const Icon(Icons.person_add_alt_1),
                  ),
                  title: const Text('Add people'),
                  onTap: () => _addPeople(info),
                ),
                ListTile(
                  leading: CircleAvatar(backgroundColor: scheme.primary, foregroundColor: scheme.onPrimary, child: const Icon(Icons.link)),
                  title: Text(info.hasInviteLink ? 'Show a new invite link' : 'Invite with a link'),
                  subtitle: info.hasInviteLink ? const Text('A link is active') : null,
                  onTap: () => _showInvite(fresh: true),
                ),
                if (info.hasInviteLink)
                  ListTile(
                    leading: const Icon(Icons.link_off),
                    title: const Text('Turn off invite link'),
                    onTap: () => _run(() => _repo.resetInviteLinks(_id), done: 'Invite link turned off'),
                  ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  '${info.members.length} members',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary),
                ),
              ),
              for (final m in info.members)
                ListTile(
                  leading: UserAvatar(avatarPath: m.avatarPath, name: m.name),
                  title: Text(m.userId == me ? 'You' : m.name),
                  subtitle: m.username == null ? null : Text('@${m.username}'),
                  trailing: m.role == 'member'
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            m.role == 'owner' ? 'Owner' : 'Admin',
                            style: TextStyle(fontSize: 12, color: scheme.onPrimaryContainer),
                          ),
                        ),
                  onTap: (m.userId == me || !info.amAdmin || m.role == 'owner') ? null : () => _memberActions(info, m),
                ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text('Leave group', style: TextStyle(color: scheme.error)),
                onTap: _busy ? null : () => _leave(info),
              ),
              if (info.amOwner)
                ListTile(
                  leading: Icon(Icons.delete_outline, color: scheme.error),
                  title: Text('Delete group', style: TextStyle(color: scheme.error)),
                  onTap: _busy ? null : () => _delete(info),
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddPeoplePage extends StatefulWidget {
  final Set<String> excluded;
  const _AddPeoplePage({required this.excluded});

  @override
  State<_AddPeoplePage> createState() => _AddPeoplePageState();
}

class _AddPeoplePageState extends State<_AddPeoplePage> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_selected.isEmpty ? 'Add people' : 'Add ${_selected.length}')),
      body: ConnectionPicker(
        selected: _selected,
        excluded: widget.excluded,
        onToggle: (id) => setState(() => _selected.contains(id) ? _selected.remove(id) : _selected.add(id)),
      ),
      floatingActionButton: _selected.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.pop(context, _selected),
              icon: const Icon(Icons.check),
              label: const Text('Add'),
            ),
    );
  }
}
