import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/database_provider.dart';
import '../../core/providers/supabase_providers.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/security/data_cleanup_service.dart';
import '../../core/security/secure_storage_service.dart';
import '../../shared/widgets/user_avatar.dart';
import '../connections/presentation/providers/connections_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Messages saved on this phone will be removed. They stay on the server.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out')),
        ],
      ),
    );
    if (ok != true) return;
    final userId = ref.read(currentUserIdProvider);
    await ref.read(supabaseClientProvider).auth.signOut();
    // The router moves to the login screen; the per-user database provider is
    // disposed (closed) by the auth change, then its file is removed.
    if (userId != null) {
      await DataCleanupService(SecureStorageService()).executeFullLogoutCleanup(userId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final blocked = ref.watch(blockedUsersProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _Header('Appearance'),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (m) => ref.read(themeProvider.notifier).setTheme(m ?? ThemeMode.system),
            child: const Column(children: [
              RadioListTile(value: ThemeMode.system, title: Text('System default')),
              RadioListTile(value: ThemeMode.light, title: Text('Light')),
              RadioListTile(value: ThemeMode.dark, title: Text('Dark')),
            ]),
          ),
          const _Header('Blocked people'),
          if (blocked.isEmpty)
            const ListTile(title: Text('You have not blocked anyone.'))
          else
            for (final b in blocked)
              ListTile(
                leading: UserAvatar(avatarPath: b.profile?.avatarPath, name: b.name),
                title: Text(b.name),
                trailing: TextButton(
                  onPressed: () => ref.read(connectionsRepositoryProvider).unblockUser(b.userId),
                  child: const Text('Unblock'),
                ),
              ),
          const _Header('Account'),
          ListTile(
            leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
            title: Text('Log out', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () => _signOut(context, ref),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
