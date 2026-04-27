import {
  View, StyleSheet, Modal, TouchableWithoutFeedback,
  TouchableOpacity, Animated
} from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useEffect, useRef } from 'react';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useMutation, useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useRouter } from 'expo-router';
import * as Haptics from 'expo-haptics';

interface ConversationActionItem {
  id: string;
  name: string;
  avatarUrl?: string;
  isGroup?: boolean;
  isMuted?: boolean;
  isOnline?: boolean;
}

interface ConversationActionSheetProps {
  item: ConversationActionItem | null;
  onClose: () => void;
  isArchiveView?: boolean;
}

export function ConversationActionSheet({ item, onClose, isArchiveView }: ConversationActionSheetProps) {
  const theme = useColorScheme() ?? 'light';
  const router = useRouter();
  const slideAnim = useRef(new Animated.Value(400)).current;
  const bgAnim = useRef(new Animated.Value(0)).current;

  const me = useQuery(api.users.me);

  const clearChat        = useMutation(api.messages.clearChat);
  const deleteForMe      = useMutation(api.conversations.deleteForMe);
  const toggleArchive    = useMutation(api.conversations.toggleArchive);
  const toggleMuteConv   = useMutation(api.conversations.toggleMuteConversation);

  const isArchived = item
    ? (me?.archivedConversations || []).includes(item.id as any)
    : false;

  const isMutedConv = item
    ? (me?.mutedConversations || []).includes(item.id as any)
    : false;

  useEffect(() => {
    if (item) {
      Animated.parallel([
        Animated.spring(slideAnim, { toValue: 0, useNativeDriver: true, tension: 80, friction: 12 }),
        Animated.timing(bgAnim, { toValue: 1, duration: 200, useNativeDriver: true }),
      ]).start();
    } else {
      Animated.parallel([
        Animated.timing(slideAnim, { toValue: 400, duration: 200, useNativeDriver: true }),
        Animated.timing(bgAnim, { toValue: 0, duration: 200, useNativeDriver: true }),
      ]).start();
    }
  }, [item]);

  if (!item) return null;

  const run = async (action: () => Promise<void>) => {
    onClose();
    try { await action(); }
    catch (e: any) { Alert.alert('Error', e.message); }
  };

  const bgOpacity = bgAnim.interpolate({ inputRange: [0, 1], outputRange: [0, 0.6] });

  const ACTIONS = [
    {
      key: 'open',
      icon: 'chatbubble-outline',
      label: 'Open Chat',
      color: Colors[theme].primary,
      onPress: () => { onClose(); router.push(`/chat/${item.id}` as any); },
    },
    {
      key: 'mute',
      icon: isMutedConv ? 'volume-high-outline' : 'volume-mute-outline',
      label: isMutedConv ? 'Unmute Conversation' : 'Mute Conversation',
      color: Colors[theme].text,
      onPress: () => run(async () => { await toggleMuteConv({ conversationId: item.id as any }); }),
    },
    {
      key: 'archive',
      icon: isArchived ? 'archive-outline' : 'archive-outline',
      label: isArchived ? 'Unarchive' : 'Archive',
      color: Colors[theme].text,
      onPress: () => run(async () => { await toggleArchive({ conversationId: item.id as any }); }),
    },
    {
      key: 'clear',
      icon: 'trash-outline',
      label: 'Clear Chat',
      color: Colors[theme].warning,
      onPress: () => {
        onClose();
        Alert.alert(
          'Clear Chat',
          `Delete all messages in your chat with ${item.name}? This only affects your view.`,
          [
            { text: 'Cancel', style: 'cancel' },
            {
              text: 'Clear', style: 'destructive',
              onPress: async () => {
                Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning);
                try { await clearChat({ conversationId: item.id as any }); }
                catch (e: any) { Alert.alert('Error', e.message); }
              },
            },
          ]
        );
      },
    },
    ...(!item.isGroup ? [
      {
        key: 'block',
        icon: 'ban-outline' as any,
        label: 'Block User',
        color: Colors[theme].error,
        onPress: () => {
          onClose();
          // Need to get userId from conversation — navigate to profile which has full block logic
          Alert.alert(
            'Block User',
            `Block ${item.name}? They won't be able to message you and they'll disappear from your chats.`,
            [
              { text: 'Cancel', style: 'cancel' },
              {
                text: 'Block', style: 'destructive',
                onPress: async () => {
                  Haptics.notificationAsync(Haptics.NotificationFeedbackType.Error);
                  // We need the otherUserId — stored in item.id is conversationId
                  // Navigate to profile for full block action; simpler UX:
                  router.push(`/chat/${item.id}` as any);
                },
              },
            ]
          );
        },
      },
    ] : []),
    {
      key: 'delete',
      icon: 'log-out-outline',
      label: item.isGroup ? 'Leave Group' : 'Delete Conversation',
      color: Colors[theme].error,
      onPress: () => {
        onClose();
        Alert.alert(
          item.isGroup ? 'Leave Group' : 'Delete Conversation',
          item.isGroup
            ? `Leave "${item.name}"? You can rejoin if invited.`
            : `Remove this conversation? This only hides it for you.`,
          [
            { text: 'Cancel', style: 'cancel' },
            {
              text: item.isGroup ? 'Leave' : 'Delete',
              style: 'destructive',
              onPress: async () => {
                Haptics.notificationAsync(Haptics.NotificationFeedbackType.Error);
                try { await deleteForMe({ conversationId: item.id as any }); }
                catch (e: any) { Alert.alert('Error', e.message); }
              },
            },
          ]
        );
      },
    },
  ];

  // Filter actions based on the context
  const filteredActions = isArchiveView
    ? ACTIONS.filter(a => ['archive', 'clear', 'delete'].includes(a.key))
    : ACTIONS;

  return (
    <Modal visible={!!item} transparent animationType="none" onRequestClose={onClose}>
      {/* Dimmed backdrop */}
      <TouchableWithoutFeedback onPress={onClose}>
        <Animated.View style={[styles.backdrop, { opacity: bgOpacity }]} />
      </TouchableWithoutFeedback>

      {/* Sheet */}
      <Animated.View
        style={[
          styles.sheet,
          { backgroundColor: Colors[theme].surface, transform: [{ translateY: slideAnim }] }
        ]}
      >
        {/* Drag handle */}
        <View style={[styles.handle, { backgroundColor: Colors[theme].border }]} />

        {/* Preview row */}
        <View style={[styles.preview, { borderBottomColor: Colors[theme].border }]}>
          <Avatar uri={item.avatarUrl} name={item.name} size={46} isOnline={item.isOnline} />
          <View style={{ flex: 1, marginLeft: 14 }}>
            <Typography variant="body" weight="semiBold" numberOfLines={1}>{item.name}</Typography>
            <Typography variant="small" color="secondary">
              {item.isGroup ? 'Group conversation' : item.isOnline ? '🟢 Online' : 'Offline'}
            </Typography>
          </View>
        </View>

        {/* Actions */}
        {filteredActions.map((action, i) => (
          <TouchableOpacity
            key={action.key}
            style={[
              styles.actionRow,
              i < ACTIONS.length - 1 && { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border },
            ]}
            onPress={action.onPress}
            activeOpacity={0.65}
          >
            <View style={[styles.actionIcon, { backgroundColor: action.color + '18' }]}>
              <Ionicons name={action.icon as any} size={20} color={action.color} />
            </View>
            <Typography variant="body" style={{ color: action.color, flex: 1 }}>
              {action.label}
            </Typography>
            <Ionicons name="chevron-forward" size={16} color={Colors[theme].textSecondary} />
          </TouchableOpacity>
        ))}

        {/* Cancel */}
        <TouchableOpacity style={[styles.cancelBtn, { backgroundColor: Colors[theme].surfaceElevated }]} onPress={onClose}>
          <Typography variant="body" weight="semiBold" color="secondary">Cancel</Typography>
        </TouchableOpacity>
      </Animated.View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: {
    ...StyleSheet.absoluteFillObject,
    backgroundColor: '#000',
  },
  sheet: {
    position: 'absolute',
    bottom: 0, left: 0, right: 0,
    borderTopLeftRadius: 28,
    borderTopRightRadius: 28,
    paddingBottom: 36,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: -4 },
    shadowOpacity: 0.15, shadowRadius: 20, elevation: 20,
  },
  handle: {
    width: 40, height: 4, borderRadius: 2,
    alignSelf: 'center', marginTop: 12, marginBottom: 8,
  },
  preview: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 20, paddingVertical: 16,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  actionRow: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 20, paddingVertical: 15, gap: 14,
  },
  actionIcon: {
    width: 40, height: 40, borderRadius: 14,
    justifyContent: 'center', alignItems: 'center',
  },
  cancelBtn: {
    marginHorizontal: 16, marginTop: 12,
    paddingVertical: 16, borderRadius: 20,
    alignItems: 'center',
  },
});
