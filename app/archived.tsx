import { View, StyleSheet, FlatList, ActivityIndicator, TouchableOpacity } from 'react-native';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { ChatListItem } from '@/components/chat/ChatListItem';
import { Ionicons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useQuery } from 'convex/react';
import { api } from '../convex/_generated/api';

export default function ArchivedChatsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  
  const rawChats = useQuery(api.conversations.listArchived);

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
      <View style={[styles.header, { backgroundColor: Colors[theme].background }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={28} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="title" weight="semiBold" style={styles.title}>Archived</Typography>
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
          ListHeaderComponent={
            <Typography variant="body" color="secondary" style={styles.archiveNotice}>
              These chats will remain archived even when new messages are received.
            </Typography>
          }
          ListEmptyComponent={
            <View style={styles.emptyBox}>
              <View style={[styles.emptyIcon, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Ionicons name="archive-outline" size={48} color={Colors[theme].primary} />
              </View>
              <Typography variant="subheading" weight="semiBold" style={{ marginTop: 16 }}>
                No archived chats
              </Typography>
            </View>
          }
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingTop: 60,
    paddingBottom: 12,
  },
  backButton: {
    padding: 4,
  },
  title: {
    marginLeft: 8,
  },
  loadingBox: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  list: {
    paddingBottom: 40,
  },
  archiveNotice: {
    textAlign: 'center',
    paddingVertical: 16,
    paddingHorizontal: 24,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(150,150,150,0.1)',
    marginBottom: 8,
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
});
