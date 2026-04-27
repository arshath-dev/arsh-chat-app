import { View, StyleSheet, FlatList, KeyboardAvoidingView, Platform, TouchableOpacity, ActivityIndicator, ImageBackground, Modal, SafeAreaView, Dimensions, Image, ScrollView } from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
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
import { useEffect, useRef, useState } from 'react';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Video, ResizeMode } from 'expo-av';
import { Paths } from 'expo-file-system';
import { downloadAsync } from 'expo-file-system/legacy';

const { width: SCREEN_WIDTH, height: SCREEN_HEIGHT } = Dimensions.get('window');

export default function ChatScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams();
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();
  const listRef = useRef<FlatList>(null);

  const me = useQuery(api.users.me);
  const convo = useQuery(api.conversations.get, { conversationId: id as any });
  const messages = useQuery(api.messages.list, { conversationId: id as any });
  const allConversations = useQuery(api.conversations.list);
  
  // Connection gate for 1-on-1 chats
  const otherUserId = !convo?.isGroup ? convo?.otherUser?._id : undefined;
  const connectionStatus = useQuery(
    api.connections.getStatus,
    otherUserId ? { targetId: otherUserId as any } : 'skip'
  );
  const hypeStatus = useQuery(
    api.hypes.getHypeStatus,
    otherUserId ? { targetId: otherUserId as any } : 'skip'
  );
  const sendRequest = useMutation(api.connections.sendRequest);
  
  const sendMessage = useMutation(api.messages.send);
  const setTyping = useMutation(api.conversations.setTyping);
  const markRead = useMutation(api.messages.markRead);
  const generateUploadUrl = useMutation(api.messages.generateUploadUrl);
  const executeDelete = useMutation(api.messages.deleteMessage);
  const executeForward = useMutation(api.messages.forwardMessage);

  const [forwardingMsgId, setForwardingMsgId] = useState<string | null>(null);
  const [optionsMsgId, setOptionsMsgId] = useState<string | null>(null);
  const [activeMediaIndex, setActiveMediaIndex] = useState<number | null>(null);
  const [isSavingGallery, setIsSavingGallery] = useState(false);
  const [isForwarding, setIsForwarding] = useState(false);

  const mediaMessages = messages?.filter(m => m.type === 'image' || m.type === 'video' && !m.isDeleted) || [];
  const optionsMsg = messages?.find(m => m._id === optionsMsgId);

  const isBlocked = convo?.isGroup ? false : ((me?.blockedUsers || []).includes(convo?.otherUser?._id as any) || 
                    (convo?.otherUser?.blockedUsers || []).includes(me?._id as any));

  // Can chat if: group, OR friends, OR mutual hype
  const canChat = convo?.isGroup
    ? true
    : connectionStatus === 'friends'
    ? true
    : (hypeStatus?.iHypedThem && hypeStatus?.theyHypedMe)
    ? true
    : false;

  useEffect(() => {
    if (messages) {
      markRead({ conversationId: id as any }).catch(console.error);
    }
  }, [messages?.length]);

  const handleSendText = async (text: string) => {
    try {
      await sendMessage({
        conversationId: id as any,
        type: 'text',
        body: text,
      });
    } catch (e: any) {
      if (e.message?.includes('Message blocked')) {
        Alert.alert("Blocked", "You cannot send messages to this user because of a block.");
      }
    }
  };

  const handleSendCode = async (code: string) => {
    try {
      await sendMessage({
        conversationId: id as any,
        type: 'code',
        body: code,
      });
    } catch (e: any) {
      if (e.message?.includes('Message blocked')) {
        Alert.alert("Blocked", "You cannot send messages to this user because of a block.");
      }
    }
  };

  const handleSendMedia = async (uri: string, type: 'image' | 'video' | 'document', name?: string) => {
    try {
      const uploadUrl = await generateUploadUrl();
      const response = await fetch(uri);
      const blob = await response.blob();
      const mime = blob.type || (type === 'video' ? 'video/mp4' : 'application/octet-stream');
      
      const result = await fetch(uploadUrl, { method: "POST", headers: { "Content-Type": mime }, body: blob });
      const { storageId } = await result.json();

      try {
        await sendMessage({ conversationId: id as any, type, body: name, mediaId: storageId });
      } catch (err: any) {
        if (err.message?.includes('Message blocked')) {
          Alert.alert("Blocked", "You cannot send messages to this user because of a block.");
        }
      }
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

      const result = await fetch(uploadUrl, { method: "POST", headers: { "Content-Type": mime }, body: blob });
      const { storageId } = await result.json();

      try {
        await sendMessage({ conversationId: id as any, type: 'audio', mediaId: storageId });
      } catch (err: any) {
        if (err.message?.includes('Message blocked')) {
          Alert.alert("Blocked", "You cannot send messages to this user because of a block.");
        }
      }
    } catch (e) {
      console.error(e);
    }
  };

  const handleTyping = (isTyping: boolean) => setTyping({ conversationId: id as any, isTyping }).catch(console.error);

  const handleDelete = (msgId: string, type: 'me' | 'everyone') => {
    executeDelete({ messageId: msgId as any, deleteType: type }).catch(console.error);
    setOptionsMsgId(null);
  };

  const submitForward = async (targetId: string) => {
    if (!forwardingMsgId || isForwarding) return;
    setIsForwarding(true);
    try {
      await executeForward({ targetConversationId: targetId as any, originalMessageId: forwardingMsgId as any });
      setForwardingMsgId(null);
    } catch (e) {
      console.error(e);
    } finally {
      setIsForwarding(false);
    }
  };

  const handleMediaPress = (msgId: string) => {
    const idx = mediaMessages.findIndex(m => m._id === msgId);
    if (idx !== -1) setActiveMediaIndex(idx);
  };

  const saveCurrentMediaToGallery = async (url: string, isVideo: boolean) => {
    try {
      setIsSavingGallery(true);
      let MediaLibrary;
      try {
        MediaLibrary = require('expo-media-library');
      } catch (err) {
        Alert.alert("Notice", "Gallery save requires a native app rebuild.");
        return;
      }
      
      const { status } = await MediaLibrary.requestPermissionsAsync();
      if (status !== 'granted') {
        Alert.alert("Permission Required", "Need gallery permissions to save media.");
        return;
      }
      const extension = isVideo ? '.mp4' : '.jpg';
      const fileUri = Paths.cache.uri + 'temp_media_' + Date.now() + extension;
      
      await downloadAsync(url, fileUri);
      await MediaLibrary.saveToLibraryAsync(fileUri);
      Alert.alert("Success", "Saved to gallery!");
    } catch (e) {
      console.error(e);
      Alert.alert("Error", "Could not save to gallery. Ensure you have the latest native build.");
    } finally {
      setIsSavingGallery(false);
    }
  };

  const renderHeader = () => {
    if (!convo) return <View style={styles.header} />;
    
    const userName = convo.isGroup ? convo.groupName : (convo.otherUser?.name || convo.otherUser?.email || "Unknown");
    const avatar = convo.isGroup ? convo.groupAvatar : convo.otherUser?.avatarUrl;
    
    let subtitle;
    if (convo.isGroup) {
      const names = (convo.members || []).filter(Boolean).map((m: any) => m?.name || m?.email?.split('@')[0] || 'Unknown');
      subtitle = names.slice(0, 3).join(', ') + (names.length > 3 ? `, +${names.length - 3} others` : '');
    } else {
      const handle = convo.otherUser?.handle ? `@${convo.otherUser.handle}` : '';
      const onlineStatus = convo.otherUser?.isOnline ? '🟢 Online' : 'Offline';
      subtitle = handle ? `${handle}  ·  ${onlineStatus}` : onlineStatus;
    }

    const route = convo.isGroup ? `/group/${id}` : `/user/${convo.otherUser?._id}`;

    return (
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <TouchableOpacity style={styles.userInfo} activeOpacity={0.7} onPress={() => router.push(route as any)}>
          <Avatar uri={avatar} name={userName} size={40} isOnline={!convo.isGroup && convo.otherUser?.isOnline} />
          <View style={styles.headerInfo}>
            <Typography variant="body" weight="semiBold" numberOfLines={1}>{userName}</Typography>
            {convo.isTyping ? <Typography variant="caption" color="accent">typing...</Typography> : <Typography variant="caption" color="secondary" numberOfLines={1}>{subtitle}</Typography>}
          </View>
        </TouchableOpacity>
      </View>
    );
  };

  return (
    <KeyboardAvoidingView style={[styles.container, { backgroundColor: Colors[theme].background }]} behavior={Platform.OS === 'ios' ? 'padding' : 'height'} keyboardVerticalOffset={Platform.OS === 'ios' ? 60 : 0}>
      {renderHeader()}

      <ImageBackground source={{ uri: 'https://user-images.githubusercontent.com/15075759/28719144-86dc0f70-73b1-11e7-911d-60d70fcded21.png' }} style={styles.bgExpanded} imageStyle={{ opacity: theme === 'dark' ? 0.05 : 0.4 }}>
        {messages === undefined ? (
          <View style={styles.loadingBox}><ActivityIndicator size="large" color={Colors[theme].primary} /></View>
        ) : (
          <FlatList
            ref={listRef}
            data={messages}
            keyExtractor={item => item._id}
            renderItem={({ item }) => {
              const date = new Date(item._creationTime);
              return (
                <ChatBubble
                  id={item._id}
                  message={item.body || ''}
                  mediaUrl={item.mediaUrl}
                  type={item.type as any}
                  timestamp={date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                  isSender={item.isMe as any}
                  status={item.isRead ? 'read' : 'delivered'}
                  isDeleted={item.isDeleted}
                  onOptionsPress={setOptionsMsgId}
                  onMediaPress={handleMediaPress}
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

      {isBlocked ? (
        <View style={[styles.blockBanner, { backgroundColor: Colors[theme].surfaceElevated, paddingBottom: Math.max(insets.bottom, 16) }]}>
          <Typography variant="body" weight="semiBold" color="error" style={{ textAlign: 'center' }}>
            You cannot reply to this conversation.
          </Typography>
        </View>
      ) : !canChat && convo !== undefined ? (
        <View style={[styles.blockBanner, { backgroundColor: Colors[theme].surfaceElevated, paddingBottom: Math.max(insets.bottom, 16) }]}>
          <Typography variant="body" weight="semiBold" style={{ textAlign: 'center', marginBottom: 10 }}>
            Add {convo?.otherUser?.name || 'this user'} as a friend to chat
          </Typography>
          <TouchableOpacity
            style={[styles.connectBtn, { backgroundColor: Colors[theme].primary }]}
            onPress={async () => {
              try {
                await sendRequest({ toId: otherUserId as any });
              } catch (e: any) {
                // Already sent or already friends — navigate to profile
              }
              router.push(`/user/${otherUserId}` as any);
            }}
          >
            <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>Send Friend Request</Typography>
          </TouchableOpacity>
        </View>
      ) : (
        <MessageInput onSendText={handleSendText} onSendCode={handleSendCode} onSendMedia={handleSendMedia} onSendAudio={handleSendAudio} onTyping={handleTyping} disabled={convo === undefined} />
      )}

      {/* Forward Modal */}
      <Modal visible={!!forwardingMsgId} transparent animationType="slide" onRequestClose={() => setForwardingMsgId(null)}>
         <View style={styles.modalBg}>
            <SafeAreaView style={[styles.modalContent, { backgroundColor: Colors[theme].surface }]}>
               <View style={styles.modalHeaderRaw}>
                 <Typography variant="subheading" weight="semiBold">Forward to...</Typography>
                 <TouchableOpacity onPress={() => setForwardingMsgId(null)}>
                   <Ionicons name="close-circle" size={28} color={Colors[theme].textSecondary} />
                 </TouchableOpacity>
               </View>
               <FlatList
                 data={(allConversations || []).filter(Boolean) as any[]}
                 keyExtractor={c => c.id}
                 renderItem={({ item }) => (
                 <TouchableOpacity style={[styles.forwardRow, { opacity: isForwarding ? 0.5 : 1 }]} onPress={() => submitForward(item!.id)} disabled={isForwarding}>
                     <Avatar uri={item!.otherUser?.avatarUrl} name={item!.otherUser?.name || item!.otherUser?.email || 'Unknown'} size={40} />
                     <Typography variant="body" weight="semiBold" style={styles.forwardName}>
                       {item!.otherUser?.name || item!.otherUser?.email || 'Unknown'}
                     </Typography>
                     {isForwarding ? <ActivityIndicator size="small" color={Colors[theme].primary} /> : <Ionicons name="send" size={20} color={Colors[theme].primary} />}
                   </TouchableOpacity>
                 )}
               />
            </SafeAreaView>
         </View>
      </Modal>

      {/* Options BottomSheet */}
      <Modal visible={!!optionsMsgId} transparent animationType="fade" onRequestClose={() => setOptionsMsgId(null)}>
         <TouchableOpacity style={styles.modalBgOptions} activeOpacity={1} onPress={() => setOptionsMsgId(null)}>
            <View style={[styles.optionsContent, { backgroundColor: Colors[theme].surface }]} onStartShouldSetResponder={() => true}>
               <View style={styles.dragHandle} />
               
               <TouchableOpacity style={styles.optionRow} onPress={() => { setForwardingMsgId(optionsMsgId); setOptionsMsgId(null); }}>
                 <Ionicons name="arrow-undo-outline" size={24} color={Colors[theme].text} style={{ transform: [{ scaleX: -1 }] }} />
                 <Typography variant="body" weight="semiBold" style={[styles.optionText, { color: Colors[theme].text }]}>Forward</Typography>
               </TouchableOpacity>
               
               {optionsMsg?.isMe && (
                 <TouchableOpacity style={styles.optionRow} onPress={() => handleDelete(optionsMsgId!, 'everyone')}>
                   <Ionicons name="trash-outline" size={24} color="#EF4444" />
                   <Typography variant="body" weight="semiBold" style={[styles.optionText, { color: '#EF4444' }]}>Delete for everyone</Typography>
                 </TouchableOpacity>
               )}

               <TouchableOpacity style={styles.optionRow} onPress={() => handleDelete(optionsMsgId!, 'me')}>
                 <Ionicons name="trash-bin-outline" size={24} color="#EF4444" />
                 <Typography variant="body" weight="semiBold" style={[styles.optionText, { color: '#EF4444' }]}>Delete for me</Typography>
               </TouchableOpacity>

               <TouchableOpacity style={[styles.optionRow, { borderBottomWidth: 0, marginTop: 8 }]} onPress={() => setOptionsMsgId(null)}>
                 <Ionicons name="close" size={24} color={Colors[theme].textSecondary} />
                 <Typography variant="body" weight="semiBold" style={[styles.optionText, { color: Colors[theme].textSecondary }]}>Cancel</Typography>
               </TouchableOpacity>
            </View>
         </TouchableOpacity>
      </Modal>

      {/* Fullscreen Media Carousel */}
      <Modal visible={activeMediaIndex !== null} transparent animationType="fade" onRequestClose={() => setActiveMediaIndex(null)}>
        <View style={styles.fullscreenModalBg}>
          <FlatList
            data={mediaMessages}
            keyExtractor={m => m._id}
            horizontal
            pagingEnabled
            showsHorizontalScrollIndicator={false}
            initialScrollIndex={activeMediaIndex !== null ? activeMediaIndex : 0}
            getItemLayout={(data, index) => ({ length: SCREEN_WIDTH, offset: SCREEN_WIDTH * index, index })}
            renderItem={({ item }) => (
              <View style={{ width: SCREEN_WIDTH, height: SCREEN_HEIGHT, justifyContent: 'center', alignItems: 'center' }}>
                {item.type === 'image' && item.mediaUrl && (
                  <ScrollView contentContainerStyle={{ flexGrow: 1, justifyContent: 'center', alignItems: 'center' }} maximumZoomScale={3} minimumZoomScale={1} centerContent showsVerticalScrollIndicator={false} showsHorizontalScrollIndicator={false}>
                    <Image source={{ uri: item.mediaUrl }} style={{ width: SCREEN_WIDTH, height: SCREEN_HEIGHT }} resizeMode="contain" />
                  </ScrollView>
                )}
                {item.type === 'video' && item.mediaUrl && (
                  <Video source={{ uri: item.mediaUrl }} style={{ width: SCREEN_WIDTH, height: SCREEN_HEIGHT }} resizeMode={ResizeMode.CONTAIN} useNativeControls shouldPlay={activeMediaIndex !== null && mediaMessages[activeMediaIndex]?._id === item._id} />
                )}
                {item.body ? (
                  <View style={[styles.captionOverlay, { paddingBottom: insets.bottom + 20 }]}>
                    <Typography variant="body" style={{ color: '#FFFFFF' }} numberOfLines={3}>{item.body}</Typography>
                    <Typography variant="caption" style={{ color: 'rgba(255,255,255,0.6)', marginTop: 4 }}>
                      {new Date(item._creationTime).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </Typography>
                  </View>
                ) : null}
              </View>
            )}
          />

          <View style={[styles.waModalHeader, { paddingTop: insets.top + 16 }]}>
            <TouchableOpacity onPress={() => setActiveMediaIndex(null)} style={styles.waBackButton}>
               <Ionicons name="arrow-back" size={28} color="#FFFFFF" />
               <View style={{ marginLeft: 12 }}>
                 <Typography variant="body" weight="semiBold" style={{ color: '#FFFFFF' }}>
                    {mediaMessages[activeMediaIndex || 0]?.isMe ? 'You' : convo?.otherUser?.name || 'Media'}
                 </Typography>
                 <Typography variant="caption" style={{ color: 'rgba(255,255,255,0.6)' }}>
                    {mediaMessages[activeMediaIndex || 0]?._creationTime 
                      ? new Date(mediaMessages[activeMediaIndex || 0]._creationTime).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) 
                      : ''}
                 </Typography>
               </View>
            </TouchableOpacity>
            <TouchableOpacity 
              onPress={() => {
                const current = mediaMessages[activeMediaIndex || 0];
                if (current?.mediaUrl) saveCurrentMediaToGallery(current.mediaUrl, current.type === 'video');
              }} 
              style={styles.waSaveButton} 
              disabled={isSavingGallery}
            >
               {isSavingGallery ? <ActivityIndicator size="small" color={Colors[theme].primary} /> : <Ionicons name="download-outline" size={26} color={Colors[theme].primary} />}
            </TouchableOpacity>
          </View>
        </View>
      </Modal>

    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row', alignItems: 'center', paddingHorizontal: 8, paddingTop: 56, paddingBottom: 12,
    shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.06, shadowRadius: 8, elevation: 4, zIndex: 10,
  },
  backButton: { padding: 8 },
  userInfo: { flexDirection: 'row', alignItems: 'center', flex: 1 },
  headerInfo: { flex: 1, marginLeft: 12 },
  loadingBox: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  list: { paddingVertical: 16, paddingHorizontal: 4 },
  bgExpanded: { flex: 1 },
  modalBg: { flex: 1, backgroundColor: 'rgba(0,0,0,0.5)', justifyContent: 'flex-end' },
  modalContent: { height: '60%', borderTopLeftRadius: 24, borderTopRightRadius: 24, paddingTop: 20 },
  modalHeaderRaw: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', paddingHorizontal: 20, marginBottom: 16 },
  forwardRow: { flexDirection: 'row', alignItems: 'center', paddingVertical: 12, paddingHorizontal: 20, borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: 'rgba(150,150,150,0.2)' },
  forwardName: { flex: 1, marginLeft: 12 },
  modalBgOptions: { flex: 1, backgroundColor: 'rgba(0,0,0,0.5)', justifyContent: 'flex-end' },
  optionsContent: { borderTopLeftRadius: 24, borderTopRightRadius: 24, paddingBottom: 36, paddingHorizontal: 20 },
  dragHandle: { width: 40, height: 4, borderRadius: 2, backgroundColor: 'rgba(150,150,150,0.3)', alignSelf: 'center', marginVertical: 12 },
  optionRow: { flexDirection: 'row', alignItems: 'center', paddingVertical: 16, borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: 'rgba(150,150,150,0.1)' },
  optionText: { marginLeft: 16, fontSize: 16 },
  fullscreenModalBg: { flex: 1, backgroundColor: '#000000' },
  waModalHeader: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', paddingHorizontal: 12, paddingBottom: 16, position: 'absolute', top: 0, left: 0, right: 0, zIndex: 10, backgroundColor: 'rgba(0,0,0,0.4)' },
  waBackButton: { flexDirection: 'row', alignItems: 'center' },
  waSaveButton: { padding: 8 },
  captionOverlay: { position: 'absolute', bottom: 0, left: 0, right: 0, backgroundColor: 'rgba(0,0,0,0.6)', paddingHorizontal: 24, paddingTop: 24 },
  blockBanner: { padding: 16, borderTopWidth: StyleSheet.hairlineWidth, borderTopColor: 'rgba(150,150,150,0.2)', alignItems: 'center', justifyContent: 'center' },
  connectBtn: { paddingHorizontal: 24, paddingVertical: 10, borderRadius: 24, alignItems: 'center' },
});
