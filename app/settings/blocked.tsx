import { View, StyleSheet, FlatList, TouchableOpacity, ActivityIndicator } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';

export default function BlockedUsersScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  
  const blockedUsers = useQuery(api.users.getBlocked);
  const toggleBlock = useMutation(api.users.toggleBlock);

  const handleUnblock = async (userId: string) => {
    await toggleBlock({ userId: userId as any });
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      <View style={styles.header}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={28} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="title" weight="semiBold" style={{ marginLeft: 8 }}>Blocked Users</Typography>
      </View>

      {blockedUsers === undefined ? (
        <View style={styles.loadingBox}>
          <ActivityIndicator size="large" color={Colors[theme].primary} />
        </View>
      ) : blockedUsers.length === 0 ? (
        <View style={styles.emptyBox}>
          <Ionicons name="shield-checkmark-outline" size={64} color={Colors[theme].textSecondary} />
          <Typography variant="body" color="secondary" style={styles.emptyText}>
            You haven't blocked any users.
          </Typography>
        </View>
      ) : (
        <FlatList
          data={blockedUsers}
          keyExtractor={(item) => item._id}
          contentContainerStyle={styles.listContent}
          renderItem={({ item }) => (
            <View style={[styles.userCard, { backgroundColor: Colors[theme].surface }]}>
              <Avatar uri={item.avatarUrl} name={item.name || item.email || 'User'} size={50} />
              <View style={styles.userInfo}>
                <Typography variant="body" weight="semiBold" numberOfLines={1}>{item.name || item.email}</Typography>
                <Typography variant="small" color="secondary" numberOfLines={1}>+{item.phone}</Typography>
              </View>
              <TouchableOpacity 
                style={[styles.actionBtn, { backgroundColor: 'rgba(239,68,68,0.1)' }]} 
                onPress={() => handleUnblock(item._id)}
              >
                <Typography variant="small" weight="semiBold" style={{ color: '#EF4444' }}>Unblock</Typography>
              </TouchableOpacity>
            </View>
          )}
        />
      )}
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
    paddingBottom: 16,
  },
  backButton: {
    padding: 4,
  },
  loadingBox: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  emptyBox: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 40,
  },
  emptyText: {
    textAlign: 'center',
    marginTop: 16,
  },
  listContent: {
    paddingHorizontal: 20,
    paddingBottom: 40,
  },
  userCard: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 12,
    borderRadius: Radius.lg,
    marginBottom: 12,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.04,
    shadowRadius: 8,
    elevation: 2,
  },
  userInfo: {
    flex: 1,
    marginLeft: 12,
    marginRight: 12,
  },
  actionBtn: {
    paddingHorizontal: 12,
    paddingVertical: 8,
    borderRadius: Radius.md,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
