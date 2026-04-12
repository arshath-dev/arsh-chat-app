import { View, StyleSheet, TouchableOpacity, TextInput, FlatList, ActivityIndicator } from 'react-native';
import { useRouter } from 'expo-router';
import { useState } from 'react';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery } from 'convex/react';
import { api } from '../convex/_generated/api';
import * as Haptics from 'expo-haptics';

export default function SearchScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const [search, setSearch] = useState('');
  const searchResults = useQuery(api.users.search, { searchQuery: search });

  const handleOpenProfile = (userId: string) => {
    Haptics.selectionAsync();
    router.push(`/user/${userId}` as any);
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Search header */}
      <View style={styles.header}>
        <View style={[styles.searchBar, { backgroundColor: Colors[theme].inputBg }]}>
          <TouchableOpacity onPress={() => router.back()} style={{ padding: 4 }}>
            <Ionicons name="arrow-back" size={22} color={Colors[theme].textSecondary} />
          </TouchableOpacity>
          <TextInput
            style={[styles.searchInput, { color: Colors[theme].text }]}
            placeholder="Search people..."
            placeholderTextColor={Colors[theme].textSecondary}
            value={search}
            onChangeText={setSearch}
            autoFocus
          />
          {search.length > 0 && (
            <TouchableOpacity onPress={() => setSearch('')}>
              <Ionicons name="close-circle" size={20} color={Colors[theme].textSecondary} />
            </TouchableOpacity>
          )}
        </View>
      </View>

      {search.length === 0 ? (
        <View style={styles.centerBox}>
          <View style={[styles.emptyIcon, { backgroundColor: Colors[theme].surfaceElevated }]}>
            <Ionicons name="search" size={40} color={Colors[theme].primary} />
          </View>
          <Typography variant="body" color="secondary" style={{ marginTop: 16, textAlign: 'center' }}>
            Search by name or email to find friends
          </Typography>
        </View>
      ) : searchResults === undefined ? (
        <View style={styles.centerBox}>
          <ActivityIndicator color={Colors[theme].primary} size="large" />
        </View>
      ) : searchResults.length === 0 ? (
        <View style={styles.centerBox}>
          <Ionicons name="person-outline" size={48} color={Colors[theme].icon} />
          <Typography variant="body" color="secondary" style={{ marginTop: 12 }}>
            No users found for "{search}"
          </Typography>
        </View>
      ) : (
        <FlatList
          data={searchResults}
          keyExtractor={(item) => item._id}
          keyboardShouldPersistTaps="handled"
          showsVerticalScrollIndicator={false}
          renderItem={({ item }) => (
            <TouchableOpacity
              style={styles.contactItem}
              onPress={() => handleOpenProfile(item._id)}
              activeOpacity={0.7}
            >
              <Avatar uri={item.avatarUrl} name={item.name || item.email} size={50} isOnline={item.isOnline} />
              <View style={styles.contactInfo}>
                <Typography variant="body" weight="semiBold">{item.name || item.email}</Typography>
                <Typography variant="small" color="secondary">{item.about || "Available"}</Typography>
              </View>
              <View style={[styles.chatIcon, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Ionicons name="chatbubble-outline" size={18} color={Colors[theme].primary} />
              </View>
            </TouchableOpacity>
          )}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    paddingHorizontal: 20,
    paddingTop: 60,
    paddingBottom: 12,
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 14,
    borderRadius: Radius.xl,
    height: 48,
    gap: 10,
  },
  searchInput: {
    flex: 1,
    fontSize: 16,
    height: '100%',
  },
  centerBox: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 40,
  },
  emptyIcon: {
    width: 80,
    height: 80,
    borderRadius: 40,
    justifyContent: 'center',
    alignItems: 'center',
  },
  contactItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 12,
    paddingHorizontal: 20,
  },
  contactInfo: {
    marginLeft: 14,
    flex: 1,
  },
  chatIcon: {
    width: 36,
    height: 36,
    borderRadius: 12,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
