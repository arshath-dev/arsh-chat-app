import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/providers/current_user_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../data/stories_repository.dart';
import 'create_story_screen.dart';
import 'stories_providers.dart';
import 'story_viewer_screen.dart';

class StoriesScreen extends ConsumerWidget {
  const StoriesScreen({super.key});

  Future<void> _addStory(BuildContext context) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.text_fields), title: const Text('Text'), onTap: () => Navigator.pop(ctx, 'text')),
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Photo'), onTap: () => Navigator.pop(ctx, 'gallery')),
          ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Camera'), onTap: () => Navigator.pop(ctx, 'camera')),
        ]),
      ),
    );
    if (choice == null || !context.mounted) return;

    String? imagePath;
    if (choice != 'text') {
      final image = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1440,
        maxHeight: 2560,
      );
      if (image == null || !context.mounted) return;
      imagePath = image.path;
    }
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => CreateStoryScreen(imagePath: imagePath),
    ));
  }

  void _open(BuildContext context, List<StoryGroup> groups, int index) {
    Navigator.of(context, rootNavigator: true).push(PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => StoryViewerScreen(groups: groups, initialGroup: index),
      transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(storyFeedProvider);
    final me = ref.watch(currentUserProvider).value;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Stories')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add to your story',
        onPressed: () => _addStory(context),
        child: const Icon(Icons.add_a_photo_outlined),
      ),
      body: feedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(storyErrorMessage(e)),
            TextButton(onPressed: () => ref.invalidate(storyFeedProvider), child: const Text('Retry')),
          ]),
        ),
        data: (feed) {
          final mine = feed.mine;
          final unseen = feed.others.where((g) => g.hasUnseen).toList();
          final seen = feed.others.where((g) => !g.hasUnseen).toList();
          return RefreshIndicator(
            onRefresh: () => ref.read(storyFeedProvider.notifier).refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Stack(clipBehavior: Clip.none, children: [
                    _Ring(
                      active: mine != null,
                      seen: true,
                      child: UserAvatar(avatarPath: me?.avatarPath, name: me?.nameOrUsername ?? '?', radius: 26),
                    ),
                    if (mine == null)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: scheme.surface,
                          child: CircleAvatar(radius: 9, backgroundColor: scheme.primary, child: Icon(Icons.add, size: 14, color: scheme.onPrimary)),
                        ),
                      ),
                  ]),
                  title: const Text('My story', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(mine == null
                      ? 'Tap to add a story. It disappears after 24 hours.'
                      : '${mine.stories.length} ${mine.stories.length == 1 ? 'story' : 'stories'} · ${timeago.format(mine.latest.createdAt)}'),
                  onTap: mine == null ? () => _addStory(context) : () => _open(context, [mine], 0),
                ),
                if (feed.others.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
                    child: Column(children: [
                      Icon(Icons.auto_awesome_outlined, size: 56, color: scheme.onSurfaceVariant),
                      const SizedBox(height: 12),
                      const Text('No stories from your connections right now.', textAlign: TextAlign.center),
                    ]),
                  ),
                if (unseen.isNotEmpty) const _Header('Recent updates'),
                for (final g in unseen) _GroupTile(group: g, onTap: () => _open(context, feed.others, feed.others.indexOf(g))),
                if (seen.isNotEmpty) const _Header('Viewed'),
                for (final g in seen) _GroupTile(group: g, onTap: () => _open(context, feed.others, feed.others.indexOf(g))),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  final StoryGroup group;
  final VoidCallback onTap;
  const _GroupTile({required this.group, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _Ring(
        active: true,
        seen: !group.hasUnseen,
        child: UserAvatar(avatarPath: group.ownerAvatarPath, name: group.ownerName, radius: 26),
      ),
      title: Text(group.ownerName, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(timeago.format(group.latest.createdAt)),
      onTap: onTap,
    );
  }
}

/// Coloured ring around an avatar: primary when there is something new.
class _Ring extends StatelessWidget {
  final bool active;
  final bool seen;
  final Widget child;
  const _Ring({required this.active, required this.seen, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          width: 2.5,
          color: !active ? Colors.transparent : (seen ? scheme.outlineVariant : scheme.primary),
        ),
      ),
      child: child,
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
