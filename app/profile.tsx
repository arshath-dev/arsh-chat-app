import { View, StyleSheet, TouchableOpacity, KeyboardAvoidingView, Platform, ScrollView, Image } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useEffect } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { AvatarPickerModal } from '@/components/ui/AvatarPickerModal';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../convex/_generated/api';

const BIO_SUGGESTIONS = [
  "Coffee enthusiast ☕ | Building cool things 🚀",
  "Design is not just how it looks — it's how it works ✨",
  "Travel addict ✈️ | Foodie 🍜 | Living in the moment",
  "Turning ideas into reality, one line at a time 💻",
  "Yoga & mindfulness 🧘 | Spreading good vibes daily",
  "Bookworm 📚 | Amateur photographer 📷 | Dog mom 🐾",
  "Music is my therapy 🎧 | Chasing sunsets 🌅",
  "Investor & entrepreneur 💼 | Always iterating",
  "Weekend hiker ⛰️ | Data nerd 📊 | Chai addict ☕",
];

export default function ProfileScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const me = useQuery(api.users.me);
  const stats = useQuery(api.users.getProfileStats, me?._id ? { userId: me._id } : 'skip');
  const updateProfile = useMutation(api.users.updateProfile);

  const [name, setName] = useState('');
  const [about, setAbout] = useState('');
  const [phone, setPhone] = useState('');
  const [avatarUrl, setAvatarUrl] = useState<string | null>(null);
  const [showAvatarPicker, setShowAvatarPicker] = useState(false);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (me) {
      setName(me.name || '');
      setAbout(me.about || '');
      setPhone(me.phone || '');
      setAvatarUrl(me.avatarUrl || null);
    }
  }, [me]);

  const isDirty =
    name !== (me?.name || '') ||
    about !== (me?.about || '') ||
    phone !== (me?.phone || '') ||
    avatarUrl !== (me?.avatarUrl || null);

  const handleSave = async () => {
    setLoading(true);
    try {
      await updateProfile({
        name,
        about,
        phone,
        avatarUrl: avatarUrl || undefined,
      });
      router.back();
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <KeyboardAvoidingView
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="subheading" weight="semiBold">Profile</Typography>
        <View style={{ width: 44 }} />
      </View>

      <ScrollView showsVerticalScrollIndicator={false} keyboardShouldPersistTaps="handled" contentContainerStyle={styles.scroll}>
        {/* Avatar */}
        <View style={styles.avatarSection}>
          <View style={styles.avatarRing}>
            <LinearGradient
              colors={Colors[theme].gradient}
              start={{ x: 0, y: 0 }}
              end={{ x: 1, y: 1 }}
              style={styles.gradientRing}
            >
              <View style={[styles.avatarInner, { backgroundColor: Colors[theme].background }]}>
                {avatarUrl
                  ? <Image source={{ uri: avatarUrl }} style={{ width: 110, height: 110, borderRadius: 55 }} />
                  : <View style={{ width: 110, height: 110, borderRadius: 55, backgroundColor: Colors[theme].surfaceElevated, justifyContent: 'center', alignItems: 'center' }}>
                      <Ionicons name="person" size={48} color={Colors[theme].textSecondary} />
                    </View>
                }
              </View>
            </LinearGradient>
          </View>
          <TouchableOpacity
            style={[styles.editAvatarButton, { backgroundColor: Colors[theme].primary }]}
            onPress={() => setShowAvatarPicker(true)}
            disabled={loading}
          >
            <Ionicons name="color-palette-outline" size={18} color="#FFF" />
          </TouchableOpacity>
        </View>
        <Typography variant="small" color="secondary" style={styles.avatarHint}>
          Tap the palette to change your avatar
        </Typography>

        {stats && (
          <View style={styles.statsContainer}>
            <TouchableOpacity 
              style={[styles.statBox, { backgroundColor: Colors[theme].surfaceElevated }]}
              onPress={() => router.push(`/stats/${me?._id}?type=friends` as any)}
              activeOpacity={0.7}
            >
              <Typography variant="heading" weight="semiBold" color="primary">{stats.friendsCount}</Typography>
              <Typography variant="caption" color="secondary">Friends</Typography>
            </TouchableOpacity>
            <TouchableOpacity 
              style={[styles.statBox, { backgroundColor: Colors[theme].surfaceElevated }]}
              onPress={() => router.push(`/stats/${me?._id}?type=hypes` as any)}
              activeOpacity={0.7}
            >
              <Typography variant="heading" weight="semiBold" color="primary">{stats.hypesCount}</Typography>
              <Typography variant="caption" color="secondary">Hypes 🔥</Typography>
            </TouchableOpacity>
          </View>
        )}

        <Input label="Name" value={name} onChangeText={setName} editable={!loading && me !== undefined} />
        <View style={{ marginTop: 12 }} />

        <Input label="About" value={about} onChangeText={setAbout} editable={!loading && me !== undefined} />

        {/* Bio suggestions */}
        <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.suggScroll}>
          {BIO_SUGGESTIONS.map((s, i) => (
            <TouchableOpacity
              key={i}
              style={[styles.suggChip, { backgroundColor: Colors[theme].surfaceElevated }]}
              onPress={() => setAbout(s)}
            >
              <Typography variant="small" style={{ color: Colors[theme].text }} numberOfLines={2}>{s}</Typography>
            </TouchableOpacity>
          ))}
        </ScrollView>

        <View style={[styles.infoCard, { backgroundColor: Colors[theme].surfaceElevated }]}>
          <Ionicons name="mail-outline" size={18} color={Colors[theme].primary} style={{ marginRight: 12 }} />
          <View style={{ flex: 1 }}>
            <Typography variant="caption" color="secondary">Email Address</Typography>
            <Typography variant="body" style={{ marginTop: 2 }}>{me?.email || '—'}</Typography>
          </View>
        </View>

        <View style={[styles.infoCard, { backgroundColor: Colors[theme].surfaceElevated }]}>
          <Ionicons name="at" size={18} color={Colors[theme].primary} style={{ marginRight: 12 }} />
          <View style={{ flex: 1 }}>
            <Typography variant="caption" color="secondary">Your Handle (immutable)</Typography>
            <Typography variant="body" style={{ marginTop: 2 }}>
              {me?.handle ? `@${me.handle}` : 'No handle set — contact support'}
            </Typography>
          </View>
          {me?.handle && (
            <View style={[styles.handleBadge, { backgroundColor: Colors[theme].primary + '22' }]}>
              <Typography variant="caption" style={{ color: Colors[theme].primary }}>ID</Typography>
            </View>
          )}
        </View>

        <Input
          label="Phone Number"
          value={phone}
          onChangeText={setPhone}
          keyboardType="phone-pad"
          editable={!loading && me !== undefined}
        />

        <Button
          label={loading ? 'Saving...' : 'Save Changes'}
          onPress={handleSave}
          disabled={loading || me === undefined || !isDirty}
          style={styles.saveButton}
        />
      </ScrollView>

      <AvatarPickerModal
        visible={showAvatarPicker}
        currentAvatar={avatarUrl}
        name={name}
        onSelect={(url) => setAvatarUrl(url)}
        onClose={() => setShowAvatarPicker(false)}
      />
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between',
    paddingHorizontal: 8, paddingTop: 56, paddingBottom: 16,
    shadowColor: '#000', shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.04, shadowRadius: 8, elevation: 2,
  },
  backButton: { padding: 8 },
  scroll: { padding: Spacing.lg, paddingBottom: 48 },
  avatarSection: { alignSelf: 'center', marginBottom: 8, position: 'relative' },
  avatarRing: {},
  gradientRing: {
    width: 120, height: 120, borderRadius: 60,
    justifyContent: 'center', alignItems: 'center', padding: 3,
  },
  avatarInner: { borderRadius: 58, overflow: 'hidden' },
  editAvatarButton: {
    position: 'absolute', bottom: 2, right: 2,
    width: 36, height: 36, borderRadius: 18,
    justifyContent: 'center', alignItems: 'center',
    shadowColor: '#7C3AED', shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.3, shadowRadius: 4, elevation: 4,
  },
  avatarHint: { textAlign: 'center', marginBottom: 28 },
  suggScroll: { marginTop: 4, marginBottom: 16 },
  suggChip: {
    paddingHorizontal: 12, paddingVertical: 8, borderRadius: Radius.md,
    marginRight: 8, maxWidth: 200,
  },
  infoCard: {
    flexDirection: 'row', alignItems: 'center',
    padding: 16, borderRadius: Radius.lg, marginBottom: 12, marginTop: 4,
  },
  handleBadge: {
    paddingHorizontal: 8, paddingVertical: 4, borderRadius: 8,
  },
  saveButton: { marginTop: 16 },
  statsContainer: {
    flexDirection: 'row',
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 24,
    gap: 16,
  },
  statBox: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 12,
    paddingHorizontal: 24,
    borderRadius: 16,
    minWidth: 110,
  },
});
