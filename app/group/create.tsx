import {
  View, StyleSheet, TouchableOpacity, ScrollView, TextInput,
  ActivityIndicator, Image
} from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useRouter } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useState } from 'react';
import { AvatarPickerModal } from '@/components/ui/AvatarPickerModal';

export default function CreateGroupScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const allUsers = useQuery(api.users.getAll) || [];
  const createGroup = useMutation(api.conversations.createGroup);

  const [groupName, setGroupName] = useState('');
  const [description, setDescription] = useState('');
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [groupAvatarUrl, setGroupAvatarUrl] = useState<string | null>(null);
  const [showAvatarPicker, setShowAvatarPicker] = useState(false);
  const [isCreating, setIsCreating] = useState(false);

  const filteredUsers = allUsers.filter(u => {
    const q = searchQuery.toLowerCase();
    return (
      u.name?.toLowerCase().includes(q) ||
      u.email?.toLowerCase().includes(q) ||
      u.phone?.includes(q)
    );
  });

  const toggleSelect = (id: string) => {
    setSelectedIds(prev =>
      prev.includes(id) ? prev.filter(x => x !== id) : [...prev, id]
    );
  };



  const handleCreate = async () => {
    if (!groupName.trim()) {
      Alert.alert('Group Name Required', 'Please enter a name for your group.');
      return;
    }
    if (selectedIds.length < 1) {
      Alert.alert('Add Members', 'Please select at least 1 member to add to the group.');
      return;
    }
    setIsCreating(true);
    try {
      const convoId = await createGroup({
        name: groupName.trim(),
        description: description.trim() || undefined,
        memberIds: selectedIds as any[],
        groupAvatarUrl: groupAvatarUrl || undefined,
      });
      router.replace(`/chat/${convoId}` as any);
    } catch (e: any) {
      Alert.alert('Error', e.message || 'Failed to create group.');
    } finally {
      setIsCreating(false);
    }
  };

  const selectedUsers = allUsers.filter(u => selectedIds.includes(u._id));

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.headerBtn}>
          <Ionicons name="close" size={26} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="title" weight="semiBold">New Group</Typography>
        <TouchableOpacity
          onPress={handleCreate}
          disabled={isCreating || !groupName.trim() || selectedIds.length === 0}
          style={[styles.createBtn, {
            backgroundColor: groupName.trim() && selectedIds.length > 0
              ? Colors[theme].primary : Colors[theme].surfaceElevated
          }]}
        >
          {isCreating
            ? <ActivityIndicator size="small" color="#FFF" />
            : <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>Create</Typography>}
        </TouchableOpacity>
      </View>

      <ScrollView showsVerticalScrollIndicator={false} keyboardShouldPersistTaps="handled">
        {/* Group Avatar & Details */}
        <View style={[styles.detailsCard, { backgroundColor: Colors[theme].surface }]}>
          <TouchableOpacity onPress={() => setShowAvatarPicker(true)} style={styles.avatarWrapper}>
            {groupAvatarUrl
              ? <Image source={{ uri: groupAvatarUrl }} style={styles.avatarImg} />
              : (
                <View style={[styles.avatarPlaceholder, { backgroundColor: Colors[theme].surfaceElevated }]}>
                  <Ionicons name="people" size={28} color={Colors[theme].primary} />
                </View>
              )}
            <View style={[styles.cameraOverlay, { backgroundColor: Colors[theme].primary }]}>
              <Ionicons name="color-palette-outline" size={14} color="#FFF" />
            </View>
          </TouchableOpacity>

          <View style={styles.fieldsContainer}>
            <View style={[styles.inputRow, { borderBottomColor: Colors[theme].primary }]}>
              <Ionicons name="people-outline" size={20} color={Colors[theme].primary} style={{ marginRight: 10 }} />
              <TextInput
                style={[styles.input, { color: Colors[theme].text }]}
                placeholder="Group name"
                placeholderTextColor={Colors[theme].textSecondary}
                value={groupName}
                onChangeText={setGroupName}
                maxLength={60}
              />
            </View>
            <View style={[styles.inputRow, { borderBottomColor: 'rgba(150,150,150,0.2)', marginTop: 12 }]}>
              <Ionicons name="information-circle-outline" size={20} color={Colors[theme].textSecondary} style={{ marginRight: 10 }} />
              <TextInput
                style={[styles.input, { color: Colors[theme].text }]}
                placeholder="Group description (optional)"
                placeholderTextColor={Colors[theme].textSecondary}
                value={description}
                onChangeText={setDescription}
                maxLength={200}
              />
            </View>
          </View>
        </View>

        {/* Selected Members Chips */}
        {selectedUsers.length > 0 && (
          <View style={styles.chipsSection}>
            <Typography variant="small" weight="semiBold" color="secondary" style={styles.sectionLabel}>
              PARTICIPANTS — {selectedUsers.length}
            </Typography>
            <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.chipsScroll}>
              {selectedUsers.map(u => (
                <TouchableOpacity
                  key={u._id}
                  style={styles.chip}
                  onPress={() => toggleSelect(u._id)}
                >
                  <Avatar uri={u.avatarUrl} name={u.name || u.email || 'User'} size={44} />
                  <Typography variant="caption" style={styles.chipName} numberOfLines={1}>
                    {u.name || u.phone || 'User'}
                  </Typography>
                  <View style={styles.chipRemove}>
                    <Ionicons name="close-circle" size={18} color="#EF4444" />
                  </View>
                </TouchableOpacity>
              ))}
            </ScrollView>
          </View>
        )}

        {/* Search */}
        <View style={[styles.searchBar, { backgroundColor: Colors[theme].inputBg }]}>
          <Ionicons name="search" size={18} color={Colors[theme].textSecondary} />
          <TextInput
            style={[styles.searchInput, { color: Colors[theme].text }]}
            placeholder="Search contacts..."
            placeholderTextColor={Colors[theme].textSecondary}
            value={searchQuery}
            onChangeText={setSearchQuery}
          />
          {searchQuery.length > 0 && (
            <TouchableOpacity onPress={() => setSearchQuery('')}>
              <Ionicons name="close-circle" size={18} color={Colors[theme].textSecondary} />
            </TouchableOpacity>
          )}
        </View>

        <Typography variant="small" weight="semiBold" color="secondary" style={styles.sectionLabel}>
          ADD PARTICIPANTS
        </Typography>

        {allUsers === undefined
          ? <ActivityIndicator style={{ marginTop: 32 }} color={Colors[theme].primary} />
          : filteredUsers.length === 0
            ? (
              <View style={styles.emptyState}>
                <Ionicons name="people-outline" size={48} color={Colors[theme].textSecondary} />
                <Typography variant="body" color="secondary" style={{ marginTop: 12 }}>
                  {searchQuery ? 'No users found' : 'No contacts available'}
                </Typography>
              </View>
            )
            : filteredUsers.map(u => {
              const isSelected = selectedIds.includes(u._id);
              return (
                <TouchableOpacity
                  key={u._id}
                  style={[styles.userRow, { borderBottomColor: Colors[theme].surfaceElevated }]}
                  onPress={() => toggleSelect(u._id)}
                  activeOpacity={0.7}
                >
                  <Avatar uri={u.avatarUrl} name={u.name || u.email || 'User'} size={46} isOnline={u.isOnline} />
                  <View style={styles.userInfo}>
                    <Typography variant="body" weight="semiBold" numberOfLines={1}>
                      {u.name || u.phone || u.email || 'Unknown'}
                    </Typography>
                    <Typography variant="small" color="secondary" numberOfLines={1}>
                      {u.about || 'Available'}
                    </Typography>
                  </View>
                  <View style={[
                    styles.selectCircle,
                    {
                      backgroundColor: isSelected ? Colors[theme].primary : 'transparent',
                      borderColor: isSelected ? Colors[theme].primary : Colors[theme].textSecondary,
                    }
                  ]}>
                    {isSelected && <Ionicons name="checkmark" size={16} color="#FFF" />}
                  </View>
                </TouchableOpacity>
              );
            })
        }
        <View style={{ height: 60 }} />
      </ScrollView>

      <AvatarPickerModal
        visible={showAvatarPicker}
        currentAvatar={groupAvatarUrl}
        name={groupName || 'Group'}
        onSelect={(url) => setGroupAvatarUrl(url)}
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
  createBtn: {
    paddingHorizontal: 16,
    paddingVertical: 8,
    borderRadius: 20,
    minWidth: 70,
    alignItems: 'center',
  },
  detailsCard: {
    flexDirection: 'row',
    alignItems: 'center',
    margin: 16,
    padding: 16,
    borderRadius: Radius.lg,
  },
  avatarWrapper: {
    position: 'relative',
    marginRight: 16,
  },
  avatarImg: {
    width: 72,
    height: 72,
    borderRadius: 36,
  },
  avatarPlaceholder: {
    width: 72,
    height: 72,
    borderRadius: 36,
    justifyContent: 'center',
    alignItems: 'center',
  },
  cameraOverlay: {
    position: 'absolute',
    bottom: 0,
    right: 0,
    width: 24,
    height: 24,
    borderRadius: 12,
    justifyContent: 'center',
    alignItems: 'center',
  },
  fieldsContainer: { flex: 1 },
  inputRow: {
    flexDirection: 'row',
    alignItems: 'center',
    borderBottomWidth: 2,
    paddingBottom: 6,
  },
  input: {
    flex: 1,
    fontSize: 16,
    paddingVertical: 4,
  },
  chipsSection: {
    marginHorizontal: 16,
    marginBottom: 8,
  },
  chipsScroll: { marginTop: 8 },
  chip: {
    alignItems: 'center',
    marginRight: 12,
    width: 60,
    position: 'relative',
  },
  chipName: {
    marginTop: 4,
    textAlign: 'center',
    maxWidth: 58,
  },
  chipRemove: {
    position: 'absolute',
    top: 0,
    right: 0,
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 16,
    marginVertical: 8,
    paddingHorizontal: 14,
    paddingVertical: 10,
    borderRadius: Radius.md,
    gap: 8,
  },
  searchInput: { flex: 1, fontSize: 15 },
  sectionLabel: {
    marginHorizontal: 20,
    marginTop: 12,
    marginBottom: 6,
    letterSpacing: 0.5,
  },
  userRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingVertical: 10,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  userInfo: { flex: 1, marginLeft: 12 },
  selectCircle: {
    width: 26,
    height: 26,
    borderRadius: 13,
    borderWidth: 2,
    justifyContent: 'center',
    alignItems: 'center',
  },
  emptyState: {
    alignItems: 'center',
    marginTop: 60,
  },
});
