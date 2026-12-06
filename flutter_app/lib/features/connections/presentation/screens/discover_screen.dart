import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../providers/connections_providers.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isLoading = false;

  void _performSearch(String query) async {
    if (query.length < 2) return;
    
    setState(() => _isLoading = true);
    try {
      final client = ref.read(supabaseClientProvider);
      final response = await client.rpc('search_users', params: {
        'p_search_query': query,
        'p_limit': 20,
      });
      
      setState(() {
        _searchResults = response as List;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Search failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // For QR Code, we need the share token. It should be in the current user's profile.
    // For now we'll just mock it or assume it's fetched.
    final shareToken = "sample_share_token_12345";
    final qrData = "arsh://profile/$shareToken?v=1";

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search username or display name',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: _performSearch,
            ),
          ),
          
          if (_isLoading)
            const CircularProgressIndicator()
          else if (_searchResults.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final user = _searchResults[index];
                  return ListTile(
                    title: Text(user['display_name'] ?? user['username'] ?? 'Unknown'),
                    subtitle: Text(user['relationship_state']),
                    trailing: _buildActionBtn(user),
                  );
                },
              ),
            )
          else
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Your Profile QR Code'),
                    const SizedBox(height: 16),
                    QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan QR Code'),
                      onPressed: () {
                        // TODO: Open MobileScanner
                      },
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.contacts),
                      label: const Text('Find from Contacts'),
                      onPressed: () {
                        // TODO: Request permissions & execute contact hashing flow
                      },
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget? _buildActionBtn(Map<String, dynamic> user) {
    final state = user['relationship_state'];
    if (state == 'none') {
      return ElevatedButton(
        child: const Text('Connect'),
        onPressed: () {
          ref.read(connectionsRepositoryProvider).sendRequest(user['id']);
        },
      );
    } else if (state == 'pending_outgoing') {
      return const OutlinedButton(onPressed: null, child: Text('Requested'));
    } else if (state == 'pending_incoming') {
      return ElevatedButton(
        child: const Text('Accept'),
        onPressed: () {
          // Requires the request ID, which we'd need to fetch or include in search results if possible, 
          // or we handle accept via a different flow. For UI mock:
        },
      );
    } else if (state == 'accepted') {
      return IconButton(
        icon: const Icon(Icons.message),
        onPressed: () async {
           final chatId = await ref.read(connectionsRepositoryProvider).getOrCreateDirectConversation(user['id']);
           if (context.mounted) {
             ChatDetailRoute(chatId: chatId).push(context);
           }
        },
      );
    }
    return null;
  }
}
