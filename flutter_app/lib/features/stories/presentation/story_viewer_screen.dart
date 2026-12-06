import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/providers/database_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../data/stories_repository.dart';
import 'create_story_screen.dart';
import 'stories_providers.dart';

/// Full-screen story player. Plays every story of [groups][initialGroup]
/// and then moves on to the next person.
class StoryViewerScreen extends ConsumerStatefulWidget {
  final List<StoryGroup> groups;
  final int initialGroup;
  const StoryViewerScreen({super.key, required this.groups, required this.initialGroup});

  @override
  ConsumerState<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends ConsumerState<StoryViewerScreen> with SingleTickerProviderStateMixin {
  static const _duration = Duration(seconds: 6);

  late final AnimationController _progress;
  late int _group;
  late int _index;
  final _liked = <String, bool>{};
  final _urls = <String, Future<String>>{};
  bool _ready = false; // media for the current story is on screen
  bool _held = false;
  bool _closing = false;

  StoryGroup get _currentGroup => widget.groups[_group];
  Story get _story => _currentGroup.stories[_index];
  bool get _isMine => _story.ownerId == ref.read(currentUserIdProvider);

  @override
  void initState() {
    super.initState();
    _group = widget.initialGroup;
    _index = _currentGroup.firstUnseenIndex;
    _progress = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _next();
      });
    _show();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _show() {
    _progress.stop();
    _progress.value = 0;
    final story = _story;
    _ready = story.type == 'text';
    if (_ready) _progress.forward();

    if (!_isMine && !story.viewedByMe) {
      // _show runs from initState too, where providers must not change:
      // update the feed after this build.
      Future(() {
        if (!mounted) return;
        ref.read(storyFeedProvider.notifier).markSeenLocally(story.id);
        ref.read(storiesRepositoryProvider).markViewed(story.id).catchError((_) {});
      });
    }
    // Load the next photo early.
    final nextIndex = _index + 1;
    if (nextIndex < _currentGroup.stories.length) _url(_currentGroup.stories[nextIndex]);
  }

  Future<String>? _url(Story s) {
    if (s.mediaPath == null) return null;
    return _urls.putIfAbsent(s.id, () => ref.read(storiesRepositoryProvider).signedUrl(s.mediaPath!));
  }

  void _mediaLoaded() {
    if (_ready || !mounted) return;
    _ready = true;
    if (!_held) _progress.forward();
  }

  void _next() {
    if (_index + 1 < _currentGroup.stories.length) {
      setState(() => _index++);
    } else if (_group + 1 < widget.groups.length) {
      setState(() {
        _group++;
        _index = _currentGroup.firstUnseenIndex;
      });
    } else {
      _close();
      return;
    }
    _show();
  }

