import { View, StyleSheet, TouchableOpacity, Image, TextInput, KeyboardAvoidingView, Platform } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Ionicons } from '@expo/vector-icons';
import { useState } from 'react';

export default function MediaPreviewScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const [caption, setCaption] = useState('');

  return (
    <KeyboardAvoidingView 
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      style={[styles.container, { backgroundColor: '#000' }]} 
    >
      <View style={styles.header}>
        <TouchableOpacity style={styles.closeButton} onPress={() => router.back()}>
          <Ionicons name="close" size={32} color="#FFF" />
        </TouchableOpacity>
      </View>

      <View style={styles.imageContainer}>
        {/* Placeholder image for preview */}
        <View style={styles.placeholderImage}>
          <Ionicons name="image-outline" size={80} color="rgba(255,255,255,0.3)" />
        </View>
      </View>

      <View style={[styles.captionContainer, { backgroundColor: Colors[theme].surface }]}>
        <TextInput
          style={[styles.captionInput, { color: Colors[theme].text }]}
          placeholder="Add a caption..."
          placeholderTextColor={Colors[theme].textSecondary}
          value={caption}
          onChangeText={setCaption}
        />
        <TouchableOpacity 
          style={[styles.sendButton, { backgroundColor: Colors[theme].primary }]}
          onPress={() => router.back()}
        >
          <Ionicons name="send" size={20} color="#FFF" style={{ marginLeft: 4 }} />
        </TouchableOpacity>
      </View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    position: 'absolute',
    top: 60,
    left: 16,
    zIndex: 10,
  },
  closeButton: {
    padding: 8,
  },
  imageContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  placeholderImage: {
    width: '100%',
    height: '60%',
    backgroundColor: '#111',
    justifyContent: 'center',
    alignItems: 'center',
  },
  captionContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 12,
    borderTopLeftRadius: 16,
    borderTopRightRadius: 16,
  },
  captionInput: {
    flex: 1,
    fontSize: 16,
    paddingHorizontal: 16,
    height: 48,
  },
  sendButton: {
    width: 48,
    height: 48,
    borderRadius: 24,
    justifyContent: 'center',
    alignItems: 'center',
    marginLeft: 12,
  },
});
