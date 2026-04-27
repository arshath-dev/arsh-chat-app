import { View, StyleSheet, ScrollView, TouchableOpacity, ActivityIndicator, Modal, Share } from 'react-native';
import { useState } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useAuth } from '@clerk/clerk-expo';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';
import * as Linking from 'expo-linking';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

export default function SettingsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { signOut } = useAuth();
  const insets = useSafeAreaInsets();
  const me = useQuery(api.users.me);
  const friends = useQuery(api.connections.listFriends);
  const hypes = useQuery(api.hypes.listReceivedHypes);

  const SETTINGS_GROUPS = [
    {
      title: 'ACCOUNT',
      items: [
        { icon: 'person-outline',        label: 'Edit Profile',      route: '/profile',               color: '#7C3AED' },
        { icon: 'notifications-outline', label: 'Notifications',     route: '/settings/notifications', color: '#FF6B35' },
        { icon: 'lock-closed-outline',   label: 'Privacy',           route: '/settings/privacy',       color: '#10D98D' },
      ],
    },
    {
      title: 'SOCIAL',
      items: [
        { icon: 'star-outline',   label: 'Favourites',    route: '/settings/favorites', color: '#FFD93D' },
        { icon: 'ban-outline',    label: 'Blocked Users', route: '/settings/blocked',   color: '#FF4D6D' },
      ],
    },
    {
      title: 'APPEARANCE',
      items: [
        { icon: 'text-outline',          label: 'Text Size',         route: '/settings/appearance',    color: '#00D1FF' },
      ],
    },
    {
      title: 'MORE',
      items: [
        { icon: 'share-social-outline',  label: 'Invite Friends', route: 'invite',            color: '#2D9CDB' },
        { icon: 'help-circle-outline',   label: 'Help Center',    route: '/settings/help',    color: '#A78BFA' },
      ],
    },
  ];

  const [logoutModalVisible, setLogoutModalVisible] = useState(false);

  const handleLogout = () => {
    setLogoutModalVisible(true);
  };

  const confirmLogout = async () => {
    setLogoutModalVisible(false);
    await signOut();
  };

  const handleInvite = async () => {
    if (!me) return;
    try {
      const inviteUrl = Linking.createURL(`/invite/${me._id}`);
      await Share.share({
        message: `Hey! Join me on Arsh. Tap this link to chat safely: ${inviteUrl}`,
      });
    } catch (error) {
      console.error(error);
    }
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { paddingTop: insets.top + 12 }]}>
        <Typography variant="title" weight="semiBold">You</Typography>
        <Typography variant="small" color="secondary">Manage your account & preferences</Typography>
      </View>

      <ScrollView showsVerticalScrollIndicator={false}>
        {/* Gradient Profile Card */}
        <TouchableOpacity
          style={styles.profileCard}
          onPress={() => router.push('/profile')}
          activeOpacity={0.9}
        >
          <LinearGradient
            colors={Colors[theme].gradient}
            start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }}
            style={styles.profileGradient}
          >
            {me === undefined ? (
              <ActivityIndicator size="large" color="#FFF" />
            ) : (
              <>
                <Avatar uri={me?.avatarUrl} name={me?.name || me?.email || 'User'} size={72} showRing />
                <View style={styles.profileInfo}>
                  <Typography variant="subheading" weight="semiBold" color="white">
                    {me?.name || me?.email}
                  </Typography>
                  {me?.handle && (
                    <View style={styles.handlePill}>
                      <Typography variant="small" style={{ color: 'rgba(255,255,255,0.9)' }}>@{me.handle}</Typography>
                    </View>
                  )}
                  <Typography variant="small" style={{ color: 'rgba(255,255,255,0.75)', marginTop: 4 }} numberOfLines={1}>
                    {me?.about || 'Tap to edit profile'}
                  </Typography>
                </View>
                <View style={styles.editIcon}>
                  <Ionicons name="pencil" size={16} color="rgba(255,255,255,0.85)" />
                </View>
              </>
            )}
          </LinearGradient>
        </TouchableOpacity>

        {/* Stats Row */}
        <View style={styles.statsContainer}>
          <TouchableOpacity style={[styles.statBox, { backgroundColor: Colors[theme].surface }]} onPress={() => router.push('/settings/friends' as any)} activeOpacity={0.7}>
            <Typography variant="heading" weight="semiBold">{friends?.length || 0}</Typography>
            <Typography variant="caption" color="secondary" style={{ marginTop: 2 }}>Friends</Typography>
          </TouchableOpacity>
          <View style={{ width: 12 }} />
          <TouchableOpacity style={[styles.statBox, { backgroundColor: Colors[theme].surface }]} onPress={() => router.push('/settings/hypes' as any)} activeOpacity={0.7}>
            <Typography variant="heading" weight="semiBold">{hypes?.length || 0}</Typography>
            <Typography variant="caption" color="secondary" style={{ marginTop: 2 }}>Hypes</Typography>
          </TouchableOpacity>
        </View>

        {/* Setting Groups */}
        {SETTINGS_GROUPS.map((group, gi) => (
          <View key={gi} style={styles.group}>
            <Typography variant="caption" weight="semiBold" color="secondary" style={styles.groupTitle}>
              {group.title}
            </Typography>
            <View style={[styles.groupCard, { backgroundColor: Colors[theme].surface }]}>
              {group.items.map((opt, i) => (
                <TouchableOpacity
                  key={i}
                  style={[
                    styles.optionRow,
                    i < group.items.length - 1 && { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border },
                  ]}
                  onPress={() => {
                    if (opt.route === '/profile') router.push('/profile');
                    else if (opt.route === 'invite') handleInvite();
                    else router.push(opt.route as any);
                  }}
                  activeOpacity={0.7}
                >
                  <View style={[styles.iconCircle, { backgroundColor: opt.color + '18' }]}>
                    <Ionicons name={opt.icon as any} size={20} color={opt.color} />
                  </View>
                  <Typography variant="body" style={styles.optionLabel}>{opt.label}</Typography>
                  <Ionicons name="chevron-forward" size={18} color={Colors[theme].icon} />
                </TouchableOpacity>
              ))}
            </View>
          </View>
        ))}

        {/* Logout */}
        <TouchableOpacity
          style={[styles.logoutCard, { backgroundColor: Colors[theme].error + '0D' }]}
          onPress={handleLogout}
          activeOpacity={0.7}
        >
          <Ionicons name="log-out-outline" size={22} color={Colors[theme].error} />
          <Typography variant="body" weight="semiBold" color="error" style={{ marginLeft: 10 }}>
            Logout
          </Typography>
        </TouchableOpacity>

        <View style={{ height: 40 }} />
      </ScrollView>

      {/* Logout Confirmation Modal */}
      <Modal
        visible={logoutModalVisible}
        transparent={true}
        animationType="fade"
      >
        <View style={styles.modalBg}>
          <View style={[styles.modalBox, { backgroundColor: Colors[theme].surface }]}>
            <Typography variant="heading" weight="semiBold">Log out</Typography>
            <Typography variant="body" color="secondary" style={styles.modalSub}>
              Are you sure you want to log out of your account?
            </Typography>
            <View style={styles.modalActions}>
              <TouchableOpacity
                style={[styles.modalBtnCancel, { backgroundColor: Colors[theme].inputBg }]}
                onPress={() => setLogoutModalVisible(false)}
              >
                <Typography color="primary" weight="semiBold">Cancel</Typography>
              </TouchableOpacity>
              <TouchableOpacity
                style={[styles.modalBtnConfirm, { backgroundColor: Colors[theme].error }]}
                onPress={confirmLogout}
              >
                <Typography color="white" weight="semiBold">Log out</Typography>
              </TouchableOpacity>
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    paddingHorizontal: 20,
    paddingBottom: 12,
  },
  profileCard: {
    marginHorizontal: 20,
    marginBottom: 20,
    borderRadius: Radius.xl,
    overflow: 'hidden',
    shadowColor: '#FF6B35',
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.25,
    shadowRadius: 16,
    elevation: 8,
  },
  profileGradient: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 20,
  },
  profileInfo: {
    flex: 1,
    marginLeft: 16,
  },
  statsContainer: {
    flexDirection: 'row',
    marginHorizontal: 20,
    marginBottom: 24,
  },
  statBox: {
    flex: 1,
    borderRadius: Radius.xl,
    padding: 16,
    alignItems: 'center',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.05,
    shadowRadius: 12,
    elevation: 2,
  },
  handlePill: {
    marginTop: 4,
    backgroundColor: 'rgba(255,255,255,0.2)',
    alignSelf: 'flex-start',
    paddingHorizontal: 10, paddingVertical: 3,
    borderRadius: 20,
  },
  editIcon: {
    width: 32, height: 32, borderRadius: 16,
    backgroundColor: 'rgba(255,255,255,0.2)',
    justifyContent: 'center', alignItems: 'center',
  },
  chevronCircle: {
    width: 32, height: 32, borderRadius: 16,
    justifyContent: 'center', alignItems: 'center',
  },
  group: { marginBottom: 8 },
  groupTitle: {
    marginLeft: 28, marginBottom: 8,
    letterSpacing: 1.2, fontSize: 10,
  },
  groupCard: {
    marginHorizontal: 16,
    borderRadius: Radius.xl,
    overflow: 'hidden',
  },
  optionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 15,
    paddingHorizontal: 16,
  },
  iconCircle: {
    width: 40, height: 40, borderRadius: 14,
    justifyContent: 'center', alignItems: 'center',
    marginRight: 14,
  },
  optionLabel: { flex: 1 },
  logoutCard: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    marginHorizontal: 16,
    marginTop: 24,
    padding: 16,
    borderRadius: Radius.xl,
  },
  modalBg: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.5)',
    justifyContent: 'center',
    alignItems: 'center',
    padding: 24,
  },
  modalBox: {
    width: '100%',
    borderRadius: Radius.xl,
    padding: 24,
    alignItems: 'center',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.1,
    shadowRadius: 12,
    elevation: 10,
  },
  modalSub: {
    marginTop: 8,
    textAlign: 'center',
    marginBottom: 24,
  },
  modalActions: {
    flexDirection: 'row',
    gap: 12,
    width: '100%',
  },
  modalBtnCancel: {
    flex: 1,
    paddingVertical: 14,
    borderRadius: Radius.md,
    alignItems: 'center',
  },
  modalBtnConfirm: {
    flex: 1,
    paddingVertical: 14,
    borderRadius: Radius.md,
    alignItems: 'center',
  },
});
