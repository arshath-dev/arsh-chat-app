import { View, StyleSheet, FlatList, KeyboardAvoidingView, Platform, TouchableOpacity, ActivityIndicator, ImageBackground } from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { ChatBubble } from '@/components/chat/ChatBubble';
import { MessageInput } from '@/components/chat/MessageInput';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useEffect, useRef } from 'react';

export default function ChatScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams();
  const theme = useColorScheme() ?? 'light';
  const listRef = useRef<FlatList>(null);

  const convo = useQuery(api.conversations.get, { conversationId: id as any });
  const messages = useQuery(api.messages.list, { conversationId: id as any });
  
  const sendMessage = useMutation(api.messages.send);
  const setTyping = useMutation(api.conversations.setTyping);
  const markRead = useMutation(api.messages.markRead);
  const generateUploadUrl = useMutation(api.messages.generateUploadUrl);

  useEffect(() => {
    if (messages) {
      markRead({ conversationId: id as any }).catch(console.error);
    }
  }, [messages?.length]);

  const handleSendText = async (text: string) => {
    await sendMessage({
      conversationId: id as any,
      type: 'text',
      body: text,
    });
  };

  const handleSendMedia = async (uri: string, type: 'image' | 'video' | 'document', name?: string) => {
    try {
      const uploadUrl = await generateUploadUrl();
      const response = await fetch(uri);
      const blob = await response.blob();
      
      const mime = blob.type || (type === 'video' ? 'video/mp4' : 'application/octet-stream');
      
      const result = await fetch(uploadUrl, {
        method: "POST",
        headers: { "Content-Type": mime },
        body: blob,
      });
      const { storageId } = await result.json();

      await sendMessage({
        conversationId: id as any,
        type: type,
        body: name,
        mediaId: storageId,
      });
    } catch (e) {
      console.error(e);
    }
  };

  const handleSendAudio = async (uri: string) => {
    try {
      const uploadUrl = await generateUploadUrl();
      const response = await fetch(uri);
      const blob = await response.blob();
      
      const mime = blob.type || 'audio/m4a';

      const result = await fetch(uploadUrl, {
        method: "POST",
        headers: { "Content-Type": mime },
        body: blob,
      });
      const { storageId } = await result.json();

      await sendMessage({
        conversationId: id as any,
        type: 'audio',
        mediaId: storageId,
      });
    } catch (e) {
      console.error(e);
    }
  };

  const handleTyping = (isTyping: boolean) => {
    setTyping({ conversationId: id as any, isTyping }).catch(console.error);
  };

  const renderHeader = () => {
    if (!convo) return <View style={styles.header} />;
    const userName = convo.otherUser?.name || convo.otherUser?.email || "Unknown";
    
    return (
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <TouchableOpacity 
          style={styles.userInfo} 
          activeOpacity={0.7}
          onPress={() => router.push(`/user/${convo.otherUser?._id}` as any)}
        >
          <Avatar uri={convo.otherUser?.avatarUrl} name={userName} size={40} isOnline={convo.otherUser?.isOnline} />
          <View style={styles.headerInfo}>
            <Typography variant="body" weight="semiBold" numberOfLines={1}>{userName}</Typography>
            {convo.isTyping ? (
              <Typography variant="caption" color="accent">typing...</Typography>
            ) : (
              <Typography variant="caption" color="secondary">
                {convo.otherUser?.isOnline ? '● Online' : 'Offline'}
              </Typography>
            )}
          </View>
        </TouchableOpacity>
      </View>
    );
  };

  return (
    <KeyboardAvoidingView 
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      keyboardVerticalOffset={Platform.OS === 'ios' ? 60 : 0}
    >
      {renderHeader()}

      <ImageBackground 
        source={{ uri: 'https://user-images.githubusercontent.com/15075759/28719144-86dc0f70-73b1-11e7-911d-60d70fcded21.png' }} 
        style={styles.bgExpanded}
        imageStyle={{ opacity: theme === 'dark' ? 0.05 : 0.4 }}
      >
        {messages === undefined ? (
          <View style={styles.loadingBox}>
            <ActivityIndicator size="large" color={Colors[theme].primary} />
          </View>
        ) : (
          <FlatList
            ref={listRef}
            data={messages}
            keyExtractor={item => item._id}
            renderItem={({ item }) => {
              const date = new Date(item._creationTime);
              return (
                <ChatBubble
                  message={item.body || ''}
                  mediaUrl={item.mediaUrl}
                  type={item.type as any}
                  timestamp={date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                  isSender={item.isMe as any}
                  status={item.isRead ? 'read' : 'delivered'}
                />
              );
            }}
            contentContainerStyle={styles.list}
            showsVerticalScrollIndicator={false}
            onContentSizeChange={() => listRef.current?.scrollToEnd({ animated: true })}
            onLayout={() => listRef.current?.scrollToEnd({ animated: true })}
          />
        )}
      </ImageBackground>

      <MessageInput 
        onSendText={handleSendText}
        onSendMedia={handleSendMedia}
        onSendAudio={handleSendAudio}
        onTyping={handleTyping}
        disabled={convo === undefined}
      />
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 8,
    paddingTop: 56,
    paddingBottom: 12,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.06,
    shadowRadius: 8,
    elevation: 4,
    zIndex: 10,
  },
  backButton: {
    padding: 8,
  },
  userInfo: {
    flexDirection: 'row',
    alignItems: 'center',
    flex: 1,
  },
  headerInfo: {
    flex: 1,
    marginLeft: 12,
  },
  loadingBox: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  list: {
    paddingVertical: 16,
    paddingHorizontal: 4,
  },
  bgExpanded: {
    flex: 1,
  },
});
