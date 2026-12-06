import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/providers/current_user_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../groups/data/groups_repository.dart';
import '../../../groups/presentation/create_group_screen.dart';
import '../providers/connections_providers.dart';

const _qrPrefix = 'arsh://profile/';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  bool _searchFailed = false;
  String _lastQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
  }

  Future<void> _search(String raw) async {
    final query = raw.trim().replaceFirst(RegExp(r'^@'), '');
    _lastQuery = query;
    if (query.length < 2) {
      setState(() => _results = []);
      return;
    }
    setState(() => _loading = true);
    try {
      final rows = await ref.read(connectionsRepositoryProvider).searchUsers(query);
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _results = rows;
        _searchFailed = false;
      });
    } catch (e) {
      if (mounted && query == _lastQuery) setState(() => _searchFailed = true);
      if (mounted) _snack('Search failed. ${friendlyError(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String text) {
    if (!mounted) return; // results can arrive after the screen is closed
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _setState(String userId, String state) {
    setState(() {
      _results = [
        for (final r in _results)
          if (r['id'] == userId) {...r, 'relationship_state': state} else r,
      ];
    });
  }

  Future<void> _connect(String userId) async {
    try {
      await ref.read(connectionsRepositoryProvider).sendRequest(userId);
      _setState(userId, 'pending_outgoing');
      _snack('Request sent');
    } catch (e) {
      if (e.toString().contains('incoming_request_exists')) {
        _setState(userId, 'pending_incoming');
        _snack('They already sent you a request. Tap Accept.');
      } else {
        _snack('Could not send request. ${friendlyError(e)}');
      }
    }
  }

  Future<void> _accept(String userId) async {
    final repo = ref.read(connectionsRepositoryProvider);
    try {
      await ref.read(connectionsSyncServiceProvider).refresh();
      final requestId = await repo.incomingRequestIdFrom(userId);
      if (requestId == null) {
        _snack('That request is no longer available.');
        return;
      }
      await repo.acceptRequest(requestId);
      _setState(userId, 'accepted');
      _snack('Connected');
    } catch (e) {
      _snack('Could not accept. ${friendlyError(e)}');
    }
  }

  Future<void> _message(String userId) async {
    try {
      final chatId = await ref.read(connectionsRepositoryProvider).getOrCreateDirectConversation(userId);
      if (mounted) ChatDetailRoute(chatId: chatId).go(context);
    } catch (e) {
      _snack('Could not open chat. ${friendlyError(e)}');
    }
  }

  Future<void> _scan() async {
    final value = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const _QrScannerPage()));
    if (value == null || !mounted) return;
    if (value.startsWith(groupInvitePrefix)) {
      await showJoinGroupDialog(context, ref, initialLink: value);
      return;
    }
    if (!value.startsWith(_qrPrefix)) {
      _snack('That is not an Arsh profile or group code.');
      return;
    }
    final token = Uri.parse(value).pathSegments.isEmpty ? '' : Uri.parse(value).pathSegments.last;
    Map<String, dynamic>? user;
    try {
      user = await ref.read(connectionsRepositoryProvider).findByShareToken(token);
    } catch (e) {
      if (mounted) _snack('Could not look up that code. ${friendlyError(e)}');
      return;
    }
    if (!mounted) return;
    final found = user;
    if (found == null) {
      _snack('Profile not found.');
      return;
    }
    final name = (found['display_name'] as String?)?.isNotEmpty == true
        ? found['display_name'] as String
        : found['username'] as String? ?? 'this user';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Connect with $name?'),
        content: Text('@${found['username'] ?? ''}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send request')),
        ],
      ),
    );
    if (ok == true) await _connect(found['id'] as String);
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider).value;
    final showResults = _searchController.text.trim().length >= 2;

    return Scaffold(
      appBar: AppBar(title: const Text('Find people')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by username or name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : null,
              ),
              onChanged: _onChanged,
              onSubmitted: _search,
            ),
          ),
          Expanded(
            child: showResults
                ? (_results.isEmpty && !_loading
                      ? Center(child: Text(_searchFailed ? 'Could not search right now.' : 'No people found.'))
                      : ListView.builder(
                          itemCount: _results.length,
                          itemBuilder: (context, index) {
                            final user = _results[index];
                            final name = (user['display_name'] as String?)?.isNotEmpty == true
                                ? user['display_name'] as String
                                : user['username'] as String? ?? 'Unknown';
                            return ListTile(
                              leading: UserAvatar(avatarPath: user['avatar_path'] as String?, name: name),
                              title: Text(name),
                              subtitle: Text('@${user['username'] ?? ''}'),
                              trailing: _actionFor(user),
                            );
                          },
                        ))
                : _MyCode(token: me?.profileShareToken, onScan: _scan),
          ),
        ],
      ),
    );
  }

  Widget? _actionFor(Map<String, dynamic> user) {
    final id = user['id'] as String;
    switch (user['relationship_state']) {
      case 'pending_outgoing':
        return const OutlinedButton(onPressed: null, child: Text('Requested'));
      case 'pending_incoming':
        return FilledButton(onPressed: () => _accept(id), child: const Text('Accept'));
      case 'accepted':
        return IconButton(tooltip: 'Message', icon: const Icon(Icons.chat_bubble_outline), onPressed: () => _message(id));
      default:
        return FilledButton.tonal(onPressed: () => _connect(id), child: const Text('Connect'));
    }
  }
}

class _MyCode extends StatelessWidget {
  final String? token;
  final VoidCallback onScan;
  const _MyCode({required this.token, required this.onScan});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text('Your profile code', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('Others can scan this to send you a request.', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          if (token == null)
            const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: QrImageView(data: '$_qrPrefix$token', size: 200),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(icon: const Icon(Icons.qr_code_scanner), label: const Text('Scan a code'), onPressed: onScan),
        ],
      ),
    );
  }
}

class _QrScannerPage extends StatefulWidget {
  const _QrScannerPage();

  @override
  State<_QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<_QrScannerPage> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a code')),
      body: MobileScanner(
        onDetect: (capture) {
          if (_done) return;
          final value = capture.barcodes.firstOrNull?.rawValue;
          if (value == null) return;
          _done = true;
          Navigator.of(context).pop(value);
        },
      ),
    );
  }
}
