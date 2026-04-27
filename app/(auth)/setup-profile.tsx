import {
  View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity,
  ScrollView, Image, TextInput, ActivityIndicator
} from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
import { useRouter } from 'expo-router';
import { useState, useEffect } from 'react';
import { Ionicons } from '@expo/vector-icons';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { AvatarPickerModal } from '@/components/ui/AvatarPickerModal';
import { useMutation, useQuery } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useUser } from '@clerk/clerk-expo';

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

type Step = 'avatar' | 'identity' | 'handle' | 'done';

export default function SetupProfileScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { user } = useUser();

  const updateProfile = useMutation(api.users.updateProfile);
  const setHandle = useMutation(api.users.setHandle);

  const [step, setStep] = useState<Step>('avatar');
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [about, setAbout] = useState('');
  const [avatarUrl, setAvatarUrl] = useState<string | null>(null);
  const [showAvatarPicker, setShowAvatarPicker] = useState(false);

  // Handle step
  const [handle, setHandle_] = useState('');
  const [handleStatus, setHandleStatus] = useState<
    'idle' | 'checking' | 'available' | 'taken' | 'invalid'
  >('idle');
  const [handleSuggestions, setHandleSuggestions] = useState<string[]>([]);

  const [loading, setLoading] = useState(false);

  // Pre-fill name from auth
  useEffect(() => {
    if (user?.primaryEmailAddress && !name) {
      setName(user.primaryEmailAddress.emailAddress.split('@')[0]);
    }
  }, [user]);

  // Auto-set default avatar from name
  useEffect(() => {
    if (name && !avatarUrl) {
      setAvatarUrl(
        `https://api.dicebear.com/8.x/avataaars/png?seed=${encodeURIComponent(name)}&backgroundColor=b6e3f4,c0aede,d1d4f9,ffd5dc`
      );
    }
  }, [name]);

  // Debounced handle check
  const handleCheck = useQuery(
    api.users.checkHandle,
    handle.length >= 3 ? { handle } : 'skip'
  );

  useEffect(() => {
    if (handle.length < 3) {
      setHandleStatus('idle');
      setHandleSuggestions([]);
      return;
    }
    setHandleStatus('checking');
    if (handleCheck !== undefined) {
      if (!handleCheck.valid) {
        setHandleStatus('invalid');
      } else if (handleCheck.available) {
        setHandleStatus('available');
        setHandleSuggestions([]);
      } else {
        setHandleStatus('taken');
        setHandleSuggestions(handleCheck.suggestions || []);
      }
    }
  }, [handleCheck, handle]);

  const handleSaveAll = async () => {
    if (handleStatus !== 'available') return;
    setLoading(true);
    try {
      await updateProfile({
        name: name.trim(),
        phone,
        about: about.trim() || 'Available',
        avatarUrl: avatarUrl || undefined,
      });
      await setHandle({ handle: handle.toLowerCase().trim() });
      router.replace('/(tabs)');
    } catch (err: any) {
      Alert.alert('Error', err.message || 'Could not save profile');
    } finally {
      setLoading(false);
    }
  };

  // ─── STEP: Choose Avatar ─────────────────────────────────────────────────────
  if (step === 'avatar') {
    return (
      <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
        <ScrollView contentContainerStyle={styles.scroll} keyboardShouldPersistTaps="handled">
          <Typography variant="heading" weight="semiBold" style={styles.title}>Choose your Avatar</Typography>
          <Typography variant="body" color="secondary" style={styles.subtitle}>
            Pick an avatar that represents you. You can change it anytime.
          </Typography>

          <TouchableOpacity style={styles.avatarContainer} onPress={() => setShowAvatarPicker(true)}>
            {avatarUrl
              ? <Image source={{ uri: avatarUrl }} style={styles.avatarImage} />
              : <View style={[styles.avatarPlaceholder, { backgroundColor: Colors[theme].surface, borderColor: Colors[theme].primary }]}>
                  <Ionicons name="person-add-outline" size={40} color={Colors[theme].primary} />
                </View>}
            <View style={[styles.editBadge, { backgroundColor: Colors[theme].primary }]}>
              <Ionicons name="color-palette-outline" size={16} color="#FFF" />
            </View>
          </TouchableOpacity>
          <Typography variant="small" color="secondary" style={styles.hint}>Tap to browse avatars</Typography>

          <Button
            label="Next →"
            onPress={() => setStep('identity')}
            style={styles.button}
            disabled={!avatarUrl}
          />
        </ScrollView>

        <AvatarPickerModal
          visible={showAvatarPicker}
          currentAvatar={avatarUrl}
          name={name}
          onSelect={(url) => setAvatarUrl(url)}
          onClose={() => setShowAvatarPicker(false)}
        />
      </View>
    );
  }

  // ─── STEP: Name & Bio ────────────────────────────────────────────────────────
  if (step === 'identity') {
    return (
      <KeyboardAvoidingView
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
        style={[styles.container, { backgroundColor: Colors[theme].background }]}
      >
        <ScrollView contentContainerStyle={styles.scroll} keyboardShouldPersistTaps="handled">
          <TouchableOpacity onPress={() => setStep('avatar')} style={styles.backRow}>
            <Ionicons name="chevron-back" size={22} color={Colors[theme].primary} />
            <Typography variant="small" color="accent">Back</Typography>
          </TouchableOpacity>

          <Typography variant="heading" weight="semiBold" style={styles.title}>Your Identity</Typography>
          <Typography variant="body" color="secondary" style={styles.subtitle}>
            Your display name is what others see in chats. It doesn't need to be unique.
          </Typography>

          <Input label="Display Name" placeholder="e.g. Arshath" value={name} onChangeText={setName} editable={!loading} />
          <View style={{ marginTop: 12 }} />
          <Input label="Phone Number (optional)" placeholder="98765 43210" value={phone} onChangeText={setPhone} keyboardType="phone-pad" editable={!loading} />
          <View style={{ marginTop: 12 }} />
          <Input label="Bio" placeholder="e.g. Coffee lover ☕ | Building the future 🚀" value={about} onChangeText={setAbout} editable={!loading} />

          <Typography variant="small" weight="semiBold" color="secondary" style={styles.suggLabel}>SUGGESTIONS</Typography>
          <ScrollView horizontal showsHorizontalScrollIndicator={false} style={styles.suggScroll}>
            {BIO_SUGGESTIONS.map((s, i) => (
              <TouchableOpacity key={i} style={[styles.suggChip, { backgroundColor: Colors[theme].surfaceElevated }]} onPress={() => setAbout(s)}>
                <Typography variant="small" style={{ color: Colors[theme].text }} numberOfLines={2}>{s}</Typography>
              </TouchableOpacity>
            ))}
          </ScrollView>

          <Button label="Next →" onPress={() => setStep('handle')} style={styles.button} disabled={name.trim().length < 2} />
        </ScrollView>
      </KeyboardAvoidingView>
    );
  }

  // ─── STEP: Choose Handle ─────────────────────────────────────────────────────
  const handleColor = {
    idle: Colors[theme].textSecondary,
    checking: Colors[theme].textSecondary,
    available: '#22C55E',
    taken: '#EF4444',
    invalid: '#EF4444',
  }[handleStatus];

  const handleMsg = {
    idle: 'Min 3 characters. Letters, numbers, dots, underscores.',
    checking: 'Checking availability...',
    available: '✓ This handle is available!',
    taken: '✗ Already taken. Try a suggestion below.',
    invalid: '✗ Invalid. Use only letters, numbers, dots, underscores (3-20 chars).',
  }[handleStatus];

  return (
    <KeyboardAvoidingView
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      <ScrollView contentContainerStyle={styles.scroll} keyboardShouldPersistTaps="handled">
        <TouchableOpacity onPress={() => setStep('identity')} style={styles.backRow}>
          <Ionicons name="chevron-back" size={22} color={Colors[theme].primary} />
          <Typography variant="small" color="accent">Back</Typography>
        </TouchableOpacity>

        <Typography variant="heading" weight="semiBold" style={styles.title}>Choose your Handle</Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Your handle is your unique ID on the platform. Others use it to find and connect with you. Choose wisely — it can't be changed later.
        </Typography>

        {/* Handle input */}
        <View style={[styles.handleRow, { backgroundColor: Colors[theme].surface, borderColor: handleColor }]}>
          <Typography variant="body" style={{ color: Colors[theme].textSecondary }}>@</Typography>
          <TextInput
            style={[styles.handleInput, { color: Colors[theme].text }]}
            value={handle}
            onChangeText={(t) => setHandle_(t.toLowerCase().replace(/[^a-z0-9._]/g, ''))}
            placeholder="e.g. arsh.dev"
            placeholderTextColor={Colors[theme].textSecondary}
            autoCapitalize="none"
            autoCorrect={false}
            maxLength={20}
          />
          {handleStatus === 'checking' && <ActivityIndicator size="small" color={Colors[theme].primary} />}
          {handleStatus === 'available' && <Ionicons name="checkmark-circle" size={22} color="#22C55E" />}
          {(handleStatus === 'taken' || handleStatus === 'invalid') && <Ionicons name="close-circle" size={22} color="#EF4444" />}
        </View>
        <Typography variant="small" style={[styles.handleMsg, { color: handleColor }]}>{handleMsg}</Typography>

        {/* Suggestions */}
        {handleSuggestions.length > 0 && (
          <View style={styles.suggRow}>
            {handleSuggestions.map((s) => (
              <TouchableOpacity
                key={s}
                style={[styles.suggChipSm, { backgroundColor: Colors[theme].surfaceElevated }]}
                onPress={() => setHandle_(s)}
              >
                <Typography variant="small" style={{ color: Colors[theme].primary }}>@{s}</Typography>
              </TouchableOpacity>
            ))}
          </View>
        )}

        <Button
          label={loading ? 'Creating your profile...' : 'Create Profile 🎉'}
          onPress={handleSaveAll}
          disabled={handleStatus !== 'available' || loading}
          style={styles.button}
        />
      </ScrollView>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  scroll: { padding: 24, paddingTop: 64, paddingBottom: 48 },
  title: { marginBottom: 8 },
  subtitle: { marginBottom: 28 },
  backRow: { flexDirection: 'row', alignItems: 'center', marginBottom: 24, gap: 4 },
  avatarContainer: { alignSelf: 'center', marginBottom: 8, position: 'relative' },
  avatarImage: { width: 120, height: 120, borderRadius: 60 },
  avatarPlaceholder: {
    width: 120, height: 120, borderRadius: 60, borderWidth: 2,
    justifyContent: 'center', alignItems: 'center',
  },
  editBadge: {
    position: 'absolute', bottom: 0, right: 0,
    width: 32, height: 32, borderRadius: 16,
    justifyContent: 'center', alignItems: 'center',
  },
  hint: { textAlign: 'center', marginBottom: 32 },
  handleRow: {
    flexDirection: 'row', alignItems: 'center', gap: 8,
    borderWidth: 2, borderRadius: Radius.md,
    paddingHorizontal: 14, paddingVertical: 12,
  },
  handleInput: { flex: 1, fontSize: 18, letterSpacing: 0.5 },
  handleMsg: { marginTop: 8, marginBottom: 8 },
  suggRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginBottom: 16 },
  suggChipSm: { paddingHorizontal: 12, paddingVertical: 6, borderRadius: 20 },
  suggLabel: { marginTop: 12, marginBottom: 8, letterSpacing: 0.5 },
  suggScroll: { marginBottom: 8 },
  suggChip: { paddingHorizontal: 12, paddingVertical: 8, borderRadius: Radius.md, marginRight: 8, maxWidth: 200 },
  button: { marginTop: 24 },
});
