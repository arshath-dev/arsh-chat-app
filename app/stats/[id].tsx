import { View, StyleSheet, FlatList, TouchableOpacity, SafeAreaView, ActivityIndicator } from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';

export default function StatsScreen() {
  const router = useRouter();
  const params = useLocalSearchParams();
  const { id, type } = params as { id: string; type: 'friends' | 'hypes' };
  const theme = useColorScheme() ?? 'light';

  const isValidId = id && id !== 'undefined';
  
  const friends = useQuery(api.connections.getUserFriends, isValidId && type === 'friends' ? { userId: id as any } : 'skip');
  const hypes = useQuery(api.hypes.getUserHypes, isValidId && type === 'hypes' ? { userId: id as any } : 'skip');

  const users = type === 'friends' ? friends : hypes;
  const isLoading = users === undefined;

  const renderHeader = () => (
    <View style={[styles.header, { backgroundColor: Colors[theme].surface, borderBottomColor: Colors[theme].border }]}>
      <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
        <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
      </TouchableOpacity>
      <Typography variant="subheading" weight="semiBold">
        {type === 'friends' ? 'Friends' : 'Hypes'}
      </Typography>
      <View style={{ width: 40 }} />
    </View>
  );

  return (
    <SafeAreaView style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {renderHeader()}
      
      {isLoading ? (
        <View style={styles.center}>
          <ActivityIndicator size="large" color={Colors[theme].primary} />
        </View>
      ) : (users && users.length > 0) ? (
        <FlatList
          data={users}
          keyExtractor={(item) => item?._id || Math.random().toString()}
          contentContainerStyle={styles.list}
          renderItem={({ item }) => {
            if (!item) return null;
            return (
              <TouchableOpacity 
                style={[styles.userRow, { backgroundColor: Colors[theme].surfaceElevated }]}
                onPress={() => router.push(`/user/${item._id}` as any)}
                activeOpacity={0.7}
              >
                <Avatar uri={item.avatarUrl} name={item.name || item.handle || "User"} size={48} isOnline={item.isOnline} />
                <View style={styles.userInfo}>
                  <Typography variant="body" weight="semiBold" numberOfLines={1}>
                    {item.name || "Unknown"}
                  </Typography>
                  {item.handle && (
                    <Typography variant="caption" color="secondary">@{item.handle}</Typography>
                  )}
                </View>
                <Ionicons name="chevron-forward" size={20} color={Colors[theme].textSecondary} />
              </TouchableOpacity>
            );
          }}
        />
      ) : (
        <View style={styles.center}>
          <Ionicons name="people-outline" size={64} color={Colors[theme].textSecondary} style={{ opacity: 0.5, marginBottom: 16 }} />
          <Typography variant="body" color="secondary">
            No {type} found.
          </Typography>
        </View>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  backButton: {
    width: 40,
    height: 40,
    borderRadius: 20,
    justifyContent: 'center',
    alignItems: 'flex-start',
  },
  list: {
    padding: 16,
    gap: 12,
  },
  userRow: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 12,
    borderRadius: 16,
  },
  userInfo: {
    flex: 1,
    marginLeft: 12,
  },
  center: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
