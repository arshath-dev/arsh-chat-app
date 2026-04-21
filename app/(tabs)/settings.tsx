import { View, StyleSheet, ScrollView, TouchableOpacity, ActivityIndicator, Modal } from 'react-native';
import { useState } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useRouter } from 'expo-router';
import { useAuth } from '@clerk/clerk-expo';
import { useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { Share } from 'react-native';
import * as Linking from 'expo-linking';

export default function SettingsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { signOut } = useAuth();
  
  const me = useQuery(api.users.me);

  const SETTINGS_GROUPS = [
    {
      title: 'GENERAL',
      items: [
        { icon: 'person-outline', label: 'Account', route: '/profile', color: '#7C3AED' },
        { icon: 'notifications-outline', label: 'Notifications', route: '/settings/notifications', color: '#F59E0B' },
        { icon: 'lock-closed-outline', label: 'Privacy', route: '/settings/privacy', color: '#10B981' },
      ],
    },
    {
      title: 'SUPPORT',
      items: [
        { icon: 'share-social-outline', label: 'Invite Friends', route: 'invite', color: '#3B82F6' },
        { icon: 'help-circle-outline', label: 'Help Center', route: '/settings/help', color: '#8B5CF6' },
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
      <View style={styles.header}>
        <Typography variant="title" weight="semiBold">Settings</Typography>
      </View>

      <ScrollView showsVerticalScrollIndicator={false}>
        {/* Profile Card */}
        <TouchableOpacity
          style={[styles.profileCard, { backgroundColor: Colors[theme].surface }]}
          onPress={() => router.push('/profile')}
          activeOpacity={0.8}
        >
          {me === undefined ? (
            <ActivityIndicator size="small" color={Colors[theme].primary} />
          ) : (
            <>
              <Avatar uri={me?.avatarUrl} name={me?.name || me?.email || 'User'} size={60} />
              <View style={styles.profileInfo}>
                <Typography variant="subheading" weight="semiBold">{me?.name || me?.email}</Typography>
                <Typography variant="small" color="secondary" style={{ marginTop: 2 }}>{me?.about || 'Available'}</Typography>
              </View>
              <View style={[styles.chevronCircle, { backgroundColor: Colors[theme].surfaceElevated }]}>
                <Ionicons name="chevron-forward" size={18} color={Colors[theme].primary} />
              </View>
            </>
          )}
        </TouchableOpacity>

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
                <Typography color="surface" weight="semiBold">Log out</Typography>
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
    paddingTop: 60,
    paddingBottom: 12,
  },
  profileCard: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 20,
    padding: 16,
    borderRadius: Radius.xl,
    marginBottom: 8,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.04,
    shadowRadius: 8,
    elevation: 2,
  },
  profileInfo: {
    flex: 1,
    marginLeft: 16,
  },
  chevronCircle: {
    width: 32,
    height: 32,
    borderRadius: 16,
    justifyContent: 'center',
    alignItems: 'center',
  },
  group: {
    marginTop: 20,
  },
  groupTitle: {
    marginLeft: 36,
    marginBottom: 8,
    letterSpacing: 1.5,
  },
  groupCard: {
    marginHorizontal: 20,
    borderRadius: Radius.lg,
    overflow: 'hidden',
  },
  optionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 14,
    paddingHorizontal: 16,
  },
  iconCircle: {
    width: 38,
    height: 38,
    borderRadius: 12,
    justifyContent: 'center',
    alignItems: 'center',
    marginRight: 14,
  },
  optionLabel: {
    flex: 1,
  },
  logoutCard: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    marginHorizontal: 20,
    marginTop: 28,
    padding: 16,
    borderRadius: Radius.lg,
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
