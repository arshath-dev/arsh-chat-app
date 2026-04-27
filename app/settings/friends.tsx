import React from 'react';
import { View, StyleSheet, FlatList, TouchableOpacity, ActivityIndicator } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';

export default function FriendsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const friends = useQuery(api.connections.listFriends);

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="subheading" weight="semiBold">Friends</Typography>
        <View style={{ width: 44 }} />
      </View>

      {friends === undefined ? (
        <ActivityIndicator style={{ marginTop: 40 }} color={Colors[theme].primary} size="large" />
      ) : (
        <FlatList
          data={friends}
          keyExtractor={(item: any) => item._id}
          showsVerticalScrollIndicator={false}
          ListEmptyComponent={
            <View style={styles.emptyContainer}>
              <Ionicons name="people-outline" size={48} color={Colors[theme].icon} />
              <Typography variant="body" color="secondary" style={{ marginTop: 12, textAlign: 'center' }}>
                You haven't added any friends yet.
              </Typography>
            </View>
          }
          renderItem={({ item }: { item: any }) => (
            <TouchableOpacity
              style={styles.contactItem}
              onPress={() => router.push(`/user/${item._id}` as any)}
              activeOpacity={0.7}
            >
              <Avatar uri={item.avatarUrl} name={item.name || item.email} size={50} isOnline={item.isOnline} />
              <View style={styles.contactInfo}>
                <Typography variant="body" weight="semiBold">{item.name || item.email}</Typography>
                <Typography variant="small" color="secondary">{item.about || "Available"}</Typography>
              </View>
              {item.handle && (
                <Typography variant="caption" color="primary">@{item.handle}</Typography>
              )}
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
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 8,
    paddingTop: 56,
    paddingBottom: 14,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.04,
    shadowRadius: 8,
    elevation: 2,
    zIndex: 10,
  },
  backButton: { padding: 8 },
  contactItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 12,
    paddingHorizontal: 20,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(0,0,0,0.05)',
  },
  contactInfo: {
    marginLeft: 14,
    flex: 1,
  },
  emptyContainer: {
    padding: 40,
    alignItems: 'center',
  },
});
