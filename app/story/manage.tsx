import {
  View, StyleSheet, FlatList, TouchableOpacity, ScrollView,
  ActivityIndicator, Image, Modal, Pressable,
} from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useState } from 'react';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useVideoPlayer, VideoView } from 'expo-video';

function VideoThumbnail({ uri, style }: { uri: string; style: any }) {
  const player = useVideoPlayer(uri, (p) => {
    p.muted = true;
    p.pause();
  });
  return <VideoView player={player} style={style} contentFit="cover" nativeControls={false} />;
}

function timeAgo(ms: number) {
  const diff = Date.now() - ms;
  const mins = Math.floor(diff / 60000);
  if (mins < 1) return 'just now';
  if (mins < 60) return `${mins}m ago`;
  return `${Math.floor(mins / 60)}h ago`;
}

function timeLeft(expiresAt: number) {
  const ms = expiresAt - Date.now();
  if (ms <= 0) return 'Expired';
  const hrs = Math.floor(ms / 3600000);
  const mins = Math.floor((ms % 3600000) / 60000);
  if (hrs > 0) return `${hrs}h ${mins}m left`;
  return `${mins}m left`;
}

type Sheet = { type: 'viewers' | 'likers'; storyId: string } | null;

function UserListSheet({
  sheet, onClose, theme,
}: {
  sheet: Sheet; onClose: () => void; theme: string;
}) {
  const viewers = useQuery(
    api.stories.getStoryViewers,
    sheet?.type === 'viewers' ? { storyId: sheet.storyId as any } : 'skip'
  );
  const likers = useQuery(
    api.stories.getStoryLikers,
    sheet?.type === 'likers' ? { storyId: sheet.storyId as any } : 'skip'
  );

  const router = useRouter();
  const users = sheet?.type === 'viewers' ? viewers : likers;
  const title = sheet?.type === 'viewers' ? 'Viewers' : 'Likes';
  const icon = sheet?.type === 'viewers' ? 'eye-outline' : 'heart-outline';

  return (
    <Modal visible={!!sheet} transparent animationType="slide" onRequestClose={onClose}>
      <Pressable style={styles.modalBg} onPress={onClose}>
        <View
          style={[styles.sheetContent, { backgroundColor: (Colors as any)[theme].surface }]}
          onStartShouldSetResponder={() => true}
        >
          <View style={styles.sheetHandle} />
          <View style={styles.sheetHeader}>
            <Ionicons name={icon as any} size={22} color={(Colors as any)[theme].primary} />
            <Typography variant="subheading" weight="semiBold" style={{ marginLeft: 8 }}>{title}</Typography>
          </View>

          {users === undefined ? (
            <ActivityIndicator style={{ marginTop: 32 }} color={(Colors as any)[theme].primary} />
          ) : users.length === 0 ? (
            <View style={styles.emptySheet}>
              <Ionicons name={icon as any} size={40} color={(Colors as any)[theme].textSecondary} />
              <Typography variant="body" color="secondary" style={{ marginTop: 12 }}>
                No {title.toLowerCase()} yet
              </Typography>
            </View>
          ) : (
            <FlatList
              data={users}
              keyExtractor={(u: any) => u?._id || Math.random().toString()}
              renderItem={({ item: u }: any) => {
                if (!u) return null;
                return (
                  <TouchableOpacity
                    style={styles.userRow}
                    onPress={() => { onClose(); router.push(`/user/${u._id}` as any); }}
                    activeOpacity={0.7}
                  >
                    <Avatar uri={u.avatarUrl} name={u.name || 'User'} size={44} />
                    <View style={{ flex: 1, marginLeft: 12 }}>
                      <Typography variant="body" weight="semiBold">{u.name || 'Unknown'}</Typography>
                      {u.handle && <Typography variant="caption" color="secondary">@{u.handle}</Typography>}
                    </View>
                    <Ionicons name="chevron-forward" size={18} color={(Colors as any)[theme].textSecondary} />
                  </TouchableOpacity>
                );
              }}
            />
          )}
        </View>
      </Pressable>
    </Modal>
  );
}

