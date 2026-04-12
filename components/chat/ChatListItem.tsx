import { View, StyleSheet, TouchableOpacity } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';

interface ChatItem {
  id: string;
  name: string;
  avatarUrl?: string;
  lastMessage: string;
  lastMessageStatus?: 'read' | 'delivered' | null;
  timestamp: string;
  unreadCount?: number;
  isOnline?: boolean;
}

export function ChatListItem({ item }: { item: ChatItem }) {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const hasUnread = !!item.unreadCount && item.unreadCount > 0;

  return (
    <TouchableOpacity
      style={[styles.container, { backgroundColor: hasUnread ? Colors[theme].surfaceElevated : 'transparent' }]}
      onPress={() => router.push(`/chat/${item.id}` as any)}
      activeOpacity={0.7}
    >
      <Avatar uri={item.avatarUrl} name={item.name} size={52} isOnline={item.isOnline} />

      <View style={styles.contentContainer}>
        <View style={styles.header}>
          <Typography variant="body" weight="semiBold" numberOfLines={1} style={styles.name}>
            {item.name}
          </Typography>
          <Typography
            variant="caption"
            style={{ color: hasUnread ? Colors[theme].primary : Colors[theme].textSecondary }}
          >
            {item.timestamp}
          </Typography>
        </View>

        <View style={styles.messageFooter}>
          {item.lastMessageStatus && (
            <Typography 
              variant="small" 
              weight="semiBold" 
              style={{ marginRight: 6, color: item.lastMessageStatus === 'read' ? Colors[theme].primary : Colors[theme].textSecondary }}
            >
              {item.lastMessageStatus === 'read' ? 'Seen' : item.lastMessageStatus === 'delivered' ? 'Delivered' : 'Sent'}
            </Typography>
          )}
          <Typography
            variant="small"
            color="secondary"
            style={[
              styles.messagePreview,
              hasUnread && { color: Colors[theme].text, fontFamily: 'Inter_600SemiBold' },
            ]}
            numberOfLines={1}
          >
            {item.lastMessage}
          </Typography>
          {hasUnread && (
            <View style={[styles.badge, { backgroundColor: Colors[theme].primary }]}>
              <Typography variant="caption" weight="semiBold" color="white">
                {item.unreadCount! > 99 ? '99+' : item.unreadCount}
              </Typography>
            </View>
          )}
        </View>
      </View>
    </TouchableOpacity>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    paddingVertical: 14,
    paddingHorizontal: 20,
    alignItems: 'center',
  },
  contentContainer: {
    flex: 1,
    marginLeft: 14,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    marginBottom: 4,
    alignItems: 'center',
  },
  name: {
    flex: 1,
    marginRight: 8,
  },
  messageFooter: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  messagePreview: {
    flex: 1,
    marginRight: 12,
  },
  badge: {
    minWidth: 22,
    height: 22,
    borderRadius: 11,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 6,
  },
});
