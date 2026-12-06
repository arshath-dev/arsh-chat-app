import 'dart:io';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/logging/app_logger.dart';

const storiesBucket = 'stories';

/// Background colours offered for text stories (stored as #RRGGBB).
const storyColors = ['#6C5CE7', '#00B894', '#0984E3', '#E17055', '#D63031', '#2D3436', '#E84393', '#FDCB6E'];

class Story {
  final String id;
  final String ownerId;
  final String? ownerUsername;
  final String? ownerDisplayName;
  final String? ownerAvatarPath;
  final String type; // text | image
  final String? text;
  final String? mediaPath;
  final String? background;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool viewedByMe;
  final bool likedByMe;
  final int? viewCount; // only on my own stories
  final int? likeCount;

  const Story({
    required this.id,
    required this.ownerId,
    this.ownerUsername,
    this.ownerDisplayName,
    this.ownerAvatarPath,
    required this.type,
    this.text,
    this.mediaPath,
    this.background,
    required this.createdAt,
    required this.expiresAt,
    required this.viewedByMe,
    required this.likedByMe,
    this.viewCount,
    this.likeCount,
  });

  String get ownerName =>
      (ownerDisplayName ?? '').isNotEmpty ? ownerDisplayName! : (ownerUsername ?? 'Unknown');

  factory Story.fromJson(Map<String, dynamic> j) => Story(
        id: j['id'] as String,
        ownerId: j['owner_id'] as String,
        ownerUsername: j['owner_username'] as String?,
        ownerDisplayName: j['owner_display_name'] as String?,
        ownerAvatarPath: j['owner_avatar_path'] as String?,
        type: j['story_type'] as String,
        text: j['text_content'] as String?,
        mediaPath: j['media_path'] as String?,
        background: j['background_config'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        expiresAt: DateTime.parse(j['expires_at'] as String).toLocal(),
        viewedByMe: j['viewed_by_me'] as bool? ?? false,
        likedByMe: j['liked_by_me'] as bool? ?? false,
        viewCount: (j['view_count'] as num?)?.toInt(),
        likeCount: (j['like_count'] as num?)?.toInt(),
      );

  Story copyWith({bool? viewedByMe, bool? likedByMe}) => Story(
        id: id,
        ownerId: ownerId,
        ownerUsername: ownerUsername,
        ownerDisplayName: ownerDisplayName,
        ownerAvatarPath: ownerAvatarPath,
        type: type,
        text: text,
        mediaPath: mediaPath,
        background: background,
        createdAt: createdAt,
        expiresAt: expiresAt,
        viewedByMe: viewedByMe ?? this.viewedByMe,
        likedByMe: likedByMe ?? this.likedByMe,
        viewCount: viewCount,
        likeCount: likeCount,
      );
}

/// All active stories of one person, oldest first.
class StoryGroup {
  final String ownerId;
  final List<Story> stories;
  const StoryGroup(this.ownerId, this.stories);

  Story get latest => stories.last;
  String get ownerName => stories.first.ownerName;
  String? get ownerAvatarPath => stories.first.ownerAvatarPath;
  bool get hasUnseen => stories.any((s) => !s.viewedByMe);

  /// Where to start watching: the first story not yet seen.
  int get firstUnseenIndex {
    final i = stories.indexWhere((s) => !s.viewedByMe);
    return i < 0 ? 0 : i;
  }
}

class StoryViewer {
  final String userId;
  final String name;
  final String? username;
  final String? avatarPath;
  final DateTime viewedAt;
  final bool liked;
  const StoryViewer({required this.userId, required this.name, this.username, this.avatarPath, required this.viewedAt, required this.liked});
}

String storyErrorMessage(Object error) {
  if (error is StorageException) return 'Could not upload the photo. ${error.message}';
  return friendlyError(error);
}

class StoriesRepository {
  final SupabaseClient _client;
  final String _myUserId;

  StoriesRepository(this._client, this._myUserId);

