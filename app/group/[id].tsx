import {
  View, StyleSheet, ScrollView, TouchableOpacity, ActivityIndicator,
  Image, TextInput, Modal
} from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useState } from 'react';
import { AvatarPickerModal } from '@/components/ui/AvatarPickerModal';

export default function GroupInfoScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams<{ id: string }>();
  const theme = useColorScheme() ?? 'light';

  const convo = useQuery(api.conversations.get, { conversationId: id as any });
  const me = useQuery(api.users.me);
  const myFriends = useQuery(api.connections.listFriends) || [];

  const updateGroup = useMutation(api.conversations.updateGroup);
  const leaveGroup = useMutation(api.conversations.leaveGroup);
  const sendFriendRequest = useMutation(api.connections.sendRequest);

  const [isEditingName, setIsEditingName] = useState(false);
  const [editedName, setEditedName] = useState('');
  const [isEditingDesc, setIsEditingDesc] = useState(false);
  const [editedDesc, setEditedDesc] = useState('');
  const [showAvatarPicker, setShowAvatarPicker] = useState(false);
  const [showAddMember, setShowAddMember] = useState(false);
  const [addSearch, setAddSearch] = useState('');

  if (!convo || !me) {
    return (
      <View style={[styles.container, { backgroundColor: Colors[theme].background, justifyContent: 'center' }]}>
        <ActivityIndicator size="large" color={Colors[theme].primary} />
      </View>
    );
  }

  if (!convo.isGroup) {
    router.back();
    return null;
  }

  const isAdmin = (convo.adminIds || []).includes(me._id as any);
  const members = convo.members || [];

  // Friends not already in the group (eligible to be added directly)
  const nonMemberFriends = myFriends.filter(u => {
    if (!u) return false;
    const memberIds = members.map((m: any) => m?._id);
    const q = addSearch.toLowerCase();
    return !memberIds.includes(u._id) && (
      u.name?.toLowerCase().includes(q) ||
      u.email?.toLowerCase().includes(q) ||
      u.phone?.includes(q)
    );
  });

  const pickAvatar = async () => {
    if (!isAdmin) return;
    setShowAvatarPicker(true);
  };

  const handleAvatarSelected = async (url: string) => {
    try {
      await updateGroup({
        conversationId: id as any,
        action: 'updateDetails',
        groupAvatarUrl: url,
      });
    } catch (e) {
      Alert.alert('Failed', 'Could not update group avatar.');
    }
  };

  const saveName = async () => {
    if (!editedName.trim()) return;
    await updateGroup({ conversationId: id as any, action: 'updateDetails', name: editedName.trim() });
    setIsEditingName(false);
  };

  const saveDesc = async () => {
    await updateGroup({ conversationId: id as any, action: 'updateDetails', description: editedDesc });
    setIsEditingDesc(false);
  };

  const handleMemberAction = (targetId: string, targetName: string, targetIsAdmin: boolean) => {
    if (targetId === me._id) return; // Don't act on yourself

    const options: any[] = [];

    if (isAdmin) {
      if (!targetIsAdmin) {
        options.push({
          text: '⭐ Make Admin',
          onPress: () =>
            Alert.alert('Make Admin', `Make ${targetName} an admin?`, [
              { text: 'Cancel', style: 'cancel' },
              { text: 'Make Admin', onPress: () => updateGroup({ conversationId: id as any, action: 'makeAdmin', targetUserId: targetId as any }) },
            ]),
        });
      }
      options.push({
        text: '🚫 Remove from Group',
        style: 'destructive' as const,
        onPress: () =>
          Alert.alert('Remove Member', `Remove ${targetName} from this group?`, [
            { text: 'Cancel', style: 'cancel' },
            { text: 'Remove', style: 'destructive', onPress: () => updateGroup({ conversationId: id as any, action: 'removeMember', targetUserId: targetId as any }) },
          ]),
      });
    }

    if (options.length === 0) return;
    options.push({ text: 'Cancel', style: 'cancel' as const });
    Alert.alert(targetName, undefined, options);
  };

  const handleLeave = () => {
    Alert.alert('Leave Group', 'Are you sure you want to leave this group?', [
      { text: 'Cancel', style: 'cancel' },
      {
        text: 'Leave', style: 'destructive', onPress: async () => {
          await leaveGroup({ conversationId: id as any });
          router.replace('/(tabs)');
        }
      },
    ]);
  };

  const handleAddMember = async (targetId: string) => {
    await updateGroup({ conversationId: id as any, action: 'addMember', targetUserId: targetId as any });
    setAddSearch('');
  };

  const handleSendRequest = async (targetId: string, targetName: string) => {
    try {
      await sendFriendRequest({ targetId: targetId as any });
      Alert.alert('Friend Request Sent', `A friend request has been sent to ${targetName}. Once they accept, you can add them to this group.`);
    } catch (e: any) {
      Alert.alert('Error', e.message || 'Could not send friend request.');
    }
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.headerBtn}>
          <Ionicons name="chevron-back" size={28} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="title" weight="semiBold">Group Info</Typography>
        <View style={{ width: 40 }} />
      </View>

      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: 60 }}>
        {/* Group Avatar & Name */}
        <View style={[styles.profileSection, { backgroundColor: Colors[theme].surface }]}>
          <TouchableOpacity onPress={pickAvatar} disabled={!isAdmin} style={styles.avatarWrapper}>
            <Avatar uri={convo.groupAvatar} name={convo.groupName || 'Group'} size={96} />
            {isAdmin && (
              <View style={[styles.cameraOverlay, { backgroundColor: Colors[theme].primary }]}>
                <Ionicons name="color-palette-outline" size={16} color="#FFF" />
              </View>
            )}
          </TouchableOpacity>

          {/* Group Name */}
          {isEditingName ? (
            <View style={styles.editRow}>
              <TextInput
                autoFocus
                style={[styles.editInput, { color: Colors[theme].text, borderColor: Colors[theme].primary }]}
                value={editedName}
                onChangeText={setEditedName}
                maxLength={60}
              />
              <TouchableOpacity onPress={saveName} style={styles.saveBtn}>
                <Ionicons name="checkmark" size={22} color={Colors[theme].primary} />
              </TouchableOpacity>
              <TouchableOpacity onPress={() => setIsEditingName(false)}>
                <Ionicons name="close" size={22} color={Colors[theme].textSecondary} />
              </TouchableOpacity>
            </View>
          ) : (
            <TouchableOpacity
              style={styles.nameRow}
              onPress={() => { if (isAdmin) { setEditedName(convo.groupName || ''); setIsEditingName(true); } }}
            >
              <Typography variant="heading" weight="semiBold" style={{ textAlign: 'center' }}>
                {convo.groupName || 'Group'}
              </Typography>
              {isAdmin && <Ionicons name="pencil" size={16} color={Colors[theme].textSecondary} style={{ marginLeft: 8 }} />}
            </TouchableOpacity>
          )}

          <Typography variant="small" color="secondary">{members.length} members</Typography>
        </View>

        {/* Description */}
        <View style={[styles.infoBox, { backgroundColor: Colors[theme].surface }]}>
          <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>DESCRIPTION</Typography>
          {isEditingDesc ? (
            <View style={styles.editRow}>
              <TextInput
                autoFocus
                multiline
                style={[styles.editInput, { color: Colors[theme].text, borderColor: Colors[theme].primary, flex: 1 }]}
                value={editedDesc}
                onChangeText={setEditedDesc}
                maxLength={200}
              />
              <TouchableOpacity onPress={saveDesc} style={styles.saveBtn}>
                <Ionicons name="checkmark" size={22} color={Colors[theme].primary} />
              </TouchableOpacity>
              <TouchableOpacity onPress={() => setIsEditingDesc(false)}>
                <Ionicons name="close" size={22} color={Colors[theme].textSecondary} />
              </TouchableOpacity>
            </View>
          ) : (
            <TouchableOpacity
              onPress={() => { if (isAdmin) { setEditedDesc(convo.groupDescription || ''); setIsEditingDesc(true); } }}
            >
              <Typography variant="body" style={{ marginTop: 4 }}>
                {convo.groupDescription || (isAdmin ? 'Tap to add a description...' : 'No description')}
              </Typography>
              {isAdmin && <Ionicons name="pencil" size={14} color={Colors[theme].textSecondary} style={{ marginTop: 4 }} />}
            </TouchableOpacity>
          )}
        </View>

        {/* Members */}
        <View style={[styles.infoBox, { backgroundColor: Colors[theme].surface }]}>
          <View style={styles.membersHeader}>
            <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>
              {members.length} MEMBERS
            </Typography>
            {isAdmin && (
              <TouchableOpacity onPress={() => setShowAddMember(true)} style={styles.addMemberBtn}>
                <Ionicons name="person-add" size={18} color={Colors[theme].primary} />
                <Typography variant="small" color="accent" style={{ marginLeft: 4 }}>Add</Typography>
              </TouchableOpacity>
            )}
          </View>

          {members.map((member: any, idx: number) => {
            if (!member) return null;
            const memberIsAdmin = (convo.adminIds || []).includes(member._id);
            const isMe = member._id === me._id;
            return (
              <TouchableOpacity
                key={member._id}
                style={[
                  styles.memberRow,
                  {
                    borderBottomColor: 'rgba(150,150,150,0.1)',
                    borderBottomWidth: idx < members.length - 1 ? StyleSheet.hairlineWidth : 0,
                  }
                ]}
                onPress={() => handleMemberAction(member._id, member.name || member.phone || 'User', memberIsAdmin)}
                activeOpacity={isMe || !isAdmin ? 1 : 0.7}
              >
                <Avatar uri={member.avatarUrl} name={member.name || member.email || 'User'} size={44} isOnline={member.isOnline} />
                <View style={styles.memberInfo}>
                  <View style={styles.memberNameRow}>
                    <Typography variant="body" weight="semiBold" numberOfLines={1}>
                      {isMe ? 'You' : (member.name || member.phone || member.email || 'Unknown')}
                    </Typography>
                    {memberIsAdmin && (
                      <View style={[styles.adminBadge, { backgroundColor: Colors[theme].primary + '22' }]}>
                        <Typography variant="caption" style={{ color: Colors[theme].primary }}>Admin</Typography>
                      </View>
                    )}
                  </View>
                  <Typography variant="small" color="secondary" numberOfLines={1}>
                    {member.about || 'Available'}
                  </Typography>
                </View>
                {isAdmin && !isMe && (
                  <Ionicons name="ellipsis-vertical" size={18} color={Colors[theme].textSecondary} />
                )}
              </TouchableOpacity>
            );
          })}
        </View>

        {/* Leave Group */}
        <TouchableOpacity style={[styles.leaveBtn, { backgroundColor: Colors[theme].surface }]} onPress={handleLeave}>
          <Ionicons name="exit-outline" size={22} color="#EF4444" />
          <Typography variant="body" weight="semiBold" style={{ color: '#EF4444', marginLeft: 12 }}>
            Leave Group
          </Typography>
        </TouchableOpacity>
      </ScrollView>

      {/* Add Member Modal */}
      <Modal visible={showAddMember} transparent animationType="slide" onRequestClose={() => setShowAddMember(false)}>
        <View style={styles.modalBg}>
          <View style={[styles.modalContent, { backgroundColor: Colors[theme].surface }]}>
            <View style={styles.modalHeader}>
              <Typography variant="subheading" weight="semiBold">Add Friends</Typography>
              <TouchableOpacity onPress={() => setShowAddMember(false)}>
                <Ionicons name="close-circle" size={28} color={Colors[theme].textSecondary} />
              </TouchableOpacity>
            </View>

            <View style={[styles.searchBar, { backgroundColor: Colors[theme].inputBg }]}>
              <Ionicons name="search" size={18} color={Colors[theme].textSecondary} />
              <TextInput
                style={[styles.searchInput, { color: Colors[theme].text }]}
                placeholder="Search friends..."
                placeholderTextColor={Colors[theme].textSecondary}
                value={addSearch}
                onChangeText={setAddSearch}
                autoFocus
              />
            </View>

            <ScrollView>
              {myFriends.length === 0 ? (
                <View style={styles.emptyState}>
                  <Ionicons name="people-outline" size={48} color={Colors[theme].textSecondary} style={{ marginBottom: 12 }} />
                  <Typography variant="body" weight="semiBold" style={{ marginBottom: 8 }}>No Friends Yet</Typography>
                  <Typography variant="small" color="secondary" style={{ textAlign: 'center' }}>
                    You can only add friends to a group. Go to Search to find and connect with people.
                  </Typography>
                </View>
              ) : nonMemberFriends.length === 0 ? (
                <View style={styles.emptyState}>
                  <Typography variant="body" color="secondary">
                    {addSearch ? 'No friends match your search' : 'All your friends are already in this group!'}
                  </Typography>
                </View>
              ) : (
                nonMemberFriends.map(u => (
                  <TouchableOpacity
                    key={u!._id}
                    style={[styles.memberRow, { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: 'rgba(150,150,150,0.1)' }]}
                    onPress={() => { handleAddMember(u!._id); setShowAddMember(false); }}
                  >
                    <Avatar uri={u!.avatarUrl} name={u!.name || u!.email || 'User'} size={44} />
                    <View style={styles.memberInfo}>
                      <Typography variant="body" weight="semiBold">{u!.name || u!.phone || u!.email || 'Unknown'}</Typography>
                      <Typography variant="small" color="secondary">{u!.handle ? `@${u!.handle}` : (u!.about || 'Available')}</Typography>
                    </View>
                    <View style={[styles.addBadge, { backgroundColor: Colors[theme].primary }]}>
                      <Ionicons name="person-add" size={16} color="#FFF" />
                    </View>
                  </TouchableOpacity>
                ))
              )}
            </ScrollView>
          </View>
        </View>
      </Modal>

      <AvatarPickerModal
        visible={showAvatarPicker}
        currentAvatar={convo.groupAvatar}
        name={convo.groupName || 'Group'}
        onSelect={handleAvatarSelected}
        onClose={() => setShowAvatarPicker(false)}
        isGroup={true}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingTop: 60,
    paddingBottom: 14,
  },
  headerBtn: { padding: 4 },
  profileSection: {
    alignItems: 'center',
    paddingVertical: 24,
    marginBottom: 12,
  },
  avatarWrapper: {
    position: 'relative',
    marginBottom: 16,
  },
  cameraOverlay: {
    position: 'absolute',
    bottom: 2,
    right: 2,
    width: 28,
    height: 28,
    borderRadius: 14,
    justifyContent: 'center',
    alignItems: 'center',
  },
  nameRow: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 4,
    paddingHorizontal: 16,
  },
  editRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    marginTop: 4,
    gap: 8,
  },
  editInput: {
    flex: 1,
    borderBottomWidth: 2,
    fontSize: 18,
    paddingBottom: 4,
  },
  saveBtn: { padding: 4 },
  infoBox: {
    marginHorizontal: 16,
    marginBottom: 12,
    padding: 16,
    borderRadius: Radius.lg,
  },
  infoLabel: { letterSpacing: 0.5, marginBottom: 8 },
  membersHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    marginBottom: 8,
  },
  addMemberBtn: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  memberRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 10,
  },
  memberInfo: { flex: 1, marginLeft: 12 },
  memberNameRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  adminBadge: {
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 10,
  },
  leaveBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 16,
    marginTop: 4,
    padding: 16,
    borderRadius: Radius.lg,
  },
  modalBg: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.5)',
    justifyContent: 'flex-end',
  },
  modalContent: {
    height: '70%',
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    paddingTop: 16,
  },
  modalHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 20,
    marginBottom: 12,
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 16,
    marginBottom: 8,
    paddingHorizontal: 14,
    paddingVertical: 10,
    borderRadius: Radius.md,
    gap: 8,
  },
  searchInput: { flex: 1, fontSize: 15 },
  emptyState: {
    alignItems: 'center',
    marginTop: 40,
    paddingHorizontal: 24,
  },
  addBadge: {
    width: 32,
    height: 32,
    borderRadius: 16,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
