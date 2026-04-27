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
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';

export default function CreateGroupScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  // Using listFriends instead of getAll
  const friends = useQuery(api.connections.listFriends);
  const createGroup = useMutation(api.conversations.createGroup);

  const [groupName, setGroupName] = useState('');
  const [description, setDescription] = useState('');
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [groupAvatarUrl, setGroupAvatarUrl] = useState<string | null>(null);
  const [showAvatarPicker, setShowAvatarPicker] = useState(false);
  const [isCreating, setIsCreating] = useState(false);

  const filteredUsers = (friends || []).filter(u => {
    if (!u) return false;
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

  const selectedUsers = (friends || []).filter(u => u && selectedIds.includes(u._id));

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
            : <Typography variant="small" weight="semiBold" style={{ color: groupName.trim() && selectedIds.length > 0 ? '#FFF' : Colors[theme].textSecondary }}>Create</Typography>}
        </TouchableOpacity>
      </View>

      <ScrollView showsVerticalScrollIndicator={false} keyboardShouldPersistTaps="handled">
        {/* Group Avatar & Details */}
        <View style={[styles.detailsCard, { backgroundColor: Colors[theme].surfaceElevated }]}>
          <TouchableOpacity onPress={() => setShowAvatarPicker(true)} style={styles.avatarWrapper}>
            {groupAvatarUrl
              ? <Image source={{ uri: groupAvatarUrl }} style={styles.avatarImg} />
              : (
                <View style={[styles.avatarPlaceholder, { backgroundColor: Colors[theme].background }]}>
                  <Ionicons name="camera" size={32} color={Colors[theme].textSecondary} />
                </View>
              )}
            <View style={[styles.cameraOverlay, { backgroundColor: Colors[theme].primary }]}>
              <Ionicons name="add" size={16} color="#FFF" />
            </View>
          </TouchableOpacity>

          <View style={styles.fieldsContainer}>
            <Input
              placeholder="Group Subject"
              value={groupName}
              onChangeText={setGroupName}
              maxLength={60}
              style={styles.formInput}
            />
            <Input
              placeholder="Description (optional)"
              value={description}
              onChangeText={setDescription}
              maxLength={200}
              style={styles.formInput}
            />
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
                  key={u!._id}
                  style={[styles.chip, { backgroundColor: Colors[theme].surfaceElevated }]}
                  onPress={() => toggleSelect(u!._id)}
                  activeOpacity={0.8}
                >
                  <Avatar uri={u!.avatarUrl} name={u!.name || u!.email || 'User'} size={44} />
                  <Typography variant="caption" style={styles.chipName} numberOfLines={1}>
                    {u!.name || u!.phone || 'User'}
                  </Typography>
                  <View style={[styles.chipRemove, { backgroundColor: Colors[theme].background }]}>
                    <Ionicons name="close" size={14} color={Colors[theme].textSecondary} />
                  </View>
                </TouchableOpacity>
              ))}
            </ScrollView>
          </View>
        )}

        {/* Friends Search & List */}
        <Typography variant="small" weight="semiBold" color="secondary" style={styles.sectionLabel}>
          ADD FRIENDS
        </Typography>

        <View style={[styles.searchBar, { backgroundColor: Colors[theme].inputBg }]}>
          <Ionicons name="search" size={18} color={Colors[theme].textSecondary} />
          <TextInput
            style={[styles.searchInput, { color: Colors[theme].text }]}
            placeholder="Search friends..."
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

        {friends === undefined
          ? <ActivityIndicator style={{ marginTop: 32 }} color={Colors[theme].primary} />
          : friends.length === 0 ? (
             <View style={styles.emptyState}>
               <View style={[styles.emptyIconWrap, { backgroundColor: Colors[theme].surfaceElevated }]}>
                 <Ionicons name="people" size={48} color={Colors[theme].primary} />
               </View>
               <Typography variant="heading" weight="semiBold" style={{ marginBottom: 8 }}>No Friends Yet</Typography>
               <Typography variant="body" color="secondary" style={{ textAlign: 'center', marginBottom: 24, paddingHorizontal: 32 }}>
                 You can only add friends to a group. Head over to the search page to find and connect with people!
               </Typography>
               <Button label="Find Friends" onPress={() => router.push('/search')} style={{ minWidth: 200 }} />
             </View>
          )
          : filteredUsers.length === 0
            ? (
              <View style={styles.emptyState}>
                <Typography variant="body" color="secondary" style={{ marginTop: 12 }}>
                  {searchQuery ? 'No friends found matching your search' : 'No friends available'}
                </Typography>
              </View>
            )
            : <View style={[styles.listContainer, { backgroundColor: Colors[theme].surfaceElevated }]}>
                {filteredUsers.map((u, i) => {
                  if (!u) return null;
                  const isSelected = selectedIds.includes(u._id);
                  const isLast = i === filteredUsers.length - 1;
                  return (
                    <TouchableOpacity
                      key={u._id}
                      style={[styles.userRow, { borderBottomWidth: isLast ? 0 : StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border }]}
                      onPress={() => toggleSelect(u._id)}
                      activeOpacity={0.7}
                    >
                      <Avatar uri={u.avatarUrl} name={u.name || u.email || 'User'} size={46} isOnline={u.isOnline} />
                      <View style={styles.userInfo}>
                        <Typography variant="body" weight="semiBold" numberOfLines={1}>
                          {u.name || u.phone || u.email || 'Unknown'}
                        </Typography>
                        <Typography variant="small" color="secondary" numberOfLines={1}>
                          {u.handle ? `@${u.handle}` : (u.about || 'Available')}
                        </Typography>
                      </View>
                      <View style={[
                        styles.selectCircle,
                        {
                          backgroundColor: isSelected ? Colors[theme].primary : 'transparent',
                          borderColor: isSelected ? Colors[theme].primary : Colors[theme].border,
                        }
                      ]}>
                        {isSelected && <Ionicons name="checkmark" size={16} color="#FFF" />}
                      </View>
                    </TouchableOpacity>
                  );
                })}
              </View>
        }
        <View style={{ height: 100 }} />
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
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(150,150,150,0.1)'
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
    borderRadius: 24,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.05,
    shadowRadius: 12,
    elevation: 3,
  },
  avatarWrapper: {
    position: 'relative',
    marginRight: 16,
  },
  avatarImg: {
    width: 76,
    height: 76,
    borderRadius: 38,
  },
  avatarPlaceholder: {
    width: 76,
    height: 76,
    borderRadius: 38,
    justifyContent: 'center',
    alignItems: 'center',
  },
  cameraOverlay: {
    position: 'absolute',
    bottom: -4,
    right: -4,
    width: 28,
    height: 28,
    borderRadius: 14,
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 2,
    borderColor: '#FFF',
  },
  fieldsContainer: { flex: 1, gap: 12 },
  formInput: {
    marginHorizontal: 0,
    marginBottom: 0,
    minHeight: 40,
    paddingVertical: 8,
    fontSize: 15,
  },
  chipsSection: {
    marginBottom: 8,
  },
  chipsScroll: { 
    marginTop: 8,
    paddingHorizontal: 16,
  },
  chip: {
    alignItems: 'center',
    marginRight: 12,
    paddingVertical: 12,
    paddingHorizontal: 8,
    borderRadius: 16,
    width: 70,
    position: 'relative',
  },
  chipName: {
    marginTop: 8,
    textAlign: 'center',
  },
  chipRemove: {
    position: 'absolute',
    top: 4,
    right: 4,
    width: 20,
    height: 20,
    borderRadius: 10,
    justifyContent: 'center',
    alignItems: 'center',
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 16,
    marginVertical: 12,
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderRadius: 16,
    gap: 8,
  },
  searchInput: { flex: 1, fontSize: 16 },
  sectionLabel: {
    marginHorizontal: 20,
    marginTop: 16,
    marginBottom: 4,
    letterSpacing: 0.5,
  },
  listContainer: {
    marginHorizontal: 16,
    borderRadius: 24,
    overflow: 'hidden',
  },
  userRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 14,
  },
  userInfo: { flex: 1, marginLeft: 16 },
  selectCircle: {
    width: 24,
    height: 24,
    borderRadius: 12,
    borderWidth: 1.5,
    justifyContent: 'center',
    alignItems: 'center',
  },
  emptyState: {
    alignItems: 'center',
    marginTop: 40,
    paddingHorizontal: 20,
  },
  emptyIconWrap: {
    width: 100, height: 100, borderRadius: 50,
    justifyContent: 'center', alignItems: 'center', marginBottom: 20,
  },
});
