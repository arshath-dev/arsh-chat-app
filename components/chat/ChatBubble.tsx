import { View, StyleSheet, Image, TouchableOpacity, Modal, SafeAreaView, ActivityIndicator } from 'react-native';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useState, useEffect } from 'react';
import { Audio, Video, ResizeMode } from 'expo-av';
import * as FileSystem from 'expo-file-system/legacy';
import * as Sharing from 'expo-sharing';

interface ChatBubbleProps {
  message: string;
  mediaUrl?: string | null;
  type?: 'text' | 'image' | 'video' | 'audio' | 'document';
  timestamp: string;
  isSender: boolean;
  status?: 'sent' | 'delivered' | 'read';
}

export function ChatBubble({ message, mediaUrl, type = 'text', timestamp, isSender, status }: ChatBubbleProps) {
  const theme = useColorScheme() ?? 'light';
  
  const [sound, setSound] = useState<Audio.Sound | null>(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const [duration, setDuration] = useState(0);
  const [position, setPosition] = useState(0);
  
  const [isFullscreen, setIsFullscreen] = useState(false);
  const [isDownloading, setIsDownloading] = useState(false);

  useEffect(() => {
    return sound ? () => { sound.unloadAsync(); } : undefined;
  }, [sound]);

  const togglePlayback = async () => {
    if (!mediaUrl) return;

    try {
      // Configure the audio session BEFORE any playback attempt.
      await Audio.setAudioModeAsync({
        allowsRecordingIOS: false,
        playsInSilentModeIOS: true,
        staysActiveInBackground: false,
        playThroughEarpieceAndroid: false,
      });

      if (sound) {
        if (isPlaying) {
          await sound.pauseAsync();
        } else {
          if (position >= duration && duration > 0) {
            await sound.playFromPositionAsync(0);
          } else {
            await sound.playAsync();
          }
        }
      } else {
        const { sound: newSound } = await Audio.Sound.createAsync(
          { uri: mediaUrl },
          { shouldPlay: false, volume: 1.0 },
          (status) => {
            if (status.isLoaded) {
              setIsPlaying(status.isPlaying);
              setDuration(status.durationMillis || 0);
              setPosition(status.positionMillis || 0);
              if (status.didJustFinish) {
                setIsPlaying(false);
              }
            }
          }
        );
        setSound(newSound);
        // Now that the sound object is ready, request focus & start playing.
        await newSound.playAsync();
      }
    } catch (error) {
      console.error("Audio playback error:", error);
      setIsPlaying(false);
    }
  };

  const backgroundColor = isSender ? Colors[theme].bubbleSender : Colors[theme].bubbleReceiver;
  const textColor = isSender ? 'white' : 'primary';
  const playerColor = isSender ? '#FFFFFF' : Colors[theme].text;

  const renderContent = () => {
    if (type === 'audio' && mediaUrl) {
      const prog = duration > 0 ? (position / duration) * 100 : 0;
      return (
        <View style={styles.audioContainer}>
          <TouchableOpacity onPress={togglePlayback}>
            <Ionicons name={isPlaying ? "pause" : "play"} size={28} color={playerColor} />
          </TouchableOpacity>
          <View style={styles.audioWaveContainer}>
            <View style={[styles.audioWaveBase, { backgroundColor: isSender ? 'rgba(255,255,255,0.3)' : Colors[theme].border }]} />
            <View style={[styles.audioProgBar, { width: `${prog}%`, backgroundColor: playerColor }]} />
          </View>
        </View>
      );
    }
    
    if (type === 'document' && mediaUrl) {
      const handleDocumentOpen = async () => {
        try {
          setIsDownloading(true);
          const filename = message || 'downloaded_document.pdf';
          const safeFilename = filename.replace(/[\s/\\:*?"<>|]/g, '_');
          const fileUri = (FileSystem.documentDirectory ?? FileSystem.cacheDirectory ?? '') + safeFilename;
          const { uri } = await FileSystem.downloadAsync(mediaUrl, fileUri);
          await Sharing.shareAsync(uri);
          setIsDownloading(false);
        } catch (e) {
           console.error("Failed to download", e);
           setIsDownloading(false);
        }
      };

      return (
        <TouchableOpacity style={styles.documentContainer} onPress={handleDocumentOpen} disabled={isDownloading}>
          <Ionicons name="document-text" size={32} color={playerColor} />
          <View style={styles.documentInfo}>
            <Typography variant="body" color={textColor} style={[styles.documentName, { color: isSender ? '#FFFFFF' : Colors[theme].text }]} numberOfLines={1}>
              {message || 'Document'}
            </Typography>
            <Typography variant="small" style={{ color: isSender ? 'rgba(255,255,255,0.7)' : Colors[theme].textSecondary }}>
              {isDownloading ? 'Downloading...' : 'Tap to view'}
            </Typography>
          </View>
          {isDownloading ? (
             <ActivityIndicator size="small" color={playerColor} />
          ) : (
             <Ionicons name="download-outline" size={24} color={playerColor} />
          )}
        </TouchableOpacity>
      );
    }
    
    return (
      <View>
        {mediaUrl && (type === 'image' || type === 'video') && (
          <TouchableOpacity onPress={() => setIsFullscreen(true)} activeOpacity={0.85}>
            {type === 'image' ? (
              <Image 
                source={{ uri: mediaUrl }}
                style={{ width: 220, height: 220, borderRadius: 4, marginBottom: message ? 8 : 0 }}
                resizeMode="cover"
              />
            ) : (
              <View style={[styles.videoThumbnail, { marginBottom: message ? 8 : 0 }]}>
                 <Video
                   source={{ uri: mediaUrl }}
                   style={StyleSheet.absoluteFill}
                   resizeMode={ResizeMode.COVER}
                   shouldPlay={false}
                   isMuted={true}
                 />
                 <View style={styles.videoPlayOverlay}>
                   <Ionicons name="play-circle" size={48} color="#FFFFFF" />
                 </View>
              </View>
            )}
          </TouchableOpacity>
        )}
        
        {message && type !== 'document' ? (
          <Typography 
            variant="body" 
            color={textColor} 
            style={{ color: isSender ? '#FFFFFF' : Colors[theme].text }}
          >
            {message}
          </Typography>
        ) : null}
      </View>
    );
  };

  return (
    <>
      <View style={[styles.container, isSender ? styles.senderRow : styles.receiverRow]}>
        <View style={[styles.bubble, { backgroundColor }, isSender ? styles.senderBubble : styles.receiverBubble]}>
          {renderContent()}

          <View style={styles.footer}>
            <Typography 
              variant="small" 
              style={[styles.timestamp, { color: isSender ? 'rgba(255,255,255,0.7)' : Colors[theme].textSecondary }]}
            >
              {timestamp}
            </Typography>
            
            {isSender && status && (
              <Ionicons 
                name={status === 'sent' ? 'checkmark' : 'checkmark-done'} 
                size={14} 
                color={status === 'read' ? '#60A5FA' : 'rgba(255,255,255,0.7)'} 
                style={styles.statusIcon}
              />
            )}
          </View>
        </View>
      </View>

      <Modal visible={isFullscreen} transparent={true} animationType="fade" onRequestClose={() => setIsFullscreen(false)}>
        <View style={styles.fullscreenModal}>
          <SafeAreaView style={{ flex: 1 }}>
            <View style={styles.modalHeader}>
              <TouchableOpacity onPress={() => setIsFullscreen(false)} style={styles.closeButton}>
                 <Ionicons name="close" size={32} color="#FFFFFF" />
              </TouchableOpacity>
            </View>
            <View style={styles.fullscreenContent}>
               {mediaUrl && type === 'image' && (
                 <Image source={{ uri: mediaUrl }} style={{ width: '100%', height: '100%' }} resizeMode="contain" />
               )}
               {mediaUrl && type === 'video' && (
                 <Video
                   source={{ uri: mediaUrl }}
                   style={{ width: '100%', height: '100%' }}
                   resizeMode={ResizeMode.CONTAIN}
                   useNativeControls
                   shouldPlay
                 />
               )}
            </View>
          </SafeAreaView>
        </View>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  container: {
    marginVertical: 4,
    paddingHorizontal: 16,
    flexDirection: 'row',
  },
  senderRow: {
    justifyContent: 'flex-end',
  },
  receiverRow: {
    justifyContent: 'flex-start',
  },
  bubble: {
    maxWidth: '80%',
    padding: 12,
    paddingBottom: 8,
  },
  senderBubble: {
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    borderBottomLeftRadius: 20,
    borderBottomRightRadius: 6,
  },
  receiverBubble: {
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    borderBottomLeftRadius: 6,
    borderBottomRightRadius: 20,
  },
  footer: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    alignItems: 'center',
    marginTop: 4,
  },
  timestamp: {
    fontSize: 10,
    lineHeight: 12,
  },
  statusIcon: {
    marginLeft: 4,
  },
  audioContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    width: 200,
    paddingVertical: 4,
  },
  audioWaveContainer: {
    flex: 1,
    height: 30,
    marginLeft: 8,
    justifyContent: 'center',
  },
  audioWaveBase: {
    height: 4,
    borderRadius: 2,
    width: '100%',
    position: 'absolute',
  },
  audioProgBar: {
    height: 4,
    borderRadius: 2,
    position: 'absolute',
    left: 0,
    zIndex: 2,
  },
  documentContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    width: 220,
    paddingVertical: 4,
  },
  documentInfo: {
    flex: 1,
    marginLeft: 12,
    marginRight: 8,
  },
  documentName: {
    fontFamily: 'Inter_600SemiBold',
    marginBottom: 2,
  },
  videoThumbnail: {
    width: 220,
    height: 220,
    borderRadius: 4,
    overflow: 'hidden',
    backgroundColor: '#000',
    justifyContent: 'center',
    alignItems: 'center',
  },
  videoPlayOverlay: {
    position: 'absolute',
    backgroundColor: 'rgba(0,0,0,0.3)',
    borderRadius: 24,
  },
  fullscreenModal: {
    flex: 1,
    backgroundColor: '#000000',
  },
  modalHeader: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    padding: 16,
    zIndex: 10,
  },
  closeButton: {
    padding: 8,
    backgroundColor: 'rgba(255,255,255,0.2)',
    borderRadius: 20,
  },
  fullscreenContent: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
