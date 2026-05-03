import {
  View, StyleSheet, FlatList, ActivityIndicator, TouchableOpacity,
  RefreshControl, Animated, ScrollView
} from 'react-native';
import { useState, useRef } from 'react';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { ChatListItem } from '@/components/chat/ChatListItem';
import { ConversationActionSheet } from '@/components/chat/ConversationActionSheet';
import { Ionicons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

export default function HomeScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();

  const rawChats = useQuery(api.conversations.list);
  const me = useQuery(api.users.me);
  const storiesStatus = useQuery(api.stories.getFriendsStoriesStatus) || {};
  const [refreshing, setRefreshing] = useState(false);
  const [selectedChat, setSelectedChat] = useState<any | null>(null);
  const [activeFilter, setActiveFilter] = useState<'All' | 'Unread' | 'Personal' | 'Groups'>('All');
  const scrollY = useRef(new Animated.Value(0)).current;

  const onRefresh = () => {
    setRefreshing(true);
    setTimeout(() => setRefreshing(false), 1000);
  };

  const formattedChats = (rawChats || []).filter(Boolean).map(c => {
    const chat = c!;
    const date = new Date(chat.updatedAt);
    const isToday = new Date().toDateString() === date.toDateString();
    const timestamp = isToday
      ? date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
      : date.toLocaleDateString();

    // Always a non-null string
    const name: string = chat.isGroup
      ? (chat.groupName || 'Group')
      : (chat.otherUser?.name || chat.otherUser?.email || 'Unknown');
    const avatarUrl = chat.isGroup ? chat.groupAvatar : (chat.otherUser?.avatarUrl ?? undefined);

    let lastMessageText = chat.isGroup ? 'Group created' : 'Started a conversation';
    if (chat.lastMessage) {
      if (chat.lastMessage.type === 'text') lastMessageText = chat.lastMessage.body || '';
      else if (chat.lastMessage.type === 'image') lastMessageText = '📷 Photo';
      else if (chat.lastMessage.type === 'audio') lastMessageText = '🎤 Voice message';
      else if (chat.lastMessage.type === 'video') lastMessageText = '🎥 Video';
      else if (chat.lastMessage.type === 'document') lastMessageText = '📄 Document';
    }

    return {
      id: chat.id,
      name,
      avatarUrl,
      lastMessage: lastMessageText,
      lastMessageStatus: chat.lastMessageStatus,
      timestamp,
      unreadCount: chat.unreadCount,
      isOnline: chat.isGroup ? false : (chat.otherUser?.isOnline || false),
      isGroup: chat.isGroup,
      isMuted: (me?.mutedConversations || []).includes(chat.id as any),
      otherUserId: chat.isGroup ? undefined : chat.otherUser?._id,
    };
  });

  const displayChats = formattedChats.filter(chat => {
    if (activeFilter === 'All') return true;
    if (activeFilter === 'Unread') return chat.unreadCount > 0;
    if (activeFilter === 'Personal') return !chat.isGroup;
    if (activeFilter === 'Groups') return chat.isGroup;
    return true;
  });

  const headerBg = scrollY.interpolate({
    inputRange: [0, 60],
    outputRange: ['transparent', Colors[theme].surface],
    extrapolate: 'clamp',
  });

  const greeting = (() => {
    const h = new Date().getHours();
    if (h < 12) return 'Good morning ☀️';
    if (h < 17) return 'Good afternoon 🌤️';
    return 'Good evening 🌙';
  })();

  const emptyContent = (() => {
    switch (activeFilter) {
      case 'Unread':
        return {
          emoji: '✨', title: 'All caught up!', subtitle: "You have no unread messages right now.",
          btnLabel: 'View all chats', icon: 'list', action: () => setActiveFilter('All')
        };
      case 'Personal':
        return {
          emoji: '👤', title: 'No personal chats', subtitle: "Start a conversation with a friend.",
          btnLabel: 'Find friends', icon: 'search', action: () => router.push('/(tabs)/discover' as any)
        };
      case 'Groups':
        return {
          emoji: '👥', title: 'No groups yet', subtitle: "Create a group to chat with multiple friends.",
          btnLabel: 'Create a group', icon: 'people', action: () => router.push('/group/create' as any)
        };
      default:
        return {
          emoji: '💬', title: 'No conversations yet', subtitle: "Head to Discover to find friends and start chatting! 🔥",
          btnLabel: 'Go to Discover', icon: 'compass', action: () => router.push('/(tabs)/discover' as any)
        };
    }
  })();

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Sticky animated header */}
      <Animated.View style={[styles.header, { paddingTop: insets.top + 12, backgroundColor: headerBg }]}>
        <View style={styles.headerTop}>
          <View>
            <Typography variant="caption" color="secondary" style={styles.greeting}>{greeting}</Typography>
            <Typography variant="heading" weight="semiBold" style={styles.title}>
              {me?.name ? `Hey, ${me.name.split(' ')[0]} 👋` : 'Chats'}
            </Typography>
          </View>
        </View>

        <View style={styles.filterContainer}>
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.filterScroll}>
            {['All', 'Unread', 'Personal', 'Groups'].map((filter) => (
              <TouchableOpacity
                key={filter}
                style={[
                  styles.filterChip,
                  { backgroundColor: activeFilter === filter ? Colors[theme].primary : Colors[theme].surfaceElevated }
                ]}
                onPress={() => setActiveFilter(filter as any)}
                activeOpacity={0.7}
              >
                <Typography 
                  variant="small" 
                  weight="semiBold" 
                  style={{ color: activeFilter === filter ? '#FFFFFF' : Colors[theme].textSecondary }}
                >
                  {filter}
                </Typography>
              </TouchableOpacity>
            ))}
          </ScrollView>
        </View>
      </Animated.View>

      {rawChats === undefined ? (
        <View style={styles.loadingBox}>
          <ActivityIndicator size="large" color={Colors[theme].primary} />
        </View>
      ) : (
        <Animated.FlatList
          data={displayChats}
          keyExtractor={item => item.id}
          renderItem={({ item }) => (
            <ChatListItem
              item={item as any}
              onLongPress={(it) => setSelectedChat(it)}
              storyStatus={item.otherUserId ? (storiesStatus as any)[item.otherUserId] : undefined}
            />
          )}
          contentContainerStyle={[styles.list, { paddingTop: insets.top + 130 }]}
          showsVerticalScrollIndicator={false}
          onScroll={Animated.event([{ nativeEvent: { contentOffset: { y: scrollY } } }], { useNativeDriver: false })}
          scrollEventThrottle={16}
          refreshControl={
            <RefreshControl
              refreshing={refreshing}
              onRefresh={onRefresh}
              colors={[Colors[theme].hype, Colors[theme].primary]}
              tintColor={Colors[theme].primary}
              progressViewOffset={insets.top + 80}
            />
          }
          ListHeaderComponent={
            me?.archivedConversations?.length ? (
              <TouchableOpacity
                style={[styles.archivedRow, { backgroundColor: Colors[theme].surfaceElevated }]}
                onPress={() => router.push('/archived')}
              >
                <View style={[styles.archiveIcon, { backgroundColor: Colors[theme].primary + '20' }]}>
                  <Ionicons name="archive-outline" size={18} color={Colors[theme].primary} />
                </View>
                <Typography variant="body" weight="semiBold" style={{ flex: 1 }}>
                  Archived Chats
                </Typography>
                <Typography variant="small" color="secondary">
                  {me.archivedConversations.length}
                </Typography>
                <Ionicons name="chevron-forward" size={16} color={Colors[theme].textSecondary} style={{ marginLeft: 6 }} />
              </TouchableOpacity>
            ) : null
          }
          ListEmptyComponent={
            <View style={styles.emptyState}>
              <View style={[styles.emptyIconWrap, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Typography style={styles.emptyEmoji}>{emptyContent.emoji}</Typography>
              </View>
              <Typography variant="heading" weight="semiBold" style={styles.emptyTitle}>
                {emptyContent.title}
              </Typography>
              <Typography variant="body" color="secondary" style={styles.emptySubtitle}>
                {emptyContent.subtitle}
              </Typography>
              <TouchableOpacity
                style={[styles.emptyBtn, { backgroundColor: Colors[theme].primary }]}
                onPress={emptyContent.action}
              >
                <Ionicons name={emptyContent.icon as any} size={16} color="#FFF" />
                <Typography variant="small" weight="semiBold" style={{ color: '#FFF', marginLeft: 6 }}>
                  {emptyContent.btnLabel}
                </Typography>
              </TouchableOpacity>
            </View>
          }
        />
      )}

      {/* Floating new group button */}
      <TouchableOpacity
        style={[styles.fab]}
        onPress={() => router.push('/group/create')}
        activeOpacity={0.85}
      >
        <LinearGradient
          colors={Colors[theme].gradient}
          start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }}
          style={styles.fabGradient}
        >
          <Ionicons name="people" size={22} color="#FFF" />
        </LinearGradient>
      </TouchableOpacity>

      {/* Long-press action sheet */}
      <ConversationActionSheet
        item={selectedChat}
        onClose={() => setSelectedChat(null)}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    position: 'absolute', top: 0, left: 0, right: 0, zIndex: 10,
    paddingBottom: 12,
  },
  headerTop: {
    flexDirection: 'row', alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 20,
    marginBottom: 8,
  },
  greeting: { marginBottom: 2, textTransform: 'uppercase', letterSpacing: 0.8, fontSize: 11 },
  title: { lineHeight: 30 },
  headerActions: { flexDirection: 'row', gap: 10 },
  iconBtn: {
    width: 36, height: 36, borderRadius: 18,
    justifyContent: 'center', alignItems: 'center', marginLeft: 12,
  },
  filterContainer: {
    paddingVertical: 8,
  },
  filterScroll: {
    paddingHorizontal: Spacing.lg,
    gap: 8,
  },
  filterChip: {
    paddingHorizontal: 16,
    paddingVertical: 6,
    borderRadius: 20,
    borderWidth: 0,
  },
  loadingBox: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  emptyBox: { flex: 1, justifyContent: 'center', alignItems: 'center', paddingTop: 100 },
  list: { paddingBottom: 100 },
  archivedRow: {
    flexDirection: 'row', alignItems: 'center', gap: 12,
    marginHorizontal: 16, marginBottom: 8,
    paddingHorizontal: 16, paddingVertical: 14,
    borderRadius: 16,
  },
  archiveIcon: { width: 36, height: 36, borderRadius: 18, justifyContent: 'center', alignItems: 'center' },
  emptyState: { flex: 1, alignItems: 'center', paddingTop: 80, paddingHorizontal: 40 },
  emptyIconWrap: {
    width: 100, height: 100, borderRadius: 50,
    justifyContent: 'center', alignItems: 'center', marginBottom: 20,
  },
  emptyEmoji: { fontSize: 48 },
  emptyTitle: { textAlign: 'center', marginBottom: 10 },
  emptySubtitle: { textAlign: 'center', lineHeight: 22, marginBottom: 24 },
  emptyBtn: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 24, paddingVertical: 12,
    borderRadius: 24,
  },
  fab: {
    position: 'absolute', bottom: 24, right: 20,
    borderRadius: 28,
    shadowColor: '#7C3AED',
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.4, shadowRadius: 12, elevation: 8,
  },
  fabGradient: {
    width: 56, height: 56, borderRadius: 28,
    justifyContent: 'center', alignItems: 'center',
  },
});
