import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class MediaCacheService {
  final SupabaseClient _client;
  
  // Cache signed URLs in memory for quick subsequent access
  // Key: storagePath, Value: {url, expiresAt}
  final Map<String, _CachedUrl> _urlCache = {};

  MediaCacheService(this._client);

  Future<String> getSignedUrl(String storagePath) async {
    final cached = _urlCache[storagePath];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.url;
    }

    // Generate short-lived signed URL (e.g. 60 seconds)
    final url = await _client.storage.from('chat-media').createSignedUrl(storagePath, 60);
    
    _urlCache[storagePath] = _CachedUrl(
      url: url,
      expiresAt: DateTime.now().add(const Duration(seconds: 50)),
    );

    return url;
  }

  Future<void> clearUserCache(String userId) async {
    _urlCache.clear();
    
    try {
      final tempDir = await getTemporaryDirectory();
      // Assume files are prefixed or in a folder by user ID if we stored them
      // For now, clear all cached media related to chats
      final chatMediaDir = Directory(p.join(tempDir.path, 'chat_media', userId));
      if (await chatMediaDir.exists()) {
        await chatMediaDir.delete(recursive: true);
      }
    } catch (e) {
      // Ignore directory errors
    }
  }

  Future<void> clearAttachment(String attachmentId) async {
    // Clear any specific attachment local files or cache entries if implemented
  }

  Future<void> enforceCacheLimit() async {
    // Remove oldest entries if map exceeds a certain size
    if (_urlCache.length > 200) {
      removeExpiredEntries();
    }
  }

  Future<void> removeExpiredEntries() async {
    final now = DateTime.now();
    _urlCache.removeWhere((key, value) => value.expiresAt.isBefore(now));
  }
}

class _CachedUrl {
  final String url;
  final DateTime expiresAt;

  _CachedUrl({required this.url, required this.expiresAt});
}
