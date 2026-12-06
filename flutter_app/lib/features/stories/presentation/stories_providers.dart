import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/providers/supabase_providers.dart';
import '../data/stories_repository.dart';

typedef StoryFeed = ({StoryGroup? mine, List<StoryGroup> others});

final storiesRepositoryProvider = Provider<StoriesRepository>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) throw StateError('Not signed in');
  return StoriesRepository(ref.watch(supabaseClientProvider), userId);
});

/// The story feed, refreshed live when stories are posted or deleted.
class StoryFeedNotifier extends AsyncNotifier<StoryFeed> {
  Timer? _debounce;
  Timer? _expiry;

  @override
  Future<StoryFeed> build() async {
    final repo = ref.watch(storiesRepositoryProvider);
    final channel = repo.subscribe(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), refresh);
    });
    ref.onDispose(() {
      _debounce?.cancel();
      _expiry?.cancel();
      repo.unsubscribe(channel);
    });
    final feed = await repo.fetchFeed();
    _scheduleExpiry(feed);
    return feed;
  }

  Future<void> refresh() async {
    final next = await AsyncValue.guard(() => ref.read(storiesRepositoryProvider).fetchFeed());
    // Keep showing the old list if a background refresh fails.
    if (next.hasValue || !state.hasValue) state = next;
    if (next.hasValue) _scheduleExpiry(next.requireValue);
  }

  /// Nothing is sent when a story expires, so reload when the next one does.
  void _scheduleExpiry(StoryFeed feed) {
    _expiry?.cancel();
    final all = [...?feed.mine?.stories, for (final g in feed.others) ...g.stories];
    if (all.isEmpty) return;
    final next = all.map((s) => s.expiresAt).reduce((a, b) => a.isBefore(b) ? a : b);
    final wait = next.difference(DateTime.now()) + const Duration(seconds: 2);
    _expiry = Timer(wait.isNegative ? Duration.zero : wait, refresh);
  }

  /// Marks a story seen locally right away (the server call runs separately).
  void markSeenLocally(String storyId) {
    final feed = state.value;
    if (feed == null) return;
    StoryGroup update(StoryGroup g) =>
        StoryGroup(g.ownerId, [for (final s in g.stories) s.id == storyId ? s.copyWith(viewedByMe: true) : s]);
    state = AsyncData((mine: feed.mine, others: feed.others.map(update).toList()));
  }
}

final storyFeedProvider = AsyncNotifierProvider<StoryFeedNotifier, StoryFeed>(StoryFeedNotifier.new);
