import { View, StyleSheet, TouchableOpacity, KeyboardAvoidingView, Platform, ActivityIndicator } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useEffect } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../convex/_generated/api';
import * as ImagePicker from 'expo-image-picker';

export default function ProfileScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  
  const me = useQuery(api.users.me);
  const updateProfile = useMutation(api.users.updateProfile);
  const generateUploadUrl = useMutation(api.users.generateUploadUrl);

  const [name, setName] = useState('');
  const [about, setAbout] = useState('');
  const [imageUri, setImageUri] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (me) {
      setName(me.name || '');
      setAbout(me.about || '');
    }
  }, [me]);

  const handlePickImage = async () => {
    let result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: ['images'],
      allowsEditing: true,
      aspect: [1, 1],
      quality: 0.8,
    });

    if (!result.canceled) {
      setImageUri(result.assets[0].uri);
    }
  };

  const handleSave = async () => {
    setLoading(true);
    try {
      let avatarStorageId = undefined;

      if (imageUri) {
        const uploadUrl = await generateUploadUrl();
        const response = await fetch(imageUri);
        const blob = await response.blob();
        
        const result = await fetch(uploadUrl, {
          method: "POST",
          headers: { "Content-Type": blob.type },
          body: blob,
        });
        const { storageId } = await result.json();
        avatarStorageId = storageId;
      }

      await updateProfile({ 
        name, 
        about,
        avatarStorageId 
      });

      router.back();
    } catch(err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <KeyboardAvoidingView 
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="subheading" weight="semiBold">Profile</Typography>
        <View style={{ width: 44 }} />
      </View>

      <View style={styles.content}>
        {/* Avatar with gradient ring */}
        <View style={styles.avatarSection}>
          <View style={styles.avatarRing}>
            <LinearGradient
              colors={Colors[theme].gradient}
              start={{ x: 0, y: 0 }}
              end={{ x: 1, y: 1 }}
              style={styles.gradientRing}
            >
              <View style={[styles.avatarInner, { backgroundColor: Colors[theme].background }]}>
                <Avatar uri={imageUri || me?.avatarUrl} name={name || me?.email} size={110} />
              </View>
            </LinearGradient>
          </View>
          <TouchableOpacity 
            style={[styles.editAvatarButton, { backgroundColor: Colors[theme].primary }]}
            onPress={handlePickImage}
            disabled={loading}
          >
            <Ionicons name="camera" size={18} color="#FFF" />
          </TouchableOpacity>
        </View>

        <Input
          label="Name"
          value={name}
          onChangeText={setName}
          editable={!loading && me !== undefined}
        />
        
        <Input
          label="About"
          value={about}
          onChangeText={setAbout}
          editable={!loading && me !== undefined}
        />
        
        <View style={[styles.infoCard, { backgroundColor: Colors[theme].surfaceElevated }]}>
          <Ionicons name="mail-outline" size={18} color={Colors[theme].primary} style={{ marginRight: 12 }} />
          <View>
            <Typography variant="caption" color="secondary">Email Address</Typography>
            <Typography variant="body" style={{ marginTop: 2 }}>{me?.email || '—'}</Typography>
          </View>
        </View>
        
        {me?.phone && (
          <View style={[styles.infoCard, { backgroundColor: Colors[theme].surfaceElevated }]}>
            <Ionicons name="call-outline" size={18} color={Colors[theme].primary} style={{ marginRight: 12 }} />
            <View>
              <Typography variant="caption" color="secondary">Phone</Typography>
              <Typography variant="body" style={{ marginTop: 2 }}>+{me.phone}</Typography>
            </View>
          </View>
        )}

        <Button 
          label={loading ? "Saving..." : "Save Changes"} 
          onPress={handleSave} 
          disabled={loading || me === undefined || (name === me?.name && about === me?.about && !imageUri)}
          style={styles.saveButton}
        />
      </View>
    </KeyboardAvoidingView>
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
    paddingHorizontal: 8,
    paddingTop: 56,
    paddingBottom: 16,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.04,
    shadowRadius: 8,
    elevation: 2,
  },
  backButton: {
    padding: 8,
  },
  content: {
    padding: Spacing.lg,
  },
  avatarSection: {
    alignSelf: 'center',
    marginBottom: 32,
    position: 'relative',
  },
  avatarRing: {},
  gradientRing: {
    width: 120,
    height: 120,
    borderRadius: 60,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 3,
  },
  avatarInner: {
    borderRadius: 58,
    overflow: 'hidden',
  },
  editAvatarButton: {
    position: 'absolute',
    bottom: 2,
    right: 2,
    width: 36,
    height: 36,
    borderRadius: 18,
    justifyContent: 'center',
    alignItems: 'center',
    shadowColor: '#7C3AED',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.3,
    shadowRadius: 4,
    elevation: 4,
  },
  infoCard: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 16,
    borderRadius: Radius.lg,
    marginBottom: 12,
  },
  saveButton: {
    marginTop: 16,
  },
});
