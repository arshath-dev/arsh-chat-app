import { View, StyleSheet, Image, TouchableOpacity, ActivityIndicator } from 'react-native';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useState, useEffect } from 'react';
import { Audio, Video, ResizeMode } from 'expo-av';
import { Paths } from 'expo-file-system';
import { downloadAsync } from 'expo-file-system/legacy';
import * as Sharing from 'expo-sharing';
import * as Linking from 'expo-linking';
import { ScrollView } from 'react-native';

interface ChatBubbleProps {
  id: string;
  message: string;
  mediaUrl?: string | null;
  type?: 'text' | 'image' | 'video' | 'audio' | 'document' | 'code';
  timestamp: string;
  isSender: boolean;
  status?: 'sent' | 'delivered' | 'read';
  isDeleted?: boolean;
  onOptionsPress?: (msgId: string) => void;
  onMediaPress?: (msgId: string) => void;
}

export function ChatBubble({ id, message, mediaUrl, type = 'text', timestamp, isSender, status, isDeleted, onOptionsPress, onMediaPress }: ChatBubbleProps) {
  const theme = useColorScheme() ?? 'light';
  
  const [sound, setSound] = useState<Audio.Sound | null>(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const [duration, setDuration] = useState(0);
  const [position, setPosition] = useState(0);
  const [audioSpeed, setAudioSpeed] = useState(1.0);
  const [isDownloading, setIsDownloading] = useState(false);

  useEffect(() => {
    return sound ? () => { sound.unloadAsync(); } : undefined;
  }, [sound]);

  const togglePlayback = async () => {
    if (!mediaUrl) return;

    try {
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
          { shouldPlay: false, volume: 1.0, rate: audioSpeed, shouldCorrectPitch: true },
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
        await newSound.playAsync();
      }
    } catch (error) {
      console.error("Audio playback error:", error);
      setIsPlaying(false);
    }
  };

  const toggleAudioSpeed = async () => {
    const nextSpeed = audioSpeed === 1.0 ? 1.5 : audioSpeed === 1.5 ? 2.0 : 1.0;
    setAudioSpeed(nextSpeed);
    if (sound) {
      await sound.setRateAsync(nextSpeed, true);
    }
  };

  const handleLongPress = () => {
    if (isDeleted) return;
    onOptionsPress?.(id);
  };

  const backgroundColor = isSender ? Colors[theme].bubbleSender : Colors[theme].bubbleReceiver;
  const textColor = isSender ? 'white' : 'primary';
  const playerColor = isSender ? '#FFFFFF' : Colors[theme].text;

  if (isDeleted) {
    return (
      <View style={[styles.container, isSender ? styles.senderRow : styles.receiverRow]}>
        <View style={[styles.bubble, { backgroundColor }, isSender ? styles.senderBubble : styles.receiverBubble]}>
          <Typography variant="body" style={{ fontStyle: 'italic', color: isSender ? 'rgba(255,255,255,0.8)' : Colors[theme].textSecondary }}>
            <Ionicons name="ban-outline" size={14} /> This message was deleted
          </Typography>
          <Typography variant="small" style={[styles.timestamp, { color: isSender ? 'rgba(255,255,255,0.6)' : Colors[theme].textSecondary, textAlign: 'right', marginTop: 4 }]}>
            {timestamp}
          </Typography>
        </View>
      </View>
    );
  }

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
          <TouchableOpacity style={styles.speedButton} onPress={toggleAudioSpeed}>
            <Typography variant="caption" weight="semiBold" color={textColor} style={{ color: isSender ? '#FFFFFF' : Colors[theme].primary }}>
              {audioSpeed}x
            </Typography>
          </TouchableOpacity>
        </View>
      );
    }
    
    if (type === 'document' && mediaUrl) {
      const handleDocumentOpen = async () => {
        try {
          const filename = message || 'downloaded_document.pdf';
          const safeFilename = filename.replace(/[\s/\\:*?"<>|]/g, '_');
          const fileUri = (Paths.document?.uri ?? Paths.cache?.uri ?? '') + safeFilename;
          
          const fileInfo = Paths.info(fileUri);
          if (fileInfo.exists) {
            await Sharing.shareAsync(fileUri);
            return;
          }

          setIsDownloading(true);
          const { uri } = await downloadAsync(mediaUrl, fileUri);
          await Sharing.shareAsync(uri);
        } catch (e) {
           console.error("Failed to process document", e);
        } finally {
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
              {isDownloading ? 'Downloading...' : 'Tap to open'}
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

    if (type === 'code' && message) {
      const renderNativeCodeLine = (line: string, i: number) => {
        const tokens = line.split(/(\s+|[,.;(){}[\]=+\-*/<>:?]+)/g);
        return (
          <View key={i} style={{ flexDirection: 'row', flexWrap: 'nowrap' }}>
            {tokens.map((token, j) => {
              let color = '#D4D4D4';
              if (/^(const|let|var|function|return|if|else|for|while|class|import|from|export|default|async|await|switch|case|break|typeof|new|interface|type)$/.test(token)) {
                color = '#C586C0';
              } else if (/^(true|false|null|undefined)$/.test(token)) {
                color = '#569CD6';
              } else if (!isNaN(Number(token)) && token.trim() !== '') {
                color = '#B5CEA8';
              } else if (/^['"`]/.test(token)) {
                color = '#CE9178';
              } else if (/^[A-Z][a-zA-Z0-9]*$/.test(token)) {
                color = '#4EC9B0';
              } else if (/^(console|window|global|Math|JSON|Object|Array|String|Number|boolean|string|number|any|void)$/.test(token)) {
                color = '#4FC1FF';
              }
              
              return (
                <Typography key={j} style={{ fontFamily: 'monospace', fontSize: 13, color, lineHeight: 18 }}>
                  {token}
                </Typography>
              );
            })}
          </View>
        );
      };

      return (
        <View style={styles.codeMessageContainer}>
          <View style={styles.codeHeader}>
            <Ionicons name="code-slash" size={14} color="rgba(255,255,255,0.7)" />
            <Typography variant="small" style={{ color: 'rgba(255,255,255,0.7)', marginLeft: 6 }}>code snippet</Typography>
          </View>
          <ScrollView horizontal contentContainerStyle={{ padding: 12 }} showsHorizontalScrollIndicator={false}>
            <View>
              {message.split('\n').map((line, i) => renderNativeCodeLine(line, i))}
            </View>
          </ScrollView>
        </View>
      );
    }
    
    return (
      <View>
        {mediaUrl && (type === 'image' || type === 'video') && (
          <TouchableOpacity onPress={() => onMediaPress?.(id)} activeOpacity={0.85}>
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
        
        {message && type !== 'document' && type !== 'code' ? (
          <Typography 
            variant="body" 
            style={{ color: isSender ? '#FFFFFF' : Colors[theme].text }}
          >
            {message.split(/(https?:\/\/[^\s]+)/g).map((part, index) => {
              if (part.match(/(https?:\/\/[^\s]+)/g)) {
                return (
                   <Typography 
                     key={index} 
                     style={{ color: isSender ? '#BBDEFB' : Colors[theme].primary, textDecorationLine: 'underline' }} 
                     onPress={() => Linking.openURL(part)}
                   >
                     {part}
                   </Typography>
                );
              }
              return part;
            })}
          </Typography>
        ) : null}
      </View>
    );
  };

  return (
    <TouchableOpacity 
      style={[styles.container, isSender ? styles.senderRow : styles.receiverRow]} 
      onLongPress={handleLongPress} 
      activeOpacity={0.85}
      delayLongPress={300}
    >
      <View style={[styles.bubble, { backgroundColor }, isSender ? styles.senderBubble : styles.receiverBubble]}>
        {renderContent()}

        <View style={styles.footer}>
          <Typography 
            style={[styles.timestamp, { color: isSender ? 'rgba(255,255,255,0.7)' : Colors[theme].textSecondary }]}
          >
            {timestamp}
          </Typography>
          
          {isSender && status && (
            <Ionicons 
              name={status === 'sent' ? 'checkmark' : 'checkmark-done'} 
              size={14} 
              color={status === 'read' ? '#60A5FA' : 'rgba(255,255,255,0.7)'} 
              style={{ marginLeft: 4, marginTop: 1 }}
            />
          )}
        </View>
      </View>
    </TouchableOpacity>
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
    fontSize: 9,
    fontFamily: 'Inter_400Regular',
    lineHeight: 12,
  },
  audioContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    width: 220,
    paddingVertical: 4,
  },
  audioWaveContainer: {
    flex: 1,
    height: 30,
    marginLeft: 8,
    marginRight: 8,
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
  speedButton: {
    paddingHorizontal: 6,
    paddingVertical: 4,
    backgroundColor: 'rgba(255,255,255,0.2)',
    borderRadius: 8,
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
  codeMessageContainer: {
    width: '100%',
    backgroundColor: '#1E1E1E',
    borderRadius: 8,
    overflow: 'hidden',
  },
  codeHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 12,
    paddingVertical: 6,
    backgroundColor: '#2D2D2D',
  },
});
