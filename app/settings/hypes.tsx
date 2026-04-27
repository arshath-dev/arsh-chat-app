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

export default function HypesScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const hypes = useQuery(api.hypes.listReceivedHypes);

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="subheading" weight="semiBold">Hypes</Typography>
        <View style={{ width: 44 }} />
      </View>

      {hypes === undefined ? (
        <ActivityIndicator style={{ marginTop: 40 }} color={Colors[theme].primary} size="large" />
      ) : (
        <FlatList
          data={hypes}
          keyExtractor={(item: any) => item._id}
          showsVerticalScrollIndicator={false}
          ListEmptyComponent={
            <View style={styles.emptyContainer}>
              <View style={[styles.iconWrap, { backgroundColor: Colors[theme].hype + '18' }]}>
                <Ionicons name="flame-outline" size={48} color={Colors[theme].hype} />
              </View>
              <Typography variant="body" color="secondary" style={{ marginTop: 16, textAlign: 'center' }}>
                You haven't received any hypes yet. Go hype someone to get their attention!
              </Typography>
            </View>
          }
          renderItem={({ item }: { item: any }) => {
            const sender = item.sender;
            if (!sender) return null;

            return (
              <TouchableOpacity
                style={styles.contactItem}
                onPress={() => router.push(`/user/${sender._id}` as any)}
                activeOpacity={0.7}
              >
                <Avatar uri={sender.avatarUrl} name={sender.name || sender.email} size={50} isOnline={sender.isOnline} />
                <View style={styles.contactInfo}>
                  <Typography variant="body" weight="semiBold">{sender.name || sender.email}</Typography>
                  <Typography variant="small" color="secondary">
                    Hyped you on {new Date(item.createdAt).toLocaleDateString()}
                  </Typography>
                </View>
                
                {item.iHypedBack ? (
                  <View style={[styles.mutualBadge, { backgroundColor: Colors[theme].hype + '22' }]}>
                    <Ionicons name="flame" size={16} color={Colors[theme].hype} />
                    <Typography variant="caption" weight="semiBold" style={{ color: Colors[theme].hype, marginLeft: 4 }}>
                      Mutual
                    </Typography>
                  </View>
                ) : (
                  <Ionicons name="flame-outline" size={24} color={Colors[theme].hype} />
                )}
              </TouchableOpacity>
            );
          }}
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
    paddingVertical: 14,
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
    marginTop: 40,
  },
  iconWrap: {
    width: 80,
    height: 80,
    borderRadius: 40,
    justifyContent: 'center',
    alignItems: 'center',
  },
  mutualBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderRadius: Radius.full,
  },
});
