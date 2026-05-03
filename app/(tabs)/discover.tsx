import {
  View, StyleSheet, TextInput, FlatList, TouchableOpacity,
  ScrollView, ActivityIndicator, Animated
} from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useRouter } from 'expo-router';
import { useState, useRef } from 'react';
import { Colors, Radius, HYPE_COLOR, SPARK_COLOR } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';

type Tab = 'search' | 'requests' | 'hypes';

export default function DiscoverScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();

  const [search, setSearch] = useState('');
  const [activeTab, setActiveTab] = useState<Tab>('search');
  const tabAnim = useRef(new Animated.Value(0)).current;

  const searchResults = useQuery(api.users.search, search.length >= 1 ? { searchQuery: search } : 'skip') || [];
  const incomingRequests = useQuery(api.connections.listIncomingRequests) || [];
  const receivedHypes = useQuery(api.hypes.listReceivedHypes) || [];

  const acceptRequest  = useMutation(api.connections.acceptRequest);
  const declineRequest = useMutation(api.connections.declineRequest);
  const sendRequest    = useMutation(api.connections.sendRequest);
  const sendHype       = useMutation(api.hypes.sendHype);

  const pendingCount = incomingRequests.length;
  const hypeCount    = receivedHypes.length;

  const switchTab = (tab: Tab) => {
    setActiveTab(tab);
    Animated.spring(tabAnim, {
      toValue: tab === 'search' ? 0 : tab === 'requests' ? 1 : 2,
      useNativeDriver: false, tension: 80, friction: 12,
    }).start();
  };

  const tabs: { key: Tab; label: string; count?: number }[] = [
    { key: 'search',   label: '🔍 Search' },
    { key: 'requests', label: '👥 Friends', count: pendingCount },
    { key: 'hypes',    label: '🔥 Hypes',   count: hypeCount },
  ];

  const tabIndicatorLeft = tabAnim.interpolate({
    inputRange: [0, 1, 2],
    outputRange: ['2%', '35.3%', '68.6%'],
  });

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { paddingTop: insets.top + 16, backgroundColor: Colors[theme].background }]}>
        <View>
          <Typography variant="title" weight="semiBold">Discover</Typography>
          <Typography variant="small" color="secondary">Find people, spark connections 🔥</Typography>
        </View>
      </View>

      {/* Tab bar */}
      <View style={[styles.tabBar, { backgroundColor: Colors[theme].surfaceElevated }]}>
        <Animated.View style={[styles.tabIndicator, { left: tabIndicatorLeft, backgroundColor: Colors[theme].primary }]} />
        {tabs.map(t => (
          <TouchableOpacity key={t.key} style={styles.tabBtn} onPress={() => switchTab(t.key)}>
            <Typography
              variant="small"
              weight="semiBold"
              style={{ color: activeTab === t.key ? '#FFF' : Colors[theme].textSecondary }}
            >
              {t.label}
              {t.count ? `  ${t.count}` : ''}
            </Typography>
            {t.count ? (
              <View style={[styles.tabBadge, { backgroundColor: activeTab === t.key ? 'rgba(255,255,255,0.3)' : Colors[theme].hype }]}>
                <Typography variant="caption" style={{ color: '#FFF', fontSize: 10 }}>{t.count}</Typography>
              </View>
            ) : null}
          </TouchableOpacity>
        ))}
      </View>

      {/* ─── SEARCH ──────────────────────────────────────────────────────────── */}
      {activeTab === 'search' && (
        <View style={{ flex: 1 }}>
          <View style={styles.searchWrapper}>
            <View style={[styles.searchBar, { backgroundColor: Colors[theme].surfaceElevated }]}>
              <Ionicons name="search" size={18} color={Colors[theme].textSecondary} />
              <TextInput
                style={[styles.searchInput, { color: Colors[theme].text }]}
                placeholder="Search by name or @handle..."
                placeholderTextColor={Colors[theme].textSecondary}
                value={search}
                onChangeText={setSearch}
                autoCapitalize="none"
                autoCorrect={false}
              />
              {search.length > 0 && (
                <TouchableOpacity onPress={() => setSearch('')}>
                  <Ionicons name="close-circle" size={18} color={Colors[theme].textSecondary} />
                </TouchableOpacity>
              )}
            </View>
          </View>

          {search.length === 0 ? (
            <View style={styles.empty}>
              <View style={[styles.emptyIconWrap, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Typography style={{ fontSize: 42 }}>🌍</Typography>
              </View>
              <Typography variant="heading" weight="semiBold" style={styles.emptyTitle}>Find your people</Typography>
              <Typography variant="body" color="secondary" style={styles.emptySub}>
                Search by name or @handle to find and connect with people
              </Typography>
            </View>
          ) : searchResults === undefined ? (
            <ActivityIndicator style={{ marginTop: 40 }} color={Colors[theme].primary} size="large" />
          ) : searchResults.length === 0 ? (
            <View style={styles.empty}>
              <Typography style={{ fontSize: 42 }}>🤷</Typography>
              <Typography variant="body" color="secondary" style={{ marginTop: 12 }}>No one found for "{search}"</Typography>
            </View>
          ) : (
            <FlatList
              data={searchResults}
              keyExtractor={item => item._id}
              keyboardShouldPersistTaps="handled"
              showsVerticalScrollIndicator={false}
              contentContainerStyle={{ paddingBottom: 40 }}
              renderItem={({ item }) => (
                <TouchableOpacity
                  style={[styles.userRow, { borderBottomColor: Colors[theme].border }]}
                  onPress={() => router.push(`/user/${item._id}` as any)}
                  activeOpacity={0.7}
                >
                  <Avatar uri={item.avatarUrl} name={item.name || item.email} size={50} isOnline={item.isOnline} />
                  <View style={styles.userInfo}>
                    <Typography variant="body" weight="semiBold" numberOfLines={1}>{item.name || item.email}</Typography>
                    {item.handle && (
                      <Typography variant="small" color="secondary">@{item.handle}</Typography>
                    )}
                    {item.about ? (
                      <Typography variant="small" color="secondary" numberOfLines={1}>{item.about}</Typography>
                    ) : null}
                  </View>
                  <View style={[styles.viewBtn, { backgroundColor: Colors[theme].surfaceElevated }]}>
                    <Ionicons name="chevron-forward" size={16} color={Colors[theme].primary} />
                  </View>
                </TouchableOpacity>
              )}
            />
          )}
        </View>
      )}

      {/* ─── REQUESTS ────────────────────────────────────────────────────────── */}
      {activeTab === 'requests' && (
        <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.feedContent}>
          {incomingRequests.length === 0 ? (
            <View style={styles.empty}>
              <View style={[styles.emptyIconWrap, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Typography style={{ fontSize: 42 }}>🤝</Typography>
              </View>
              <Typography variant="heading" weight="semiBold" style={styles.emptyTitle}>No requests yet</Typography>
              <Typography variant="body" color="secondary" style={styles.emptySub}>
                When someone sends you a friend request, you'll see it here
              </Typography>
            </View>
          ) : incomingRequests.map((req: any) => (
            <View key={req._id} style={[styles.card, { backgroundColor: Colors[theme].surface }]}>
              <TouchableOpacity style={styles.cardUser} onPress={() => router.push(`/user/${req.sender?._id}` as any)}>
                <Avatar uri={req.sender?.avatarUrl} name={req.sender?.name || 'User'} size={54} isOnline={req.sender?.isOnline} />
                <View style={styles.cardInfo}>
                  <Typography variant="body" weight="semiBold">{req.sender?.name || req.sender?.handle || 'Unknown'}</Typography>
                  {req.sender?.handle && <Typography variant="small" color="secondary">@{req.sender.handle}</Typography>}
                  <Typography variant="small" color="secondary" numberOfLines={1}>{req.sender?.about || 'Available'}</Typography>
                </View>
              </TouchableOpacity>
              <View style={styles.cardActions}>
                <TouchableOpacity
                  style={[styles.actionBtn, { backgroundColor: Colors[theme].primary }]}
                  onPress={async () => { try { await acceptRequest({ fromId: req.fromId as any }); } catch(e: any) { Alert.alert('Error', e.message); } }}
                >
                  <Ionicons name="checkmark" size={16} color="#FFF" />
                  <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>Accept</Typography>
                </TouchableOpacity>
                <TouchableOpacity
                  style={[styles.actionBtn, { backgroundColor: Colors[theme].surfaceHigh }]}
                  onPress={async () => { try { await declineRequest({ fromId: req.fromId as any }); } catch(e: any) { Alert.alert('Error', e.message); } }}
                >
                  <Ionicons name="close" size={16} color={Colors[theme].textSecondary} />
                  <Typography variant="small" style={{ color: Colors[theme].textSecondary }}>Decline</Typography>
                </TouchableOpacity>
              </View>
            </View>
          ))}
        </ScrollView>
      )}

      {/* ─── HYPES ───────────────────────────────────────────────────────────── */}
      {activeTab === 'hypes' && (
        <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.feedContent}>
          {receivedHypes.length === 0 ? (
            <View style={styles.empty}>
              <View style={[styles.emptyIconWrap, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Typography style={{ fontSize: 42 }}>🔥</Typography>
              </View>
              <Typography variant="heading" weight="semiBold" style={styles.emptyTitle}>No hypes yet</Typography>
              <Typography variant="body" color="secondary" style={styles.emptySub}>
                Hype someone first and they might hype you back! Mutual hype = unlock chat ⚡
              </Typography>
            </View>
          ) : receivedHypes.map((h: any) => (
            <HypeCard 
              key={h._id} 
              h={h} 
              theme={theme} 
              router={router} 
              sendHype={sendHype} 
              sendRequest={sendRequest} 
              acceptRequest={acceptRequest} 
            />
          ))}
        </ScrollView>
      )}
    </View>
  );
}

function HypeCard({ h, theme, router, sendHype, sendRequest, acceptRequest }: any) {
  const connectionStatus = useQuery(api.connections.getStatus, { targetId: h.fromId });
  const isFriends = connectionStatus === 'friends';
  const isPendingSent = connectionStatus === 'pending_sent';
  const isPendingReceived = connectionStatus === 'pending_received';

  return (
    <View style={[styles.hypeCard, { backgroundColor: Colors[theme].surface }]}>
      {/* Fire glow border for mutual hype */}
      {h.iHypedBack && (
        <View style={[styles.mutualBanner, { backgroundColor: HYPE_COLOR + '18' }]}>
          <Typography variant="small" style={{ color: HYPE_COLOR }} weight="semiBold">
            🔥 Mutual hype! You can now chat ⚡
          </Typography>
        </View>
      )}
      <TouchableOpacity style={styles.cardUser} onPress={() => router.push(`/user/${h.sender?._id}` as any)}>
        <View style={styles.hypeAvatarWrap}>
          <Avatar uri={h.sender?.avatarUrl} name={h.sender?.name || 'User'} size={54} isOnline={h.sender?.isOnline} />
          <View style={[styles.hypeFire, { backgroundColor: HYPE_COLOR }]}>
            <Typography style={{ fontSize: 12 }}>🔥</Typography>
          </View>
        </View>
        <View style={styles.cardInfo}>
          <Typography variant="body" weight="semiBold">{h.sender?.name || h.sender?.handle || 'Unknown'}</Typography>
          {h.sender?.handle && <Typography variant="small" color="secondary">@{h.sender.handle}</Typography>}
          <Typography variant="small" color="secondary" numberOfLines={1}>{h.sender?.about || 'Available'}</Typography>
        </View>
      </TouchableOpacity>
      <View style={styles.cardActions}>
        {!h.iHypedBack && (
          <TouchableOpacity
            style={[styles.actionBtn, { backgroundColor: HYPE_COLOR }]}
            onPress={async () => { try { await sendHype({ toId: h.fromId as any }); } catch(e: any) { Alert.alert('Error', e.message); } }}
          >
            <Typography style={{ fontSize: 14 }}>🔥</Typography>
            <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>Hype Back</Typography>
          </TouchableOpacity>
        )}
        
        {isFriends ? (
          <TouchableOpacity
            style={[styles.actionBtn, { backgroundColor: Colors[theme].surfaceElevated }]}
            onPress={() => router.push(`/user/${h.sender?._id}` as any)}
          >
            <Ionicons name="chatbubble" size={14} color={Colors[theme].primary} />
            <Typography variant="small" weight="semiBold" style={{ color: Colors[theme].primary }}>Message</Typography>
          </TouchableOpacity>
        ) : isPendingReceived ? (
          <TouchableOpacity
            style={[styles.actionBtn, { backgroundColor: Colors[theme].primary }]}
            onPress={async () => {
              try { await acceptRequest({ fromId: h.fromId as any }); Alert.alert('Accepted!', 'You are now friends 🎉'); }
              catch(e: any) { Alert.alert('Error', e.message); }
            }}
          >
            <Ionicons name="checkmark" size={14} color="#FFF" />
            <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>Accept</Typography>
          </TouchableOpacity>
        ) : isPendingSent ? (
          <TouchableOpacity
            style={[styles.actionBtn, { backgroundColor: Colors[theme].surfaceElevated }]}
            disabled
          >
            <Ionicons name="time" size={14} color={Colors[theme].textSecondary} />
            <Typography variant="small" weight="semiBold" style={{ color: Colors[theme].textSecondary }}>Requested</Typography>
          </TouchableOpacity>
        ) : (
          <TouchableOpacity
            style={[styles.actionBtn, { backgroundColor: Colors[theme].primary }]}
            onPress={async () => {
              try { await sendRequest({ toId: h.fromId as any }); Alert.alert('Sent!', 'Friend request sent 🎉'); }
              catch(e: any) { Alert.alert('Error', e.message); }
            }}
          >
            <Ionicons name="person-add" size={14} color="#FFF" />
            <Typography variant="small" weight="semiBold" style={{ color: '#FFF' }}>Add Friend</Typography>
          </TouchableOpacity>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    paddingHorizontal: 20, paddingBottom: 14,
  },
  tabBar: {
    flexDirection: 'row',
    marginHorizontal: 16,
    marginBottom: 12,
    borderRadius: Radius.xl,
    padding: 4,
    position: 'relative',
    height: 44,
    alignItems: 'center',
  },
  tabIndicator: {
    position: 'absolute',
    width: '31%',
    height: 36,
    borderRadius: Radius.lg,
    zIndex: 0,
  },
  tabBtn: {
    flex: 1, height: 36,
    flexDirection: 'row',
    alignItems: 'center', justifyContent: 'center',
    gap: 4, zIndex: 1,
  },
  tabBadge: {
    minWidth: 16, height: 16, borderRadius: 8,
    paddingHorizontal: 4,
    justifyContent: 'center', alignItems: 'center',
  },
  searchWrapper: { paddingHorizontal: 16, paddingBottom: 8 },
  searchBar: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 14, paddingVertical: 12,
    borderRadius: Radius.xl, gap: 10,
  },
  searchInput: { flex: 1, fontSize: 15 },
  userRow: {
    flexDirection: 'row', alignItems: 'center',
    paddingHorizontal: 20, paddingVertical: 14,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  userInfo: { flex: 1, marginLeft: 14 },
  viewBtn: {
    width: 32, height: 32, borderRadius: 16,
    justifyContent: 'center', alignItems: 'center',
  },
  empty: { flex: 1, alignItems: 'center', paddingTop: 60, paddingHorizontal: 32 },
  emptyIconWrap: {
    width: 90, height: 90, borderRadius: 45,
    justifyContent: 'center', alignItems: 'center',
    marginBottom: 16,
  },
  emptyTitle: { textAlign: 'center', marginBottom: 8 },
  emptySub: { textAlign: 'center', lineHeight: 22 },
  feedContent: { padding: 16, paddingBottom: 60, gap: 12 },
  card: {
    borderRadius: Radius.xl, padding: 16,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.06, shadowRadius: 8, elevation: 2,
  },
  hypeCard: {
    borderRadius: Radius.xl, overflow: 'hidden',
    shadowColor: HYPE_COLOR,
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1, shadowRadius: 8, elevation: 2,
  },
  mutualBanner: {
    paddingHorizontal: 16, paddingVertical: 8,
    alignItems: 'center',
  },
  cardUser: { flexDirection: 'row', alignItems: 'center', padding: 16, paddingBottom: 0 },
  cardInfo: { flex: 1, marginLeft: 14 },
  cardActions: {
    flexDirection: 'row', gap: 8,
    paddingHorizontal: 16, paddingBottom: 16, paddingTop: 12,
    justifyContent: 'flex-end',
  },
  actionBtn: {
    flexDirection: 'row', alignItems: 'center', gap: 6,
    paddingHorizontal: 16, paddingVertical: 9,
    borderRadius: 22,
  },
  hypeAvatarWrap: { position: 'relative' },
  hypeFire: {
    position: 'absolute', bottom: -2, right: -4,
    width: 22, height: 22, borderRadius: 11,
    justifyContent: 'center', alignItems: 'center',
  },
});
