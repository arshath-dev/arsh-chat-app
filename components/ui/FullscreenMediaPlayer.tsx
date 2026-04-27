import React, { useState, useEffect } from 'react';
import { View, StyleSheet, Modal, FlatList, ScrollView, Image, TouchableOpacity, ActivityIndicator, Dimensions } from 'react-native';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useVideoPlayer, VideoView } from 'expo-video';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Paths } from 'expo-file-system';
import { downloadAsync } from 'expo-file-system/legacy';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';

// ─── Isolated video component so useVideoPlayer is always called unconditionally
function FullscreenVideo({ uri, isActive }: { uri: string; isActive: boolean }) {
  const player = useVideoPlayer(uri, (p) => {
    p.loop = false;
    if (isActive) p.play();
    else p.pause();
  });

  useEffect(() => {
    if (isActive) player.play();
    else player.pause();
  }, [isActive]);

  return (
    <VideoView
      player={player}
      style={{ width: SCREEN_WIDTH, height: SCREEN_HEIGHT }}
      contentFit="contain"
      nativeControls
    />
  );
}

const { width: SCREEN_WIDTH, height: SCREEN_HEIGHT } = Dimensions.get('window');

export interface MediaItem {
  _id: string;
  type: 'image' | 'video' | string;
  mediaUrl?: string | null;
  body?: string;
  _creationTime?: number;
  isMe?: boolean;
  senderName?: string;
}

interface FullscreenMediaPlayerProps {
  visible: boolean;
  mediaList: MediaItem[];
  initialIndex: number;
  onClose: () => void;
}

export function FullscreenMediaPlayer({ visible, mediaList, initialIndex, onClose }: FullscreenMediaPlayerProps) {
  const insets = useSafeAreaInsets();
  const theme = useColorScheme() ?? 'light';
  const [activeIndex, setActiveIndex] = useState(initialIndex);
  const [isSavingGallery, setIsSavingGallery] = useState(false);

  // Update active index when visible or initialIndex changes
  React.useEffect(() => {
    if (visible) {
      setActiveIndex(initialIndex);
    }
  }, [visible, initialIndex]);

  const saveCurrentMediaToGallery = async (url: string, isVideo: boolean) => {
    try {
      setIsSavingGallery(true);
      let MediaLibrary;
      try {
        MediaLibrary = require('expo-media-library');
      } catch (err) {
        Alert.alert("Notice", "Gallery save requires a native app rebuild.");
        return;
      }
      
      const { status } = await MediaLibrary.requestPermissionsAsync();
      if (status !== 'granted') {
        Alert.alert("Permission Required", "Need gallery permissions to save media.");
        return;
      }
      const extension = isVideo ? '.mp4' : '.jpg';
      const fileUri = Paths.cache.uri + 'temp_media_' + Date.now() + extension;
      
      await downloadAsync(url, fileUri);
      await MediaLibrary.saveToLibraryAsync(fileUri);
      Alert.alert("Success", "Saved to gallery!");
    } catch (e) {
      console.error(e);
      Alert.alert("Error", "Could not save to gallery. Ensure you have the latest native build.");
    } finally {
      setIsSavingGallery(false);
    }
  };

  const currentItem = mediaList[activeIndex];

  const handleScroll = (event: any) => {
    const x = event.nativeEvent.contentOffset.x;
    const index = Math.round(x / SCREEN_WIDTH);
    if (index !== activeIndex && index >= 0 && index < mediaList.length) {
      setActiveIndex(index);
    }
  };

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <View style={styles.fullscreenModalBg}>
        <FlatList
          data={mediaList}
          keyExtractor={m => m._id}
          horizontal
          pagingEnabled
          showsHorizontalScrollIndicator={false}
          initialScrollIndex={initialIndex >= 0 && initialIndex < mediaList.length ? initialIndex : 0}
          onMomentumScrollEnd={handleScroll}
          getItemLayout={(data, index) => ({ length: SCREEN_WIDTH, offset: SCREEN_WIDTH * index, index })}
          renderItem={({ item, index }) => (
            <View style={{ width: SCREEN_WIDTH, height: SCREEN_HEIGHT, justifyContent: 'center', alignItems: 'center' }}>
              {item.type === 'image' && item.mediaUrl && (
                <ScrollView 
                  contentContainerStyle={{ flexGrow: 1, justifyContent: 'center', alignItems: 'center' }} 
                  maximumZoomScale={3} 
                  minimumZoomScale={1} 
                  centerContent 
                  showsVerticalScrollIndicator={false} 
                  showsHorizontalScrollIndicator={false}
                >
                  <Image source={{ uri: item.mediaUrl }} style={{ width: SCREEN_WIDTH, height: SCREEN_HEIGHT }} resizeMode="contain" />
                </ScrollView>
              )}
              {item.type === 'video' && item.mediaUrl && (
                <FullscreenVideo uri={item.mediaUrl} isActive={activeIndex === index} />
              )}
              {item.body ? (
                <View style={[styles.captionOverlay, { paddingBottom: insets.bottom + 20 }]}>
                  <Typography variant="body" style={{ color: '#FFFFFF' }} numberOfLines={3}>{item.body}</Typography>
                  {item._creationTime && (
                    <Typography variant="caption" style={{ color: 'rgba(255,255,255,0.6)', marginTop: 4 }}>
                      {new Date(item._creationTime).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </Typography>
                  )}
                </View>
              ) : null}
            </View>
          )}
        />

        <View style={[styles.header, { paddingTop: insets.top + 16 }]}>
          <TouchableOpacity onPress={onClose} style={styles.backButton}>
             <Ionicons name="arrow-back" size={28} color="#FFFFFF" />
             <View style={{ marginLeft: 12 }}>
               <Typography variant="body" weight="semiBold" style={{ color: '#FFFFFF' }}>
                  {currentItem?.isMe ? 'You' : (currentItem?.senderName || 'Media')}
               </Typography>
               <Typography variant="caption" style={{ color: 'rgba(255,255,255,0.6)' }}>
                  {currentItem?._creationTime 
                    ? new Date(currentItem._creationTime).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) 
                    : ''}
               </Typography>
             </View>
          </TouchableOpacity>
          <TouchableOpacity 
            onPress={() => {
              if (currentItem?.mediaUrl) saveCurrentMediaToGallery(currentItem.mediaUrl, currentItem.type === 'video');
            }} 
            style={styles.saveButton} 
            disabled={isSavingGallery || !currentItem?.mediaUrl}
          >
             {isSavingGallery ? <ActivityIndicator size="small" color={Colors[theme].primary} /> : <Ionicons name="download-outline" size={26} color={Colors[theme].primary} />}
          </TouchableOpacity>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  fullscreenModalBg: {
    flex: 1,
    backgroundColor: '#000000',
  },
  header: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    flexDirection: 'row',
    alignItems: 'flex-start',
    justifyContent: 'space-between',
    paddingHorizontal: 20,
    paddingBottom: 20,
    backgroundColor: 'rgba(0,0,0,0.5)',
  },
  backButton: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  saveButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    backgroundColor: 'rgba(255,255,255,0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  captionOverlay: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    backgroundColor: 'rgba(0,0,0,0.6)',
    paddingHorizontal: 20,
    paddingTop: 16,
  },
});
