import { View, StyleSheet, TouchableOpacity, ScrollView, ActivityIndicator, Animated, Image, Modal, SafeAreaView } from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useEffect, useRef, useState } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import * as Haptics from 'expo-haptics';
import { FullscreenMediaPlayer } from '@/components/ui/FullscreenMediaPlayer';

export default function UserProfileScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams<{ id: string }>();
  const theme = useColorScheme() ?? 'light';
  
  const isValidId = id && id !== 'undefined';
  const user = useQuery(api.users.getUser, isValidId ? { userId: id as any } : 'skip');
  const stats = useQuery(api.users.getProfileStats, isValidId ? { userId: id as any } : 'skip');
  const me = useQuery(api.users.me);
  const conversationId = useQuery(api.conversations.getByUserId, isValidId ? { userId: id as any } : 'skip');
  const sharedMedia = useQuery(api.messages.getSharedMedia, isValidId ? { userId: id as any } : 'skip') || [];

  const getOrCreate = useMutation(api.conversations.getOrCreate);
  const toggleFavorite = useMutation(api.users.toggleFavorite);
  const toggleBlock = useMutation(api.users.toggleBlock);
  const toggleMute = useMutation(api.users.toggleMute);
  const toggleArchive = useMutation(api.conversations.toggleArchive);
  const reportUser = useMutation(api.users.reportUser);
  const clearChat = useMutation(api.messages.clearChat);

  // Connection & Hype
  const connectionStatus = useQuery(api.connections.getStatus, isValidId ? { targetId: id as any } : 'skip');
  const hypeStatus = useQuery(api.hypes.getHypeStatus, isValidId ? { targetId: id as any } : 'skip');
  const sendRequest = useMutation(api.connections.sendRequest);
  const acceptRequest = useMutation(api.connections.acceptRequest);
  const removeConnection = useMutation(api.connections.removeConnection);
  const sendHype = useMutation(api.hypes.sendHype);
  const removeHype = useMutation(api.hypes.removeHype);

  const [loading, setLoading] = useState(false);
  const [selectedMediaIndex, setSelectedMediaIndex] = useState<number | null>(null);
  const fadeAnim = useRef(new Animated.Value(0)).current;

  // States
  const isFavorite = me?.favoriteUsers?.includes(id as any) || false;
  const isBlocked = me?.blockedUsers?.includes(id as any) || false;
  const isMuted = me?.mutedUsers?.includes(id as any) || false;
  const isArchived = conversationId ? (me?.archivedConversations?.includes(conversationId) || false) : false;

  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 600, useNativeDriver: true }).start();
  }, []);

  const handleMessage = async () => {
    Haptics.selectionAsync();
    setLoading(true);
    try {
      const convoId = await getOrCreate({ otherUserId: id as any });
      router.replace(`/chat/${convoId}` as any);
    } catch (e) {
      console.error(e);
      setLoading(false);
    }
  };

  const handleSendRequest = async () => {
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
    try {
      const res = await sendRequest({ toId: id as any });
      if (res === 'already_friends') {
        Alert.alert('Already Friends', 'You are already friends with this user.');
      } else if (res === 'request_sent') {
        Alert.alert('Notice', 'A request was already sent to this user.');
      } else {
        Alert.alert('Request Sent! 🎉', 'Your friend request has been sent.');
      }
    } catch (e: any) { Alert.alert('Error', e.message); }
  };

  const handleAccept = async () => {
    try { await acceptRequest({ fromId: id as any }); }
    catch (e: any) { Alert.alert('Error', e.message); }
  };

  const handleHype = async () => {
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    try {
      if (hypeStatus?.iHypedThem) {
        await removeHype({ toId: id as any });
      } else {
        await sendHype({ toId: id as any });
      }
    } catch (e: any) { Alert.alert('Error', e.message); }
  };

  const handleRemoveFriend = () => {
    Alert.alert('Remove Friend', `Remove ${user?.name || 'this user'} from friends?`, [
      { text: 'Cancel', style: 'cancel' },
      { text: 'Remove', style: 'destructive', onPress: () => removeConnection({ targetId: id as any }) },
    ]);
  };

  const handleToggleBlock = () => {
    Alert.alert(isBlocked ? "Unblock User" : "Block User", "Are you sure?", [
      { text: "Cancel", style: "cancel" },
      { text: isBlocked ? "Unblock" : "Block", style: "destructive", onPress: () => toggleBlock({ userId: id as any }) }
    ]);
  };

  const handleToggleArchive = () => {
    if (!conversationId) return;
    Alert.alert(isArchived ? "Unarchive Chat" : "Archive Chat", "Are you sure you want to " + (isArchived ? "unarchive" : "archive") + " this conversation?", [
      { text: "Cancel", style: "cancel" },
      { text: isArchived ? "Unarchive" : "Archive", style: "default", onPress: () => toggleArchive({ conversationId }) }
    ]);
  };

  const handleClearChat = () => {
    if (!conversationId) return;
    Alert.alert("Clear Chat", "This will delete all messages for you.", [
      { text: "Cancel", style: "cancel" },
      { text: "Clear", style: "destructive", onPress: () => clearChat({ conversationId }) }
    ]);
  };

  const handleReport = () => {
    Alert.alert("Report User", "Are you sure you want to report this user?", [
      { text: "Cancel", style: "cancel" },
      { text: "Report", style: "destructive", onPress: () => {
        reportUser({ userId: id as any, reason: "User reported from profile" });
        Alert.alert("Reported", "The user has been reported.");
      }}
    ]);
  };

  if (user === undefined || me === undefined) {
    return (
      <View style={[styles.container, { backgroundColor: Colors[theme].background, justifyContent: 'center' }]}>
        <ActivityIndicator size="large" color={Colors[theme].primary} />
      </View>
    );
  }

  if (user === null) {
    return (
      <View style={[styles.container, { backgroundColor: Colors[theme].background, justifyContent: 'center', alignItems: 'center' }]}>
        <Ionicons name="person-remove" size={64} color={Colors[theme].textSecondary} />
        <Typography variant="heading" style={{ marginTop: 16 }}>User Not Found</Typography>
        <Button label="Go Back" onPress={() => router.back()} style={{ marginTop: 24 }} />
      </View>
    );
  }

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header]}>
        <TouchableOpacity style={[styles.backButton, { backgroundColor: Colors[theme].inputBg }]} onPress={() => router.back()}>
          <Ionicons name="arrow-back" size={24} color={Colors[theme].text} />
        </TouchableOpacity>
        <TouchableOpacity style={[styles.backButton, { backgroundColor: Colors[theme].inputBg }]} onPress={() => toggleFavorite({ userId: id as any })}>
          <Ionicons name={isFavorite ? "star" : "star-outline"} size={24} color={isFavorite ? "#FBBF24" : Colors[theme].text} />
        </TouchableOpacity>
      </View>

      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.scroll}>
        <Animated.View style={[styles.profileCard, { opacity: fadeAnim }]}>
          <View style={styles.avatarContainer}>
            <View style={styles.avatarRing}>
              <LinearGradient
                colors={Colors[theme].gradient}
                start={{ x: 0, y: 0 }}
                end={{ x: 1, y: 1 }}
                style={styles.gradientRing}
              >
                <View style={[styles.avatarInner, { backgroundColor: Colors[theme].background }]}>
                  <Avatar uri={user.avatarUrl} name={user.name || user.email} size={130} />
                </View>
              </LinearGradient>
            </View>
            {user.isOnline && (
              <View style={[styles.onlineBadge, { borderColor: Colors[theme].background, backgroundColor: Colors[theme].success }]} />
            )}
          </View>

          <Typography variant="title" weight="semiBold" style={styles.name}>
            {user.name || "Unknown User"}
          </Typography>

          {user.handle && (
            <View style={[styles.handleRow, { backgroundColor: Colors[theme].surfaceElevated }]}>
              <Typography variant="small" style={{ color: Colors[theme].primary }}>@{user.handle}</Typography>
            </View>
          )}

          {stats && (
            <View style={styles.statsContainer}>
              <TouchableOpacity 
                style={[styles.statBox, { backgroundColor: Colors[theme].surfaceElevated }]}
                onPress={() => router.push(`/stats/${id}?type=friends` as any)}
                activeOpacity={0.7}
              >
                <Typography variant="heading" weight="semiBold" color="primary">{stats.friendsCount}</Typography>
                <Typography variant="caption" color="secondary">Friends</Typography>
              </TouchableOpacity>
              <TouchableOpacity 
                style={[styles.statBox, { backgroundColor: Colors[theme].surfaceElevated }]}
                onPress={() => router.push(`/stats/${id}?type=hypes` as any)}
                activeOpacity={0.7}
              >
                <Typography variant="heading" weight="semiBold" color="primary">{stats.hypesCount}</Typography>
                <Typography variant="caption" color="secondary">Hypes 🔥</Typography>
              </TouchableOpacity>
            </View>
          )}

          <Typography variant="body" color="secondary" style={styles.activity}>
            {user.isOnline ? "Online now" : "Offline"}
          </Typography>

          {/* ─── Connection CTA ─────────────────────────────────────────────── */}
          <View style={styles.ctaRow}>
            {connectionStatus === undefined ? (
              <View style={[styles.ctaBtn, { backgroundColor: Colors[theme].surfaceElevated, flex: 1, justifyContent: 'center' }]}>
                <ActivityIndicator size="small" color={Colors[theme].text} />
              </View>
            ) : connectionStatus === 'friends' ? (
              <>
                <TouchableOpacity
                  style={[styles.ctaBtn, { backgroundColor: Colors[theme].primary, flex: 2 }]}
                  onPress={handleMessage}
                >
                  {loading
                    ? <ActivityIndicator size="small" color="#FFF" />
                    : <><Ionicons name="chatbubble" size={16} color="#FFF" /><Typography variant="small" weight="semiBold" style={[styles.ctaBtnText, { marginLeft: 6 }]}>Message</Typography></>}
                </TouchableOpacity>
                <TouchableOpacity
                  style={[styles.ctaBtn, { backgroundColor: Colors[theme].surfaceElevated }]}
                  onPress={handleRemoveFriend}
                >
                  <Ionicons name="person-remove-outline" size={16} color="#EF4444" />
                </TouchableOpacity>
              </>
            ) : connectionStatus === 'pending_sent' ? (
              <TouchableOpacity style={[styles.ctaBtn, { backgroundColor: Colors[theme].surfaceElevated, flex: 1 }]} disabled>
                <Ionicons name="time-outline" size={16} color={Colors[theme].textSecondary} />
                <Typography variant="small" style={[styles.ctaBtnText, { color: Colors[theme].textSecondary }]}>Request Sent</Typography>
              </TouchableOpacity>
            ) : connectionStatus === 'pending_received' ? (
              <>
                <TouchableOpacity
                  style={[styles.ctaBtn, { backgroundColor: Colors[theme].primary, flex: 2 }]}
                  onPress={handleAccept}
                >
                  <Ionicons name="checkmark" size={16} color="#FFF" />
                  <Typography variant="small" weight="semiBold" style={[styles.ctaBtnText, { color: '#FFF' }]}>Accept Request</Typography>
                </TouchableOpacity>
              </>
            ) : (
              // Stranger
              <>
                <TouchableOpacity
                  style={[styles.ctaBtn, { backgroundColor: Colors[theme].primary, flex: 2 }]}
                  onPress={handleSendRequest}
                >
                  <Ionicons name="person-add" size={16} color="#FFF" />
                  <Typography variant="small" weight="semiBold" style={[styles.ctaBtnText, { color: '#FFF' }]}>Add Friend</Typography>
                </TouchableOpacity>
                <TouchableOpacity
                  style={[styles.ctaBtn, {
                    backgroundColor: hypeStatus?.iHypedThem ? '#FF6B2B' : Colors[theme].surfaceElevated,
                    flex: 1,
                  }]}
                  onPress={handleHype}
                >
                  <Typography style={{ fontSize: 16 }}>🔥</Typography>
                  <Typography variant="small" style={[styles.ctaBtnText, {
                    color: hypeStatus?.iHypedThem ? '#FFF' : Colors[theme].textSecondary
                  }]}>
                    {hypeStatus?.iHypedThem ? 'Hyped' : 'Hype'}
                  </Typography>
                </TouchableOpacity>
              </>
            )}
          </View>

          {hypeStatus?.theyHypedMe && connectionStatus !== 'friends' && (
            <View style={[styles.hypeNotice, { backgroundColor: '#FF6B2B22' }]}>
              <Typography variant="small" style={{ color: '#FF6B2B' }}>🔥 This person hyped you!</Typography>
            </View>
          )}

          <View style={[styles.infoBox, { backgroundColor: Colors[theme].surfaceElevated }]}>
            <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>ABOUT</Typography>
            <Typography variant="body">{user.about || "Available"}</Typography>
            <Typography variant="small" color="secondary" style={{ marginTop: 12 }}>
              Joined {new Date(user._creationTime).toLocaleDateString()}
            </Typography>
          </View>

          {user.phone && (
             <View style={[styles.infoBox, { backgroundColor: Colors[theme].surfaceElevated }]}>
               <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>PHONE NUMBER</Typography>
               <Typography variant="body">+{user.phone}</Typography>
             </View>
          )}

          {sharedMedia.length > 0 && (
            <View style={[styles.infoBox, { backgroundColor: Colors[theme].surfaceElevated }]}>
              <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>SHARED MEDIA</Typography>
              <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginTop: 8 }}>
                {sharedMedia.map((media, idx) => (
                  <TouchableOpacity key={idx} style={styles.mediaItem} onPress={() => setSelectedMediaIndex(idx)}>
                     <Image source={{ uri: media.mediaUrl as string }} style={styles.mediaImage} />
                     {media.type === 'video' && (
                       <View style={styles.videoIconOverlay}>
                         <Ionicons name="videocam" size={16} color="#FFF" />
                       </View>
                     )}
                  </TouchableOpacity>
                ))}
              </ScrollView>
            </View>
          )}

          <View style={[styles.actionsBox, { backgroundColor: Colors[theme].surfaceElevated }]}>
            <TouchableOpacity style={styles.actionRow} onPress={() => toggleMute({ userId: id as any })}>
              <Ionicons name={isMuted ? "notifications-off" : "notifications"} size={22} color={Colors[theme].text} />
              <Typography variant="body" style={styles.actionText}>{isMuted ? "Unmute Notifications" : "Mute Notifications"}</Typography>
            </TouchableOpacity>

            {conversationId && (
              <TouchableOpacity style={styles.actionRow} onPress={handleToggleArchive}>
                <Ionicons name={isArchived ? "archive" : "archive-outline"} size={22} color={Colors[theme].text} />
                <Typography variant="body" style={styles.actionText}>{isArchived ? "Unarchive Chat" : "Archive Chat"}</Typography>
              </TouchableOpacity>
            )}

            {conversationId && (
              <TouchableOpacity style={styles.actionRow} onPress={handleClearChat}>
                <Ionicons name="trash-outline" size={22} color="#EF4444" />
                <Typography variant="body" style={[styles.actionText, { color: '#EF4444' }]}>Clear Chat</Typography>
              </TouchableOpacity>
            )}

            <TouchableOpacity style={styles.actionRow} onPress={handleToggleBlock}>
              <Ionicons name="ban" size={22} color="#EF4444" />
              <Typography variant="body" style={[styles.actionText, { color: '#EF4444' }]}>{isBlocked ? "Unblock User" : "Block User"}</Typography>
            </TouchableOpacity>

            <TouchableOpacity style={[styles.actionRow, { borderBottomWidth: 0 }]} onPress={handleReport}>
              <Ionicons name="flag-outline" size={22} color="#EF4444" />
              <Typography variant="body" style={[styles.actionText, { color: '#EF4444' }]}>Report User</Typography>
            </TouchableOpacity>
          </View>

          <Button 
            label="Send Message" 
            icon={<Ionicons name="chatbubbles" size={20} color="#FFF" />}
            onPress={handleMessage}
            loading={loading}
            style={styles.msgButton}
          />
        </Animated.View>
      </ScrollView>

      <FullscreenMediaPlayer
        visible={selectedMediaIndex !== null}
        mediaList={sharedMedia as any}
        initialIndex={selectedMediaIndex !== null ? selectedMediaIndex : 0}
        onClose={() => setSelectedMediaIndex(null)}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    paddingHorizontal: 20,
    paddingTop: 60,
    paddingBottom: 10,
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  backButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  scroll: {
    paddingHorizontal: 24,
    paddingBottom: 60,
  },
  profileCard: {
    alignItems: 'center',
    marginTop: 20,
  },
  avatarContainer: {
    position: 'relative',
    marginBottom: 24,
  },
  avatarRing: {},
  gradientRing: {
    width: 144,
    height: 144,
    borderRadius: 72,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 4,
  },
  avatarInner: {
    borderRadius: 70,
    overflow: 'hidden',
  },
  onlineBadge: {
    position: 'absolute',
    bottom: 8,
    right: 8,
    width: 28,
    height: 28,
    borderRadius: 14,
    borderWidth: 4,
  },
  name: {
    marginBottom: 6,
    textAlign: 'center',
  },
  handleRow: {
    paddingHorizontal: 12, paddingVertical: 4,
    borderRadius: 20, marginBottom: 8,
  },
  activity: {
    marginBottom: 16,
  },
  ctaRow: {
    flexDirection: 'row', gap: 10,
    marginBottom: 16, width: '100%',
  },
  ctaBtn: {
    flexDirection: 'row', alignItems: 'center',
    justifyContent: 'center', gap: 6,
    paddingVertical: 12, paddingHorizontal: 16,
    borderRadius: 24,
  },
  ctaBtnText: { fontSize: 14 },
  hypeNotice: {
    width: '100%', paddingVertical: 8, paddingHorizontal: 14,
    borderRadius: Radius.md, marginBottom: 12,
    alignItems: 'center',
  },
  infoBox: {
    width: '100%',
    padding: 16,
    borderRadius: Radius.lg,
    marginBottom: 16,
  },
  infoLabel: {
    marginBottom: 8,
    letterSpacing: 0.5,
  },
  msgButton: {
    width: '100%',
    marginTop: 8,
    height: 60,
    borderRadius: 30,
  },
  actionsBox: {
    width: '100%',
    borderRadius: Radius.lg,
    marginBottom: 16,
    overflow: 'hidden',
  },
  actionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 16,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(150,150,150,0.2)',
  },
  actionText: {
    marginLeft: 16,
  },
  mediaItem: {
    marginRight: 8,
    borderRadius: 8,
    overflow: 'hidden',
    position: 'relative',
  },
  mediaImage: {
    width: 80,
    height: 80,
    backgroundColor: 'rgba(150,150,150,0.2)',
  },
  videoIconOverlay: {
    position: 'absolute',
    bottom: 4,
    left: 4,
    backgroundColor: 'rgba(0,0,0,0.5)',
    padding: 4,
    borderRadius: 12,
  },
  mediaModalContainer: {
    flex: 1,
    backgroundColor: '#000',
    justifyContent: 'center',
  },
  mediaModalClose: {
    alignSelf: 'flex-end',
    padding: 16,
    zIndex: 10,
  },
  mediaModalImage: {
    width: '100%',
    height: '80%',
    marginTop: 20,
  },
  statsContainer: {
    flexDirection: 'row',
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 24,
    gap: 16,
  },
  statBox: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 12,
    paddingHorizontal: 24,
    borderRadius: 16,
    minWidth: 110,
  },
});
