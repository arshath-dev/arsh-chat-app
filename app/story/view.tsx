import {
  View, StyleSheet, TouchableOpacity, Dimensions,
  Image, Animated, Text, ActivityIndicator,
} from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useState, useEffect, useRef, useCallback } from 'react';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useVideoPlayer, VideoView } from 'expo-video';

// ─── StoryVideo — isolated component so useVideoPlayer is called unconditionally
function StoryVideo({ uri, onEnd, progressAnim }: { uri: string; onEnd: () => void; progressAnim: Animated.Value }) {
  const player = useVideoPlayer(uri, (p) => {
    p.loop = false;
    p.play();
  });
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    progressAnim.setValue(0);

    const interval = setInterval(() => {
      if (player.duration > 0) {
        progressAnim.setValue(player.currentTime / player.duration);
      }
      
      // Update loading state
      if (player.status === 'readyToPlay') {
        setIsLoading(false);
      } else if (player.status === 'loading') {
        setIsLoading(true);
      }

      // Safety catch: end if stuck at the very end
      if (player.duration > 0 && player.currentTime >= player.duration - 0.1) {
        onEnd();
      }
    }, 50);

    const sub = player.addListener('statusChange', (event: any) => {
      if (event.status === 'error') {
        console.warn('StoryVideo error details:', event.error || 'Unknown format or unplayable media');
        onEnd(); // skip broken video
      }
    });

    const playingSub = player.addListener('playingChange', (event) => {
      if (!event.isPlaying && player.duration > 0 && player.currentTime >= player.duration - 0.5) {
        onEnd();
      }
    });
    
    return () => {
      clearInterval(interval);
      sub.remove();
      playingSub.remove();
    };
  }, [player, progressAnim, onEnd]);

  return (
    <View style={styles.storyBg}>
      <VideoView
        player={player}
        style={StyleSheet.absoluteFillObject}
        contentFit="contain"
        nativeControls={false}
      />
      {isLoading && (
        <View style={[StyleSheet.absoluteFillObject, { justifyContent: 'center', alignItems: 'center' }]}>
          <ActivityIndicator size="large" color="#FFF" />
        </View>
      )}
    </View>
  );
}

const { width: W, height: H } = Dimensions.get('window');
const STORY_DURATION = 5000; // 5 seconds per story

function timeAgo(ms: number) {
  const diff = Date.now() - ms;
  const mins = Math.floor(diff / 60000);
  if (mins < 1) return 'just now';
  if (mins < 60) return `${mins}m ago`;
  const hrs = Math.floor(mins / 60);
  return `${hrs}h ago`;
}

