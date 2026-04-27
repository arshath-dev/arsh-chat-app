import { View, StyleSheet, FlatList, ActivityIndicator, TouchableOpacity } from 'react-native';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { ChatListItem } from '@/components/chat/ChatListItem';
import { ConversationActionSheet } from '@/components/chat/ConversationActionSheet';
import { Ionicons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useQuery } from 'convex/react';
import { api } from '../convex/_generated/api';
import { useState } from 'react';

export default function ArchivedChatsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  
  const rawChats = useQuery(api.conversations.listArchived);
  const me = useQuery(api.users.me);
  
  const [selectedChat, setSelectedChat] = useState<any>(null);

  const formattedChats = (rawChats || []).filter(Boolean).map(c => {
    const chat = c!;
    const date = new Date(chat.updatedAt);
    const isToday = new Date().toDateString() === date.toDateString();
    const timestamp = isToday 
      ? date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) 
      : date.toLocaleDateString();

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
          renderItem={({ item }) => (
            <ChatListItem 
              item={item as any} 
              onLongPress={() => setSelectedChat(item)}
            />
          )}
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
      
      <ConversationActionSheet 
        item={selectedChat}
        onClose={() => setSelectedChat(null)}
        isArchiveView={true}
      />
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
