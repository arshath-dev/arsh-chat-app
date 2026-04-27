import {
  View, StyleSheet, TouchableOpacity, Modal, Animated,
  TouchableWithoutFeedback, Pressable
} from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useRef } from 'react';
import * as Haptics from 'expo-haptics';

interface ChatItem {
  id: string;
  name: string;
  avatarUrl?: string;
  lastMessage: string;
  lastMessageStatus?: 'read' | 'delivered' | null;
  timestamp: string;
  unreadCount?: number;
  isOnline?: boolean;
  isGroup?: boolean;
  isMuted?: boolean;
  otherUserId?: string;
}

interface ChatListItemProps {
  item: ChatItem;
  onLongPress?: (item: ChatItem) => void;
  storyStatus?: { hasStories: boolean; hasUnseen: boolean };
}

export function ChatListItem({ item, onLongPress, storyStatus }: ChatListItemProps) {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const hasUnread = !!item.unreadCount && item.unreadCount > 0;
  const hasStory = !item.isGroup && storyStatus?.hasStories;
  const hasUnseenStory = hasStory && storyStatus?.hasUnseen;
  const scaleAnim = useRef(new Animated.Value(1)).current;

  const handlePressIn = () => {
    Animated.spring(scaleAnim, { toValue: 0.97, useNativeDriver: true, speed: 40 }).start();
  };

  const handlePressOut = () => {
    Animated.spring(scaleAnim, { toValue: 1, useNativeDriver: true, speed: 20 }).start();
  };

  const handleLongPress = () => {
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
    onLongPress?.(item);
  };

  return (
    <Animated.View style={[{ transform: [{ scale: scaleAnim }] }]}>
      <Pressable
        style={[
          styles.container,
          hasUnread && { backgroundColor: Colors[theme].surfaceElevated },
        ]}
        onPress={() => router.push(`/chat/${item.id}` as any)}
        onPressIn={handlePressIn}
        onPressOut={handlePressOut}
        onLongPress={handleLongPress}
        delayLongPress={350}
      >
        {/* Left unread accent bar */}
        {hasUnread && (
          <View style={[styles.unreadBar, { backgroundColor: Colors[theme].hype }]} />
        )}

        <View style={[styles.inner, !hasUnread && styles.innerPadded]}>
          {/* Avatar */}
          <View style={styles.avatarWrap}>
            {/* Story ring */}
            {hasStory && (
              <View style={[
                styles.storyRing,
                {
                  borderColor: hasUnseenStory ? Colors[theme].primary : Colors[theme].textSecondary + '60',
                  borderWidth: hasUnseenStory ? 2.5 : 1.5,
                }
              ]} />
            )}
            <Avatar uri={item.avatarUrl} name={item.name} size={54} isOnline={item.isOnline} />
            {item.isGroup && (
              <View style={[styles.groupBadge, { backgroundColor: Colors[theme].primary }]}>
                <Ionicons name="people" size={10} color="#FFF" />
              </View>
            )}
            {item.isMuted && (
              <View style={[styles.mutedBadge, { backgroundColor: Colors[theme].surfaceHigh }]}>
                <Ionicons name="volume-mute" size={9} color={Colors[theme].textSecondary} />
              </View>
            )}
          </View>

          {/* Content */}
          <View style={styles.content}>
            <View style={styles.topRow}>
              <Typography
                variant="body"
                weight="semiBold"
                numberOfLines={1}
                style={[styles.name, hasUnread && { color: Colors[theme].text }]}
              >
                {item.name}
              </Typography>
              <Typography
                variant="caption"
                style={{
                  color: hasUnread ? Colors[theme].hype : Colors[theme].textSecondary,
                  fontFamily: hasUnread ? 'Inter_600SemiBold' : 'Inter_400Regular',
                }}
              >
                {item.timestamp}
              </Typography>
            </View>

            <View style={styles.bottomRow}>
              {/* Tick status */}
              {item.lastMessageStatus && (
                <Ionicons
                  name={item.lastMessageStatus === 'read' ? 'checkmark-done' : 'checkmark'}
                  size={14}
                  color={item.lastMessageStatus === 'read' ? Colors[theme].primary : Colors[theme].textMuted}
                  style={{ marginRight: 4 }}
                />
              )}
              {item.isMuted && (
                <Ionicons name="volume-mute-outline" size={12} color={Colors[theme].textSecondary} style={{ marginRight: 4 }} />
              )}
              <Typography
                variant="small"
                numberOfLines={1}
                style={[
                  styles.preview,
                  hasUnread
                    ? { color: Colors[theme].text, fontFamily: 'Inter_600SemiBold' }
                    : { color: Colors[theme].textSecondary },
                ]}
              >
                {item.lastMessage}
              </Typography>

              {hasUnread && (
                <View style={[styles.badge, { backgroundColor: Colors[theme].hype }]}>
                  <Typography variant="caption" weight="semiBold" style={{ color: '#FFF', fontSize: 11 }}>
                    {item.unreadCount! > 99 ? '99+' : item.unreadCount}
                  </Typography>
                </View>
              )}
            </View>
          </View>
        </View>
      </Pressable>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    alignItems: 'stretch',
    marginHorizontal: 12,
    marginVertical: 3,
    borderRadius: Radius.lg,
    overflow: 'hidden',
  },
  unreadBar: { width: 4, borderRadius: 2, marginVertical: 8, marginLeft: 4 },
  inner: {
    flex: 1, flexDirection: 'row', alignItems: 'center',
    paddingVertical: 12, paddingHorizontal: 12,
  },
  innerPadded: { paddingHorizontal: 16 },
  avatarWrap: { position: 'relative', marginRight: 14, width: 62, height: 62, justifyContent: 'center', alignItems: 'center' },
  storyRing: {
    position: 'absolute',
    width: 62, height: 62, borderRadius: 31,
    borderWidth: 2.5,
  },
  groupBadge: {
    position: 'absolute', bottom: 0, right: 0,
    width: 18, height: 18, borderRadius: 9,
    justifyContent: 'center', alignItems: 'center',
    borderWidth: 1.5, borderColor: 'white',
  },
  mutedBadge: {
    position: 'absolute', top: 0, right: 0,
    width: 16, height: 16, borderRadius: 8,
    justifyContent: 'center', alignItems: 'center',
    borderWidth: 1, borderColor: 'white',
  },
  content: { flex: 1 },
  topRow: {
    flexDirection: 'row', justifyContent: 'space-between',
    alignItems: 'center', marginBottom: 4,
  },
  name: { flex: 1, marginRight: 8 },
  bottomRow: { flexDirection: 'row', alignItems: 'center' },
  preview: { flex: 1, marginRight: 8 },
  badge: {
    minWidth: 22, height: 22, borderRadius: 11,
    justifyContent: 'center', alignItems: 'center', paddingHorizontal: 6,
  },
});