export default function StoryViewScreen() {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const theme = useColorScheme() ?? 'light';
  const params = useLocalSearchParams<{ authorIndex: string; isMine: string }>();

  const authorIndex = parseInt(params.authorIndex || '0', 10);
  const isMine = params.isMine === 'true';

  const friendsStories = useQuery(api.stories.getFriendsStories);
  const myStoriesData = useQuery(api.stories.getMyStories);
  const markSeen = useMutation(api.stories.markSeen);
  const toggleLike = useMutation(api.stories.toggleLike);
  const deleteStory = useMutation(api.stories.deleteStory);

  const [groupIndex, setGroupIndex] = useState(authorIndex);
  const [storyIndex, setStoryIndex] = useState(0);
  const progressAnim = useRef(new Animated.Value(0)).current;
  const progressTimer = useRef<any>(null);

  // Build groups list: my story (if exists) + friends
  const groups = (() => {
    const list: any[] = [];
    if (isMine && myStoriesData?.stories?.length) {
      list.push({ author: myStoriesData.author, stories: myStoriesData.stories, isMine: true });
    }
    if (friendsStories) list.push(...friendsStories.map((g: any) => ({ ...g, isMine: false })));
    return list;
  })();

  const currentGroup = groups[groupIndex];
  const currentStory = currentGroup?.stories?.[storyIndex];

  // Start progress bar
  const startProgress = () => {
    progressAnim.setValue(0);
    if (progressTimer.current) progressTimer.current.stop();
    progressTimer.current = Animated.timing(progressAnim, {
      toValue: 1,
      duration: STORY_DURATION,
      useNativeDriver: false,
    });
    progressTimer.current.start(({ finished }: { finished: boolean }) => {
      if (finished) advance();
    });
  };

  const advance = () => {
    if (!currentGroup) return;
    if (storyIndex < currentGroup.stories.length - 1) {
      setStoryIndex(i => i + 1);
    } else if (groupIndex < groups.length - 1) {
      setGroupIndex(g => g + 1);
      setStoryIndex(0);
    } else {
      router.back();
    }
  };

  const goBack = () => {
    if (storyIndex > 0) {
      setStoryIndex(i => i - 1);
    } else if (groupIndex > 0) {
      setGroupIndex(g => g - 1);
      setStoryIndex(0);
    }
  };

  useEffect(() => {
    if (!currentStory) return;
    
    if (currentStory.type !== 'video') {
      startProgress();
    } else {
      progressAnim.setValue(0);
      if (progressTimer.current) progressTimer.current.stop();
    }
    
    // Mark as seen
    markSeen({ storyId: currentStory._id }).catch(() => {});
    return () => {
      if (progressTimer.current) progressTimer.current.stop();
    };
  }, [groupIndex, storyIndex, currentStory?._id]);

  const handleLike = async () => {
    if (!currentStory) return;
    try {
      await toggleLike({ storyId: currentStory._id });
    } catch (e: any) {
      Alert.alert('Error', e.message);
    }
  };

  const handleDelete = () => {
    if (!currentStory) return;
    Alert.alert('Delete Story', 'Are you sure you want to delete this story?', [
      { text: 'Cancel', style: 'cancel' },
      {
        text: 'Delete', style: 'destructive',
        onPress: async () => {
          await deleteStory({ storyId: currentStory._id });
          advance();
        }
      }
    ]);
  };

  if (!currentGroup || !currentStory) {
    return (
      <View style={[styles.container, { backgroundColor: '#000' }]}>
        <TouchableOpacity style={[styles.closeBtn, { top: insets.top + 8 }]} onPress={() => router.back()}>
          <Ionicons name="close" size={28} color="#FFF" />
        </TouchableOpacity>
      </View>
    );
  }

  return (
    <View style={[styles.container, { backgroundColor: '#000' }]}>
      {/* Story Content */}
      {currentStory.type === 'text' ? (
        <View style={[styles.storyBg, { backgroundColor: currentStory.backgroundColor || '#7C3AED' }]}>
          <Text style={styles.storyText}>{currentStory.body}</Text>
        </View>
      ) : currentStory.type === 'video' ? (
        <StoryVideo key={currentStory._id} uri={currentStory.mediaUrl} onEnd={advance} progressAnim={progressAnim} />
      ) : (
        <Image
          source={{ uri: currentStory.mediaUrl }}
          style={styles.storyBg}
          resizeMode="contain"
        />
      )}

      {/* Gradient overlay top */}
      <View style={styles.topGradient} />

      {/* Progress bars */}
      <View style={[styles.progressContainer, { top: insets.top + 8 }]}>
        {currentGroup.stories.map((_: any, i: number) => (
          <View key={i} style={styles.progressTrack}>
            <Animated.View
              style={[
                styles.progressFill,
                {
                  width: i < storyIndex
                    ? '100%'
                    : i === storyIndex
                      ? progressAnim.interpolate({ inputRange: [0, 1], outputRange: ['0%', '100%'] })
                      : '0%',
                }
              ]}
            />
          </View>
        ))}
      </View>

      {/* Header info */}
      <View style={[styles.storyHeader, { top: insets.top + 24 }]}>
        <Avatar uri={currentGroup.author?.avatarUrl} name={currentGroup.author?.name || 'User'} size={36} />
        <View style={{ marginLeft: 10 }}>
          <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>
            {currentGroup.author?.name || 'User'}
          </Typography>
          <Typography variant="caption" style={{ color: 'rgba(255,255,255,0.7)' }}>
            {timeAgo(currentStory._creationTime)}
          </Typography>
        </View>
        <TouchableOpacity style={styles.closeBtn2} onPress={() => router.back()}>
          <Ionicons name="close" size={26} color="#FFF" />
        </TouchableOpacity>
      </View>

      {/* Tap areas */}
      <View style={styles.tapAreas}>
        <TouchableOpacity style={styles.tapLeft} onPress={goBack} activeOpacity={1} />
        <TouchableOpacity style={styles.tapRight} onPress={advance} activeOpacity={1} />
      </View>

      {/* Bottom bar */}
      <View style={[styles.bottomBar, { paddingBottom: insets.bottom + 16 }]}>
        {/* Like button */}
        <TouchableOpacity style={styles.likeBtn} onPress={handleLike} activeOpacity={0.8}>
          <Ionicons
            name={currentStory.isLiked ? 'heart' : 'heart-outline'}
            size={28}
            color={currentStory.isLiked ? '#EF4444' : '#FFF'}
          />
          {currentStory.likeCount > 0 && (
            <Typography variant="caption" style={{ color: '#FFF', marginLeft: 6 }}>
              {currentStory.likeCount}
            </Typography>
          )}
        </TouchableOpacity>

        {/* Delete (own stories only) */}
        {currentGroup.isMine && (
          <TouchableOpacity style={styles.deleteBtn} onPress={handleDelete} activeOpacity={0.8}>
            <Ionicons name="trash-outline" size={24} color="rgba(255,255,255,0.7)" />
          </TouchableOpacity>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  storyBg: { ...StyleSheet.absoluteFillObject },
  storyText: {
    color: '#FFF', fontSize: 28, fontWeight: '700',
    textAlign: 'center', padding: 32,
    position: 'absolute', top: 0, left: 0, right: 0, bottom: 0,
    textAlignVertical: 'center',
  },
  topGradient: {
    ...StyleSheet.absoluteFillObject,
    bottom: undefined,
    height: 160,
    backgroundColor: 'transparent',
    // Simulate a gradient with a semi-transparent black
    // Real gradient would need expo-linear-gradient
  },
  progressContainer: {
    position: 'absolute', left: 12, right: 12,
    flexDirection: 'row', gap: 4,
  },
  progressTrack: {
    flex: 1, height: 3, backgroundColor: 'rgba(255,255,255,0.4)',
    borderRadius: 2, overflow: 'hidden',
  },
  progressFill: {
    height: '100%', backgroundColor: '#FFF', borderRadius: 2,
  },
  storyHeader: {
    position: 'absolute', left: 16, right: 16,
    flexDirection: 'row', alignItems: 'center',
  },
  closeBtn: {
    position: 'absolute', right: 16,
    width: 40, height: 40, borderRadius: 20,
    backgroundColor: 'rgba(0,0,0,0.4)',
    justifyContent: 'center', alignItems: 'center',
  },
  closeBtn2: {
    marginLeft: 'auto',
    width: 40, height: 40, borderRadius: 20,
    backgroundColor: 'rgba(0,0,0,0.3)',
    justifyContent: 'center', alignItems: 'center',
  },
  tapAreas: {
    ...StyleSheet.absoluteFillObject,
    flexDirection: 'row',
    top: 100,
    bottom: 120,
  },
  tapLeft: { flex: 1 },
  tapRight: { flex: 2 },
  bottomBar: {
    position: 'absolute', bottom: 0, left: 0, right: 0,
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 20, paddingTop: 16,
    backgroundColor: 'rgba(0,0,0,0.3)',
  },
  likeBtn: {
    flexDirection: 'row', alignItems: 'center',
    paddingVertical: 8, paddingHorizontal: 12,
    backgroundColor: 'rgba(0,0,0,0.4)', borderRadius: 20,
  },
  deleteBtn: {
    marginLeft: 'auto',
    width: 44, height: 44, borderRadius: 22,
    backgroundColor: 'rgba(0,0,0,0.4)',
    justifyContent: 'center', alignItems: 'center',
  },
});