  /// Returns my stories (if any) first, then everyone else: unseen before seen,
  /// most recent first.
  Future<({StoryGroup? mine, List<StoryGroup> others})> fetchFeed() async {
    final res = await _client.rpc('get_story_feed');
    final now = DateTime.now();
    final stories = (res as List)
        .map((r) => Story.fromJson((r as Map).cast<String, dynamic>()))
        // The server already hides expired stories; this guards against a
        // phone clock that is ahead of it.
        .where((s) => s.expiresAt.isAfter(now))
        .toList();

    final byOwner = <String, List<Story>>{};
    for (final s in stories) {
      byOwner.putIfAbsent(s.ownerId, () => []).add(s);
    }
    final groups = byOwner.entries.map((e) {
      e.value.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return StoryGroup(e.key, e.value);
    }).toList();

    final mine = groups.where((g) => g.ownerId == _myUserId).firstOrNull;
    final others = groups.where((g) => g.ownerId != _myUserId).toList()
      ..sort((a, b) {
        if (a.hasUnseen != b.hasUnseen) return a.hasUnseen ? -1 : 1;
        return b.latest.createdAt.compareTo(a.latest.createdAt);
      });
    return (mine: mine, others: others);
  }

  Future<void> createTextStory(String text, String background) async {
    await _client.rpc('create_story', params: {
      'p_story_type': 'text',
      'p_text_content': text,
      'p_media_path': null,
      'p_background_config': background,
    });
  }

  Future<void> createImageStory(String filePath, {String? caption}) async {
    var ext = p.extension(filePath).toLowerCase().replaceFirst('.', '');
    if (ext == 'jpeg' || ext.isEmpty) ext = 'jpg';
    final mimeType = lookupMimeType(filePath) ?? 'image/jpeg';
    final path = '$_myUserId/${const Uuid().v4()}.$ext';

    await _client.storage.from(storiesBucket).upload(
          path,
          File(filePath),
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );
    try {
      await _client.rpc('create_story', params: {
        'p_story_type': 'image',
        'p_text_content': (caption ?? '').trim().isEmpty ? null : caption!.trim(),
        'p_media_path': path,
        'p_background_config': null,
      });
    } catch (_) {
      // The story was refused: remove the photo we just uploaded.
      await _client.storage.from(storiesBucket).remove([path]).catchError((_) => <FileObject>[]);
      rethrow;
    }
  }

  Future<String> signedUrl(String mediaPath) =>
      _client.storage.from(storiesBucket).createSignedUrl(mediaPath, 60 * 60);

  Future<void> markViewed(String storyId) => _client.rpc('mark_story_viewed', params: {'p_story_id': storyId});

  Future<bool> toggleLike(String storyId) async =>
      (await _client.rpc('toggle_story_like', params: {'p_story_id': storyId})) as bool;

  Future<List<StoryViewer>> viewers(String storyId) async {
    final res = await _client.rpc('get_story_viewers', params: {'p_story_id': storyId});
    return (res as List).map((r) {
      final j = (r as Map).cast<String, dynamic>();
      final display = j['display_name'] as String?;
      return StoryViewer(
        userId: j['user_id'] as String,
        name: (display ?? '').isNotEmpty ? display! : (j['username'] as String? ?? 'Unknown'),
        username: j['username'] as String?,
        avatarPath: j['avatar_path'] as String?,
        viewedAt: DateTime.parse(j['viewed_at'] as String).toLocal(),
        liked: j['liked'] as bool? ?? false,
      );
    }).toList();
  }

  Future<void> delete(String storyId) => _client.rpc('delete_story', params: {'p_story_id': storyId});

  /// Calls [onChange] when a story I can see is added or removed.
  RealtimeChannel subscribe(void Function() onChange) {
    return _client
        .channel('stories-feed-$_myUserId')
        .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'stories', callback: (_) => onChange())
        .subscribe();
  }

  Future<void> unsubscribe(RealtimeChannel channel) => _client.removeChannel(channel);
}
