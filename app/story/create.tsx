import {
  View, StyleSheet, TouchableOpacity, TextInput, ScrollView,
  ActivityIndicator, Image, Dimensions, Pressable, Platform,
} from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useState } from 'react';
import { useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import * as ImagePicker from 'expo-image-picker';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';

const { width: SCREEN_WIDTH, height: SCREEN_HEIGHT } = Dimensions.get('window');

const BACKGROUND_COLORS = [
  '#7C3AED', '#EC4899', '#EF4444', '#F97316',
  '#EAB308', '#22C55E', '#06B6D4', '#3B82F6',
  '#8B5CF6', '#1E1E2E', '#0F172A', '#064E3B',
];

type Mode = 'text' | 'image' | 'video';

export default function CreateStoryScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();

  const createStory = useMutation(api.stories.create);
  const generateUploadUrl = useMutation(api.stories.generateUploadUrl);

  const [mode, setMode] = useState<Mode>('text');
  const [storyText, setStoryText] = useState('');
  const [bgColor, setBgColor] = useState(BACKGROUND_COLORS[0]);
  const [mediaUri, setMediaUri] = useState<string | null>(null);
  const [mediaMime, setMediaMime] = useState<string>('image/jpeg');
  const [isPosting, setIsPosting] = useState(false);

  const pickMedia = async (type: 'image' | 'video') => {
    const result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: type === 'image'
        ? ImagePicker.MediaTypeOptions.Images
        : ImagePicker.MediaTypeOptions.Videos,
      quality: 0.85,
      allowsEditing: false,
      videoExportPreset: ImagePicker.VideoExportPreset.H264_1920x1080,
    });
    if (!result.canceled) {
      const asset = result.assets[0];
      const fileName = asset.fileName || asset.uri;
      const ext = fileName.split('.').pop()?.toLowerCase() || '';
      const mimeType = asset.mimeType || '';

      const isMp4 = mimeType === 'video/mp4' || ext === 'mp4';

      if (type === 'video' && !isMp4) {
        Alert.alert('Unsupported Format', 'Only MP4 format video status is supported.');
        return;
      }

      setMediaUri(asset.uri);
      // Determine mime type
      const mime = type === 'video'
        ? 'video/mp4'
        : (ext === 'png' ? 'image/png' : ext === 'gif' ? 'image/gif' : 'image/jpeg');
      setMediaMime(mime);
      setMode(type);
    }
  };

  const handlePost = async () => {
    if (mode === 'text' && !storyText.trim()) {
      Alert.alert('Empty Story', 'Please write something for your story.');
      return;
    }
    if ((mode === 'image' || mode === 'video') && !mediaUri) {
      Alert.alert('No Media', 'Please pick a photo or video.');
      return;
    }
    setIsPosting(true);
    try {
      if (mode === 'text') {
        await createStory({ type: 'text', body: storyText.trim(), backgroundColor: bgColor });
      } else {
        // 1. Get a one-time upload URL from Convex storage
        const uploadUrl = await generateUploadUrl();
        // 2. Fetch the local file as a Blob
        const response = await fetch(mediaUri!);
        const blob = await response.blob();
        // 3. POST the blob to Convex storage
        const uploadResult = await fetch(uploadUrl, {
          method: 'POST',
          headers: { 'Content-Type': mediaMime },
          body: blob,
        });
        const { storageId } = await uploadResult.json();
        // 4. Save the story with the storageId (backend resolves the signed URL)
        await createStory({ type: mode, storageId, backgroundColor: bgColor });
      }
      router.back();
    } catch (e: any) {
      Alert.alert('Error', e.message || 'Failed to post story.');
    } finally {
      setIsPosting(false);
    }
  };

  const canPost = mode === 'text' ? storyText.trim().length > 0 : !!mediaUri;

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { paddingTop: insets.top + 8 }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.headerBtn}>
          <Ionicons name="close" size={26} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="subheading" weight="semiBold">New Story</Typography>
        <TouchableOpacity
          style={[styles.postBtn, { backgroundColor: canPost ? Colors[theme].primary : Colors[theme].surfaceElevated }]}
          onPress={handlePost}
          disabled={!canPost || isPosting}
          activeOpacity={0.8}
        >
          {isPosting
            ? <ActivityIndicator size="small" color="#FFF" />
            : <Typography variant="small" weight="semiBold" style={{ color: canPost ? '#FFF' : Colors[theme].textSecondary }}>Share</Typography>}
        </TouchableOpacity>
      </View>

      {/* Mode Tabs */}
      <View style={[styles.modeTabs, { backgroundColor: Colors[theme].surfaceElevated }]}>
        {(['text', 'image', 'video'] as Mode[]).map((m) => (
          <TouchableOpacity
            key={m}
            style={[styles.modeTab, { backgroundColor: mode === m ? Colors[theme].primary : 'transparent' }]}
            onPress={() => {
              if (m === 'image') { pickMedia('image'); return; }
              if (m === 'video') { pickMedia('video'); return; }
              setMode(m);
            }}
            activeOpacity={0.7}
          >
            <Ionicons
              name={m === 'text' ? 'text' : m === 'image' ? 'image-outline' : 'videocam-outline'}
              size={18}
              color={mode === m ? '#FFF' : Colors[theme].textSecondary}
            />
            <Typography
              variant="small"
              weight="semiBold"
              style={{ marginLeft: 6, color: mode === m ? '#FFF' : Colors[theme].textSecondary }}
            >
              {m.charAt(0).toUpperCase() + m.slice(1)}
            </Typography>
          </TouchableOpacity>
        ))}
      </View>

      {/* Preview / Editor Canvas */}
      <View style={styles.canvas}>
        {mode === 'text' ? (
          <View style={[styles.textCanvas, { backgroundColor: bgColor }]}>
            <TextInput
              style={styles.textInput}
              value={storyText}
              onChangeText={setStoryText}
              placeholder="What's on your mind?"
              placeholderTextColor="rgba(255,255,255,0.5)"
              multiline
              maxLength={300}
              textAlign="center"
              autoFocus
            />
          </View>
        ) : mediaUri ? (
          <View style={[styles.mediaCanvas, { backgroundColor: '#000' }]}>
            <Image source={{ uri: mediaUri }} style={styles.mediaPreview} resizeMode="contain" />
            <TouchableOpacity
              style={styles.changeMediaBtn}
              onPress={() => pickMedia(mode as 'image' | 'video')}
            >
              <Ionicons name="refresh" size={20} color="#FFF" />
            </TouchableOpacity>
          </View>
        ) : (
          <TouchableOpacity
            style={[styles.pickMediaPlaceholder, { backgroundColor: Colors[theme].surfaceElevated }]}
            onPress={() => pickMedia(mode as 'image' | 'video')}
            activeOpacity={0.8}
          >
            <Ionicons
              name={mode === 'image' ? 'image-outline' : 'videocam-outline'}
              size={56}
              color={Colors[theme].primary}
            />
            <Typography variant="body" color="secondary" style={{ marginTop: 16 }}>
              Tap to pick a {mode}
            </Typography>
          </TouchableOpacity>
        )}
      </View>

      {/* Background Color Picker (text mode only) */}
      {mode === 'text' && (
        <View style={styles.colorSection}>
          <Typography variant="caption" color="secondary" style={styles.colorLabel}>
            BACKGROUND
          </Typography>
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.colorRow}>
            {BACKGROUND_COLORS.map((color) => (
              <Pressable
                key={color}
                style={[
                  styles.colorSwatch,
                  { backgroundColor: color },
                  bgColor === color && styles.colorSwatchSelected,
                ]}
                onPress={() => setBgColor(color)}
              />
            ))}
          </ScrollView>
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row', alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16, paddingBottom: 12,
  },
  headerBtn: { padding: 6 },
  postBtn: {
    paddingHorizontal: 18, paddingVertical: 8, borderRadius: 20,
    minWidth: 70, alignItems: 'center',
  },
  modeTabs: {
    flexDirection: 'row', marginHorizontal: 16,
    borderRadius: 16, padding: 4, marginBottom: 16,
  },
  modeTab: {
    flex: 1, flexDirection: 'row', alignItems: 'center',
    justifyContent: 'center', paddingVertical: 10,
    borderRadius: 12,
  },
  canvas: {
    flex: 1, marginHorizontal: 16, marginBottom: 16,
    borderRadius: 24, overflow: 'hidden',
  },
  textCanvas: {
    flex: 1, justifyContent: 'center', alignItems: 'center', padding: 32,
  },
  textInput: {
    color: '#FFF', fontSize: 28, fontWeight: '700',
    textAlign: 'center', width: '100%',
  },
  mediaCanvas: { flex: 1 },
  mediaPreview: { flex: 1 },
  changeMediaBtn: {
    position: 'absolute', top: 16, right: 16,
    backgroundColor: 'rgba(0,0,0,0.5)',
    width: 40, height: 40, borderRadius: 20,
    justifyContent: 'center', alignItems: 'center',
  },
  pickMediaPlaceholder: {
    flex: 1, justifyContent: 'center', alignItems: 'center', borderRadius: 24,
  },
  colorSection: { marginHorizontal: 16, marginBottom: 32 },
  colorLabel: { marginBottom: 10, letterSpacing: 0.5 },
  colorRow: { gap: 10, paddingVertical: 4 },
  colorSwatch: {
    width: 36, height: 36, borderRadius: 18,
  },
  colorSwatchSelected: {
    borderWidth: 3, borderColor: '#FFF',
    transform: [{ scale: 1.15 }],
  },
});
