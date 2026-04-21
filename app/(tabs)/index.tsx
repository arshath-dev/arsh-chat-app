import { View, StyleSheet, FlatList, ActivityIndicator, TouchableOpacity, Animated, RefreshControl } from 'react-native';
import { useState } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { ChatListItem } from '@/components/chat/ChatListItem';
import { Ionicons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';

export default function HomeScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  
  const rawChats = useQuery(api.conversations.list);
  const [refreshing, setRefreshing] = useState(false);

  const onRefresh = () => {
    setRefreshing(true);
    // Since Convex streams data instantly, there's no native 'refetch' 
    // needed, but we simulate a 1-second delay for user feedback.
    setTimeout(() => {
      setRefreshing(false);
    }, 1000);
  };

  const formattedChats = (rawChats || []).map(c => {
    const date = new Date(c.updatedAt);
    const isToday = new Date().toDateString() === date.toDateString();
    const timestamp = isToday 
      ? date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) 
      : date.toLocaleDateString();

    const name = c.otherUser?.name || c.otherUser?.email || 'Unknown';
    let lastMessageText = 'Started a conversation';
    if (c.lastMessage) {
      if (c.lastMessage.type === 'text') lastMessageText = c.lastMessage.body || '';
      else if (c.lastMessage.type === 'image') lastMessageText = '📷 Photo';
      else if (c.lastMessage.type === 'audio') lastMessageText = '🎤 Voice Message';
      else if (c.lastMessage.type === 'video') lastMessageText = '🎥 Video';
      else if (c.lastMessage.type === 'document') lastMessageText = '📄 Document';
    }

    return {
      id: c.id,
      name,
      avatarUrl: c.otherUser?.avatarUrl,
      lastMessage: lastMessageText,
      lastMessageStatus: c.lastMessageStatus,
      timestamp,
      unreadCount: c.unreadCount,
      isOnline: c.otherUser?.isOnline || false,
    };
  });

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Premium header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].background }]}>
        <View>
          <Typography variant="title" weight="semiBold">Chats</Typography>
        </View>
        <View style={styles.headerActions}>
          <TouchableOpacity style={[styles.headerBtn, { backgroundColor: Colors[theme].inputBg }]} onPress={() => router.push('/search')}>
            <Ionicons name="search" size={20} color={Colors[theme].text} />
          </TouchableOpacity>
        </View>
      </View>

      {rawChats === undefined ? (
        <View style={styles.loadingBox}>
          <ActivityIndicator size="large" color={Colors[theme].primary} />
        </View>
      ) : (
        <FlatList
          data={formattedChats}
          keyExtractor={item => item.id}
          renderItem={({ item }) => <ChatListItem item={item as any} />}
          contentContainerStyle={styles.list}
          showsVerticalScrollIndicator={false}
          refreshControl={
            <RefreshControl
              refreshing={refreshing}
              onRefresh={onRefresh}
              colors={[Colors[theme].primary]}
              tintColor={Colors[theme].primary}
            />
          }
          ListEmptyComponent={
            <View style={styles.emptyBox}>
              <View style={[styles.emptyIcon, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Ionicons name="chatbubble-ellipses-outline" size={48} color={Colors[theme].primary} />
              </View>
              <Typography variant="subheading" weight="semiBold" style={{ marginTop: 16 }}>
                No conversations yet
              </Typography>
              <Typography variant="body" color="secondary" style={{ marginTop: 8, textAlign: 'center' }}>
                Tap the button below to start chatting
              </Typography>
            </View>
          }
        />
      )}

      {/* Gradient FAB */}
      <TouchableOpacity
        style={styles.fab}
        onPress={() => router.push('/contacts')}
        activeOpacity={0.85}
      >
        <LinearGradient
          colors={Colors[theme].gradient}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
          style={styles.fabGradient}
        >
          <Ionicons name="chatbubble-ellipses" size={26} color="#FFF" />
        </LinearGradient>
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingTop: 60,
    paddingBottom: 12,
  },
  headerActions: {
    flexDirection: 'row',
    gap: 8,
  },
  headerBtn: {
    width: 40,
    height: 40,
    borderRadius: 20,
    justifyContent: 'center',
    alignItems: 'center',
  },
  loadingBox: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  list: {
    paddingBottom: 100,
  },
  emptyBox: {
    alignItems: 'center',
    marginTop: 80,
    paddingHorizontal: 40,
  },
  emptyIcon: {
    width: 96,
    height: 96,
    borderRadius: 48,
    justifyContent: 'center',
    alignItems: 'center',
  },
  fab: {
    position: 'absolute',
    bottom: 28,
    right: 24,
    shadowColor: '#7C3AED',
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.35,
    shadowRadius: 12,
    elevation: 8,
  },
  fabGradient: {
    width: 60,
    height: 60,
    borderRadius: 20,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