export default function StoryManagerScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();

  const myStoriesData = useQuery(api.stories.getMyStories);
  const deleteStory = useMutation(api.stories.deleteStory);

  const [sheet, setSheet] = useState<Sheet>(null);

  const handleDelete = (storyId: string) => {
    Alert.alert('Delete Story', 'Remove this story? This cannot be undone.', [
      { text: 'Cancel', style: 'cancel' },
      {
        text: 'Delete', style: 'destructive',
        onPress: async () => {
          await deleteStory({ storyId: storyId as any });
        }
      }
    ]);
  };

  const stories = myStoriesData?.stories || [];

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { paddingTop: insets.top + 8, backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.backBtn}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="heading" weight="semiBold">My Stories</Typography>
        <TouchableOpacity
          style={[styles.addBtn, { backgroundColor: Colors[theme].primary }]}
          onPress={() => router.push('/story/create' as any)}
        >
          <Ionicons name="add" size={20} color="#FFF" />
        </TouchableOpacity>
      </View>

      {myStoriesData === undefined ? (
        <View style={styles.center}>
          <ActivityIndicator size="large" color={Colors[theme].primary} />
        </View>
      ) : stories.length === 0 ? (
        <View style={styles.emptyState}>
          <View style={[styles.emptyIcon, { backgroundColor: Colors[theme].surfaceElevated }]}>
            <Ionicons name="images-outline" size={52} color={Colors[theme].primary} />
          </View>
          <Typography variant="subheading" weight="semiBold" style={{ marginTop: 20, marginBottom: 8 }}>No Active Stories</Typography>
          <Typography variant="body" color="secondary" style={{ textAlign: 'center', paddingHorizontal: 40 }}>
            You haven't posted any stories yet. Share a moment!
          </Typography>
          <TouchableOpacity
            style={[styles.postBtn, { backgroundColor: Colors[theme].primary }]}
            onPress={() => router.push('/story/create' as any)}
          >
            <Ionicons name="add-circle-outline" size={20} color="#FFF" />
            <Typography variant="body" weight="semiBold" style={{ color: '#FFF', marginLeft: 8 }}>Post a Story</Typography>
          </TouchableOpacity>
        </View>
      ) : (
        <FlatList
          data={stories}
          keyExtractor={(s: any) => s._id}
          contentContainerStyle={{ padding: 16, gap: 16 }}
          renderItem={({ item: story }: any) => (
            <View style={[styles.storyCard, { backgroundColor: Colors[theme].surfaceElevated }]}>
              {/* Thumbnail and Info */}
              <View style={styles.thumbRow}>
                <TouchableOpacity 
                  style={{ flexDirection: 'row', flex: 1, alignItems: 'center' }} 
                  onPress={() => router.push('/story/view?authorIndex=0&isMine=true' as any)}
                  activeOpacity={0.7}
                >
                  {story.type === 'text' ? (
                    <View style={[styles.textThumb, { backgroundColor: story.backgroundColor || Colors[theme].primary }]}>
                      <Typography variant="small" style={{ color: '#FFF', fontWeight: '700' }} numberOfLines={2}>
                        {story.body}
                      </Typography>
                    </View>
                  ) : story.type === 'video' ? (
                    <VideoThumbnail uri={story.mediaUrl} style={styles.mediaThumb} />
                  ) : (
                    <Image source={{ uri: story.mediaUrl }} style={styles.mediaThumb} resizeMode="cover" />
                  )}

                  {/* Info beside thumb */}
                  <View style={styles.thumbInfo}>
                    <View style={[styles.typeBadge, { backgroundColor: Colors[theme].primary + '22' }]}>
                      <Ionicons
                        name={story.type === 'text' ? 'text' : story.type === 'image' ? 'image-outline' : 'videocam-outline'}
                        size={14}
                        color={Colors[theme].primary}
                      />
                      <Typography variant="caption" style={{ color: Colors[theme].primary, marginLeft: 4, textTransform: 'capitalize' }}>
                        {story.type}
                      </Typography>
                    </View>
                    <Typography variant="caption" color="secondary" style={{ marginTop: 6 }}>
                      {timeAgo(story._creationTime)}
                    </Typography>
                    <View style={[styles.expiryBadge, { backgroundColor: Colors[theme].background }]}>
                      <Ionicons name="time-outline" size={12} color={Colors[theme].textSecondary} />
                      <Typography variant="caption" color="secondary" style={{ marginLeft: 4 }}>
                        {timeLeft(story.expiresAt)}
                      </Typography>
                    </View>
                  </View>
                </TouchableOpacity>

                {/* Delete */}
                <TouchableOpacity
                  style={styles.deleteBtn}
                  onPress={() => handleDelete(story._id)}
                >
                  <Ionicons name="trash-outline" size={20} color="#EF4444" />
                </TouchableOpacity>
              </View>

              {/* Stats */}
              <View style={[styles.statsRow, { borderTopColor: Colors[theme].border }]}>
                <TouchableOpacity
                  style={styles.statBtn}
                  onPress={() => setSheet({ type: 'viewers', storyId: story._id })}
                  activeOpacity={0.7}
                >
                  <Ionicons name="eye-outline" size={18} color={Colors[theme].textSecondary} />
                  <Typography variant="small" color="secondary" style={{ marginLeft: 6 }}>
                    {story.viewerIds?.length ?? 0} {(story.viewerIds?.length ?? 0) === 1 ? 'view' : 'views'}
                  </Typography>
                  <Ionicons name="chevron-forward" size={14} color={Colors[theme].textSecondary} style={{ marginLeft: 4 }} />
                </TouchableOpacity>

                <View style={[styles.statDivider, { backgroundColor: Colors[theme].border }]} />

                <TouchableOpacity
                  style={styles.statBtn}
                  onPress={() => setSheet({ type: 'likers', storyId: story._id })}
                  activeOpacity={0.7}
                >
                  <Ionicons name="heart-outline" size={18} color="#EF4444" />
                  <Typography variant="small" color="secondary" style={{ marginLeft: 6 }}>
                    {story.likeCount ?? 0} {(story.likeCount ?? 0) === 1 ? 'like' : 'likes'}
                  </Typography>
                  <Ionicons name="chevron-forward" size={14} color={Colors[theme].textSecondary} style={{ marginLeft: 4 }} />
                </TouchableOpacity>
              </View>
            </View>
          )}
        />
      )}

      <UserListSheet sheet={sheet} onClose={() => setSheet(null)} theme={theme} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row', alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16, paddingBottom: 14,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(150,150,150,0.15)',
  },
  backBtn: { width: 40, height: 40, justifyContent: 'center', alignItems: 'flex-start' },
  addBtn: {
    width: 36, height: 36, borderRadius: 18,
    justifyContent: 'center', alignItems: 'center',
  },
  center: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  emptyState: { flex: 1, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 20 },
  emptyIcon: { width: 100, height: 100, borderRadius: 50, justifyContent: 'center', alignItems: 'center' },
  postBtn: {
    flexDirection: 'row', alignItems: 'center',
    marginTop: 24, paddingHorizontal: 24, paddingVertical: 14, borderRadius: 28,
  },
  storyCard: { borderRadius: 20, overflow: 'hidden' },
  thumbRow: { flexDirection: 'row', alignItems: 'center', padding: 12 },
  textThumb: {
    width: 80, height: 80, borderRadius: 12,
    justifyContent: 'center', alignItems: 'center', padding: 6,
  },
  mediaThumb: { width: 80, height: 80, borderRadius: 12 },
  thumbInfo: { flex: 1, marginLeft: 14 },
  typeBadge: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 8, paddingVertical: 4, borderRadius: 8, alignSelf: 'flex-start',
  },
  expiryBadge: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 8, paddingVertical: 4, borderRadius: 8, alignSelf: 'flex-start', marginTop: 8,
  },
  deleteBtn: { padding: 8 },
  statsRow: {
    flexDirection: 'row', borderTopWidth: StyleSheet.hairlineWidth,
  },
  statBtn: {
    flex: 1, flexDirection: 'row', alignItems: 'center',
    justifyContent: 'center', paddingVertical: 12,
  },
  statDivider: { width: StyleSheet.hairlineWidth },
  // Sheet
  modalBg: { flex: 1, backgroundColor: 'rgba(0,0,0,0.5)', justifyContent: 'flex-end' },
  sheetContent: { borderTopLeftRadius: 24, borderTopRightRadius: 24, paddingBottom: 40, maxHeight: '65%' },
  sheetHandle: { width: 40, height: 4, borderRadius: 2, backgroundColor: 'rgba(150,150,150,0.4)', alignSelf: 'center', marginTop: 12, marginBottom: 8 },
  sheetHeader: { flexDirection: 'row', alignItems: 'center', paddingHorizontal: 20, paddingVertical: 16 },
  emptySheet: { alignItems: 'center', padding: 40 },
  userRow: { flexDirection: 'row', alignItems: 'center', paddingHorizontal: 20, paddingVertical: 12 },
});
