import {
  View, StyleSheet, ScrollView, TouchableOpacity, Dimensions,
  ActivityIndicator, Text,
} from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import { Image } from 'react-native';

const { width: SCREEN_WIDTH } = Dimensions.get('window');

function timeAgo(ms: number) {
  const diff = Date.now() - ms;
  const mins = Math.floor(diff / 60000);
  if (mins < 1) return 'just now';
  if (mins < 60) return `${mins}m ago`;
  const hrs = Math.floor(mins / 60);
  if (hrs < 24) return `${hrs}h ago`;
  return `${Math.floor(hrs / 24)}d ago`;
}

export default function StoriesScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();

  const friendsStories = useQuery(api.stories.getFriendsStories);
  const myStoriesData = useQuery(api.stories.getMyStories);

  const isLoading = friendsStories === undefined;

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { paddingTop: insets.top + 12, backgroundColor: Colors[theme].surface }]}>
        <Typography variant="heading" weight="semiBold">Stories</Typography>
        <TouchableOpacity
          style={[styles.newBtn, { backgroundColor: Colors[theme].primary }]}
          onPress={() => router.push('/story/create' as any)}
          activeOpacity={0.8}
        >
          <Ionicons name="add" size={20} color="#FFF" />
          <Typography variant="small" weight="semiBold" style={{ color: '#FFF', marginLeft: 4 }}>New</Typography>
        </TouchableOpacity>
      </View>

      {isLoading ? (
        <View style={styles.center}>
          <ActivityIndicator size="large" color={Colors[theme].primary} />
        </View>
      ) : (
        <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: 120 }}>
          {/* Horizontal bubbles row */}
          <ScrollView
            horizontal
            showsHorizontalScrollIndicator={false}
            contentContainerStyle={[styles.bubblesRow, { paddingTop: 16 }]}
          >
            {/* My story bubble */}
            <TouchableOpacity
              style={styles.bubbleItem}
              onPress={() => {
                if (myStoriesData?.stories && myStoriesData.stories.length > 0) {
                  router.push('/story/manage' as any);
                } else {
                  router.push('/story/create' as any);
                }
              }}
              activeOpacity={0.8}
            >
              <View style={[styles.ringWrapper, { borderColor: myStoriesData?.stories?.length ? Colors[theme].primary : 'transparent' }]}>
                <Avatar
                  uri={myStoriesData?.author?.avatarUrl}
                  name={myStoriesData?.author?.name || 'Me'}
                  size={64}
                />
                <View style={[styles.addBubble, { backgroundColor: Colors[theme].primary }]}>
                  <Ionicons name="add" size={14} color="#FFF" />
                </View>
              </View>
              <Typography variant="caption" numberOfLines={1} style={styles.bubbleName}>
                Your story
              </Typography>
            </TouchableOpacity>

            {/* Friend bubbles */}
            {(friendsStories || []).map((group: any, i: number) => (
              <TouchableOpacity
                key={group.author._id}
                style={styles.bubbleItem}
                onPress={() => router.push({ pathname: '/story/view', params: { authorIndex: String(i), isMine: 'false' } } as any)}
                activeOpacity={0.8}
              >
                <View style={[
                  styles.ringWrapper,
                  {
                    borderColor: group.hasUnseen
                      ? Colors[theme].primary
                      : Colors[theme].textSecondary + '40',
                    borderWidth: group.hasUnseen ? 2.5 : 1.5,
                  }
                ]}>
                  <Avatar uri={group.author.avatarUrl} name={group.author.name || 'User'} size={64} />
                </View>
                <Typography variant="caption" numberOfLines={1} style={styles.bubbleName}>
                  {group.author.name?.split(' ')[0] || 'User'}
                </Typography>
              </TouchableOpacity>
            ))}
          </ScrollView>

          {/* Divider */}
          <View style={[styles.divider, { backgroundColor: Colors[theme].border }]} />

          {/* Story Feed */}
          {(friendsStories || []).length === 0 ? (
            <View style={styles.emptyState}>
              <View style={[styles.emptyIcon, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Ionicons name="film-outline" size={48} color={Colors[theme].primary} />
              </View>
              <Typography variant="subheading" weight="semiBold" style={{ marginBottom: 8, marginTop: 20 }}>
                No Stories Yet
              </Typography>
              <Typography variant="body" color="secondary" style={{ textAlign: 'center', paddingHorizontal: 40 }}>
                Stories from your friends will appear here. Add friends to see their moments!
              </Typography>
            </View>
          ) : (
            (friendsStories || []).map((group: any, i: number) => {
              const latestStory = group.stories[group.stories.length - 1];
              return (
                <TouchableOpacity
                  key={group.author._id}
                  style={[styles.feedCard, { backgroundColor: Colors[theme].surfaceElevated }]}
                  onPress={() => router.push({ pathname: '/story/view', params: { authorIndex: String(i), isMine: 'false' } } as any)}
                  activeOpacity={0.85}
                >
                  {/* Preview thumbnail */}
                  <View style={styles.feedThumb}>
                    {latestStory.type === 'text' ? (
                      <View style={[styles.textThumb, { backgroundColor: latestStory.backgroundColor || Colors[theme].primary }]}>
                        <Text style={styles.textThumbContent} numberOfLines={3}>
                          {latestStory.body}
                        </Text>
                      </View>
                    ) : (
                      <View style={{ flex: 1 }}>
                        <Image
                          source={{ uri: latestStory.mediaUrl }}
                          style={styles.mediaThumb}
                          resizeMode="cover"
                        />
                        {/* Video play badge */}
                        {latestStory.type === 'video' && (
                          <View style={styles.playBadge}>
                            <Ionicons name="play" size={22} color="#FFF" />
                          </View>
                        )}
                      </View>
                    )}
                  </View>

                  {/* Info */}
                  <View style={styles.feedInfo}>
                    <View style={[styles.feedRing, {
                      borderColor: group.hasUnseen ? Colors[theme].primary : Colors[theme].textSecondary + '40'
                    }]}>
                      <Avatar uri={group.author.avatarUrl} name={group.author.name || 'User'} size={40} />
                    </View>
                    <View style={{ flex: 1, marginLeft: 12 }}>
                      <Typography variant="body" weight="semiBold" numberOfLines={1}>
                        {group.author.name || 'Unknown'}
                      </Typography>
                      <Typography variant="caption" color="secondary">
                        {timeAgo(latestStory._creationTime)} · {group.stories.length} {group.stories.length === 1 ? 'story' : 'stories'}
                      </Typography>
                    </View>
                    {group.hasUnseen && (
                      <View style={[styles.unseenDot, { backgroundColor: Colors[theme].primary }]} />
                    )}
                  </View>
                </TouchableOpacity>
              );
            })
          )}
        </ScrollView>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row', alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 20, paddingBottom: 14,
  },
  newBtn: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 14, paddingVertical: 8,
    borderRadius: 20,
  },
  center: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  bubblesRow: { paddingHorizontal: 16, gap: 16 },
  bubbleItem: { alignItems: 'center', width: 76 },
  ringWrapper: {
    width: 72, height: 72, borderRadius: 36,
    borderWidth: 2.5, borderColor: 'transparent',
    justifyContent: 'center', alignItems: 'center',
    padding: 3,
  },
  addBubble: {
    position: 'absolute', bottom: -2, right: -2,
    width: 22, height: 22, borderRadius: 11,
    justifyContent: 'center', alignItems: 'center',
    borderWidth: 2, borderColor: '#FFF',
  },
  bubbleName: { marginTop: 6, textAlign: 'center' },
  divider: { height: StyleSheet.hairlineWidth, marginVertical: 16, marginHorizontal: 20 },
  feedCard: {
    marginHorizontal: 16, marginBottom: 12, borderRadius: 20,
    overflow: 'hidden',
  },
  feedThumb: { width: '100%', height: 180 },
  textThumb: {
    flex: 1, justifyContent: 'center', alignItems: 'center', padding: 20,
  },
  textThumbContent: { color: '#FFF', fontSize: 22, fontWeight: '700', textAlign: 'center' },
  mediaThumb: { width: '100%', height: 180 },
  playBadge: {
    position: 'absolute',
    top: '50%', left: '50%',
    marginTop: -24, marginLeft: -24,
    width: 48, height: 48, borderRadius: 24,
    backgroundColor: 'rgba(0,0,0,0.55)',
    justifyContent: 'center', alignItems: 'center',
  },
  feedInfo: {
    flexDirection: 'row', alignItems: 'center',
    padding: 12,
  },
  feedRing: {
    width: 44, height: 44, borderRadius: 22,
    borderWidth: 2, padding: 2,
    justifyContent: 'center', alignItems: 'center',
  },
  unseenDot: {
    width: 10, height: 10, borderRadius: 5, marginLeft: 8,
  },
  emptyState: { alignItems: 'center', marginTop: 60, paddingHorizontal: 20 },
  emptyIcon: {
    width: 100, height: 100, borderRadius: 50,
    justifyContent: 'center', alignItems: 'center',
  },
});
