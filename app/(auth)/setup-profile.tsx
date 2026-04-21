import { View, StyleSheet, KeyboardAvoidingView, Platform, ActivityIndicator, TouchableOpacity, Image } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useEffect } from 'react';
import { Ionicons } from '@expo/vector-icons';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import * as ImagePicker from 'expo-image-picker';
import { useUser } from '@clerk/clerk-expo';

export default function SetupProfileScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [about, setAbout] = useState('Available');
  const [imageUri, setImageUri] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const { user } = useUser();
  
  const updateProfile = useMutation(api.users.updateProfile);
  const generateUploadUrl = useMutation(api.users.generateUploadUrl);

  useEffect(() => {
    if (user?.primaryEmailAddress && !name) {
      setName(user.primaryEmailAddress.emailAddress.split('@')[0]);
    }
  }, [user]);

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
        phone,
        about,
        avatarStorageId 
      });

      router.replace('/(tabs)');
    } catch(err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <KeyboardAvoidingView 
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      <View style={styles.content}>
        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Setup Profile
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Add a photo and your name.
        </Typography>

        <TouchableOpacity style={styles.avatarContainer} onPress={handlePickImage} disabled={loading}>
          {imageUri ? (
            <Image source={{ uri: imageUri }} style={styles.avatarImage} />
          ) : (
            <View style={[styles.avatarPlaceholder, { backgroundColor: Colors[theme].surface, borderColor: Colors[theme].border }]}>
              <Ionicons name="camera" size={32} color={Colors[theme].textSecondary} />
            </View>
          )}
        </TouchableOpacity>

        <Input
          label="Your Name"
          placeholder="e.g. Alice"
          value={name}
          onChangeText={setName}
          editable={!loading}
        />

        <View style={{ marginTop: 12 }} />

        <Input
          label="Phone Number"
          placeholder="98765 43210"
          value={phone}
          onChangeText={setPhone}
          keyboardType="phone-pad"
          editable={!loading}
        />

        <View style={{ marginTop: 12 }} />

        <Input
          label="Bio"
          placeholder="Available"
          value={about}
          onChangeText={setAbout}
          editable={!loading}
        />

        <Button 
          label={loading ? "Saving..." : "Save & Continue"} 
          onPress={handleSave} 
          disabled={name.length < 2 || loading}
          style={styles.button}
        />
      </View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  content: {
    flex: 1,
    padding: 24,
    justifyContent: 'center',
  },
  title: {
    marginBottom: 8,
  },
  subtitle: {
    marginBottom: 32,
  },
  avatarContainer: {
    alignItems: 'center',
    marginBottom: 32,
  },
  avatarImage: {
    width: 100,
    height: 100,
    borderRadius: 50,
  },
  avatarPlaceholder: {
    width: 100,
    height: 100,
    borderRadius: 50,
    borderWidth: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  button: {
    marginTop: 24,
  },
});