  void _previous() {
    if (_index > 0) {
      setState(() => _index--);
    } else if (_group > 0) {
      setState(() {
        _group--;
        _index = 0;
      });
    } else {
      _progress.value = 0;
      if (_ready && !_held) _progress.forward();
      return;
    }
    _show();
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  void _hold(bool held) {
    _held = held;
    if (held) {
      _progress.stop();
    } else if (_ready) {
      _progress.forward();
    }
  }

  /// Pauses the story while a sheet or dialog is open.
  Future<T?> _paused<T>(Future<T?> Function() open) async {
    _hold(true);
    final result = await open();
    if (mounted && !_closing) _hold(false);
    return result;
  }

  Future<void> _toggleLike() async {
    final story = _story;
    final before = _liked[story.id] ?? story.likedByMe;
    setState(() => _liked[story.id] = !before);
    try {
      final now = await ref.read(storiesRepositoryProvider).toggleLike(story.id);
      if (mounted) setState(() => _liked[story.id] = now);
    } catch (e) {
      if (!mounted) return;
      setState(() => _liked[story.id] = before);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(storyErrorMessage(e))));
    }
  }

  Future<void> _showViewers() async {
    final story = _story;
    await _paused(() => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (ctx) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.5,
            builder: (ctx, scroll) => FutureBuilder<List<StoryViewer>>(
              future: ref.read(storiesRepositoryProvider).viewers(story.id),
              builder: (ctx, snap) {
                if (snap.hasError) return Center(child: Text(storyErrorMessage(snap.error!)));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final viewers = snap.data!;
                return ListView(controller: scroll, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text('Viewed by ${viewers.length}', style: Theme.of(ctx).textTheme.titleMedium),
                  ),
                  if (viewers.isEmpty)
                    const Padding(padding: EdgeInsets.all(24), child: Text('No views yet.', textAlign: TextAlign.center)),
                  for (final v in viewers)
                    ListTile(
                      leading: UserAvatar(avatarPath: v.avatarPath, name: v.name),
                      title: Text(v.name),
                      subtitle: Text(timeago.format(v.viewedAt)),
                      trailing: v.liked ? const Icon(Icons.favorite, color: Colors.redAccent) : null,
                    ),
                ]);
              },
            ),
          ),
        ));
  }

  Future<void> _delete() async {
    final story = _story;
    final ok = await _paused(() => showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete this story?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
            ],
          ),
        ));
    if (ok != true || !mounted) return;
    try {
      await ref.read(storiesRepositoryProvider).delete(story.id);
      await ref.read(storyFeedProvider.notifier).refresh();
      if (mounted) _close();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(storyErrorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = _story;
    final stories = _currentGroup.stories;
    final liked = _liked[story.id] ?? story.likedByMe;
    final mine = _isMine;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => d.globalPosition.dx < MediaQuery.sizeOf(context).width / 3 ? _previous() : _next(),
        onLongPressStart: (_) => _hold(true),
        onLongPressEnd: (_) => _hold(false),
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > 300) _close();
        },
        child: Stack(fit: StackFit.expand, children: [
          _StoryContent(key: ValueKey(story.id), story: story, url: _url(story), onLoaded: _mediaLoaded),
          // Top shade + progress + header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black54, Colors.transparent]),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                  child: Column(children: [
                    Row(children: [
                      for (var i = 0; i < stories.length; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: i == _index
                                  ? AnimatedBuilder(
                                      animation: _progress,
                                      builder: (_, _) => LinearProgressIndicator(
                                        value: _progress.value,
                                        minHeight: 3,
                                        backgroundColor: Colors.white30,
                                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                                      ),
                                    )
                                  : LinearProgressIndicator(
                                      value: i < _index ? 1 : 0,
                                      minHeight: 3,
                                      backgroundColor: Colors.white30,
                                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                                    ),
                            ),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      UserAvatar(avatarPath: story.ownerAvatarPath, name: story.ownerName, radius: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(mine ? 'My story' : story.ownerName,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          Text(timeago.format(story.createdAt), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ]),
                      ),
                      if (mine)
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline, color: Colors.white),
                          onPressed: _delete,
                        ),
                      IconButton(
                        tooltip: 'Close',
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: _close,
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
          // Bottom: caption + actions
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black54, Colors.transparent]),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 8, 12),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (story.type == 'image' && (story.text ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12, right: 8),
                        child: Text(story.text!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    Row(children: [
                      if (mine)
                        TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          onPressed: _showViewers,
                          icon: const Icon(Icons.visibility_outlined),
                          label: Text('${story.viewCount ?? 0}${(story.likeCount ?? 0) > 0 ? '  ·  ♥ ${story.likeCount}' : ''}'),
                        ),
                      const Spacer(),
                      if (!mine)
                        IconButton(
                          tooltip: liked ? 'Unlike' : 'Like',
                          iconSize: 30,
                          icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? Colors.redAccent : Colors.white),
                          onPressed: _toggleLike,
                        ),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _StoryContent extends StatelessWidget {
  final Story story;
  final Future<String>? url;
  final VoidCallback onLoaded;
  const _StoryContent({super.key, required this.story, required this.url, required this.onLoaded});

  @override
  Widget build(BuildContext context) {
    if (story.type == 'text') {
      return ColoredBox(
        color: storyColor(story.background),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              story.text ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
    }
    return FutureBuilder<String>(
      future: url,
      builder: (context, snap) {
        if (snap.hasError) {
          WidgetsBinding.instance.addPostFrameCallback((_) => onLoaded());
          return const Center(child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 64));
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: Colors.white));
        return CachedNetworkImage(
          imageUrl: snap.data!,
          cacheKey: story.mediaPath,
          fit: BoxFit.contain,
          placeholder: (_, _) => const Center(child: CircularProgressIndicator(color: Colors.white)),
          errorWidget: (_, _, _) {
            WidgetsBinding.instance.addPostFrameCallback((_) => onLoaded());
            return const Center(child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 64));
          },
          imageBuilder: (context, provider) {
            WidgetsBinding.instance.addPostFrameCallback((_) => onLoaded());
            return Image(image: provider, fit: BoxFit.contain);
          },
        );
      },
    );
  }
}
