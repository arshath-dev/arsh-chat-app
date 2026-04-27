import { View, StyleSheet, Image, TouchableOpacity, ActivityIndicator } from 'react-native';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useState, useEffect, useRef } from 'react';
import { Audio } from 'expo-av';
import { useVideoPlayer, VideoView } from 'expo-video';
import { Paths } from 'expo-file-system';
import { downloadAsync } from 'expo-file-system/legacy';
import * as Sharing from 'expo-sharing';
import * as Linking from 'expo-linking';
import { ScrollView } from 'react-native';
import Swipeable from 'react-native-gesture-handler/Swipeable';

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
  senderName?: string;
  senderAvatar?: string;
  replyToMessage?: { body?: string; senderName?: string; type?: string };
  isEdited?: boolean;
  onSwipeReply?: (msgId: string) => void;
}

// ─── VideoBubble: isolated so useVideoPlayer is unconditional ─────────────────
function VideoBubble({ mediaUrl, isRaw, onPress }: { mediaUrl: string; isRaw: boolean; onPress?: () => void }) {
  const player = useVideoPlayer(mediaUrl, (p) => {
    p.loop = false;
    p.pause(); // thumbnail — don't auto-play
  });

  return (
    <TouchableOpacity onPress={onPress} activeOpacity={0.85}>
      <View style={[styles.videoThumbnail, isRaw ? styles.mediaRaw : {}]}>
        <VideoView
          player={player}
          style={StyleSheet.absoluteFill}
          contentFit="cover"
          nativeControls={false}
        />
        <View style={styles.videoPlayOverlay}>
          <Ionicons name="play-circle" size={48} color="#FFFFFF" />
        </View>
      </View>
    </TouchableOpacity>
  );
}

export function ChatBubble({ id, message, mediaUrl, type = 'text', timestamp, isSender, status, isDeleted, onOptionsPress, onMediaPress, senderName, senderAvatar, replyToMessage, isEdited, onSwipeReply }: ChatBubbleProps) {
  const theme = useColorScheme() ?? 'light';
  
  const [sound, setSound] = useState<Audio.Sound | null>(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const [duration, setDuration] = useState(0);
  const [position, setPosition] = useState(0);
  const [audioSpeed, setAudioSpeed] = useState(1.0);
  const [isDownloading, setIsDownloading] = useState(false);
  
  const swipeableRef = useRef<Swipeable>(null);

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
  
  const isRaw = ((type === 'image' || type === 'video') && !message) || type === 'code';
  const isMediaGroup = (type === 'image' || type === 'video' || type === 'code');
  const finalBgColor = isRaw ? 'transparent' : backgroundColor;

  const textColor = isSender ? 'white' : 'primary';
  const playerColor = isSender ? '#FFFFFF' : Colors[theme].text;

  if (isDeleted) {
    return (
      <View style={[styles.container, isSender ? styles.senderRow : styles.receiverRow]}>
        {!isSender && (
          <View style={{ marginRight: 8, alignSelf: 'flex-end', marginBottom: 4 }}>
            <Avatar uri={senderAvatar} name={senderName || "Unknown"} size={28} />
          </View>
        )}
        <View style={[styles.bubble, { backgroundColor }, isSender ? styles.senderBubble : styles.receiverBubble]}>
          {senderName && (
            <Typography weight="semiBold" style={{ color: isSender ? '#BBDEFB' : Colors[theme].primary, marginBottom: 2, fontSize: 9, lineHeight: 12 }}>
              {senderName}
            </Typography>
          )}
          <Typography variant="body" style={{ fontStyle: 'italic', color: isSender ? 'rgba(255,255,255,0.8)' : Colors[theme].textSecondary }}>
            <Ionicons name="ban-outline" size={14} /> This message was deleted
          </Typography>
          <Typography variant="small" style={[styles.timestamp, { color: isSender ? 'rgba(255,255,255,0.6)' : Colors[theme].textSecondary, textAlign: 'right', marginTop: 4 }]}>
            {timestamp}
          </Typography>
        </View>
        {isSender && (
          <View style={{ marginLeft: 8, marginBottom: 4 }}>
            <Avatar uri={senderAvatar} name={senderName || "Unknown"} size={28} />
          </View>
        )}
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
        <View style={isRaw ? styles.codeMessageContainerRaw : styles.codeMessageContainer}>
          <View style={styles.codeHeader}>
            <View style={{ flexDirection: 'row', alignItems: 'center' }}>
              <Ionicons name="code-slash" size={14} color="rgba(255,255,255,0.7)" />
              <Typography variant="small" style={{ color: 'rgba(255,255,255,0.7)', marginLeft: 6 }}>code snippet</Typography>
            </View>
            {senderName && (
              <Typography variant="caption" weight="semiBold" style={{ color: '#BBDEFB' }}>{senderName}</Typography>
            )}
          </View>
          <ScrollView horizontal contentContainerStyle={{ padding: 12 }} showsHorizontalScrollIndicator={false}>
            <View>
              {message.split('\n').map((line, i) => renderNativeCodeLine(line, i))}
            </View>
          </ScrollView>
          <View style={[styles.footer, { paddingHorizontal: 12, paddingBottom: 8, paddingTop: 4, backgroundColor: '#1E1E1E' }]}>
            <Typography style={[styles.timestamp, { color: 'rgba(255,255,255,0.5)' }]}>{timestamp}</Typography>
            {isSender && status && (
              <Ionicons 
                name={status === 'sent' ? 'checkmark' : 'checkmark-done'} 
                size={14} 
                color={status === 'read' ? '#60A5FA' : 'rgba(255,255,255,0.5)'} 
                style={{ marginLeft: 4, marginTop: 1 }}
              />
            )}
          </View>
        </View>
      );
    }
    
    return (
      <View>
        {mediaUrl && (type === 'image' || type === 'video') && (
          <TouchableOpacity onPress={() => onMediaPress?.(id)} activeOpacity={0.85}>
            {type === 'image' ? (
              <Image source={{ uri: mediaUrl }} style={[styles.media, isRaw ? styles.mediaRaw : {}]} resizeMode="cover" />
            ) : (
              <VideoBubble mediaUrl={mediaUrl} isRaw={isRaw} onPress={() => onMediaPress?.(id)} />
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

  const renderLeftActions = () => {
    if (!onSwipeReply) return null;
    return (
      <View style={{ justifyContent: 'center', paddingLeft: 16 }}>
        <View style={{ width: 30, height: 30, borderRadius: 15, backgroundColor: 'rgba(150,150,150,0.2)', justifyContent: 'center', alignItems: 'center' }}>
          <Ionicons name="arrow-undo" size={16} color={Colors[theme].text} />
        </View>
      </View>
    );
  };

  const handleSwipeOpen = (direction: 'left' | 'right') => {
    if (direction === 'left' && onSwipeReply) {
      onSwipeReply(id);
      setTimeout(() => {
        swipeableRef.current?.close();
      }, 0);
    }
  };

  return (
    <Swipeable 
      ref={swipeableRef}
      renderLeftActions={onSwipeReply ? renderLeftActions : undefined}
      onSwipeableOpen={(direction) => handleSwipeOpen(direction as 'left' | 'right')}
      overshootLeft={false}
      friction={2}
    >
      <TouchableOpacity 
        style={[styles.container, isSender ? styles.senderRow : styles.receiverRow]} 
        onLongPress={handleLongPress} 
        activeOpacity={0.85}
        delayLongPress={300}
      >
      {!isSender && (
        <View style={{ marginRight: 8, alignSelf: 'flex-end', marginBottom: 4 }}>
          <Avatar uri={senderAvatar} name={senderName || "Unknown"} size={28} />
        </View>
      )}
      
      <View style={[styles.bubble, { backgroundColor: finalBgColor, padding: type === 'code' ? 0 : (isMediaGroup ? 2 : 12), maxWidth: isMediaGroup ? '75%' : '80%' }, isSender ? styles.senderBubble : styles.receiverBubble, isRaw ? { elevation: 0, shadowOpacity: 0 } : {}]}>
        {senderName && type !== 'code' && (
          <Typography weight="semiBold" style={isRaw ? styles.rawSenderName : { color: isSender ? '#BBDEFB' : Colors[theme].primary, marginBottom: 2, fontSize: 9, lineHeight: 12 }}>
            {senderName}
          </Typography>
        )}
        
        {replyToMessage && type !== 'code' && (
          <View style={[styles.replyBanner, { backgroundColor: isSender ? (theme === 'dark' ? 'rgba(0,0,0,0.25)' : 'rgba(0,0,0,0.1)') : (theme === 'dark' ? 'rgba(255,255,255,0.05)' : 'rgba(0,0,0,0.05)') }]}>
            <View style={[styles.replyLine, { backgroundColor: isSender ? '#BBDEFB' : Colors[theme].primary }]} />
            <View style={{ flex: 1, justifyContent: 'center' }}>
              <Typography variant="caption" weight="semiBold" style={{ color: isSender ? '#BBDEFB' : Colors[theme].primary, marginBottom: 2 }}>{replyToMessage.senderName}</Typography>
              <Typography variant="caption" style={{ color: isSender ? 'rgba(255,255,255,0.8)' : Colors[theme].textSecondary, fontSize: 11, lineHeight: 14 }} numberOfLines={1}>{replyToMessage.body || 'Attachment'}</Typography>
            </View>
          </View>
        )}

        {renderContent()}

        {type !== 'code' && (
          <View style={[styles.footer, isRaw ? styles.rawFooter : (isMediaGroup && message ? { paddingHorizontal: 8, paddingBottom: 4 } : {})]}>
            <Typography 
              style={[styles.timestamp, { color: isRaw ? '#FFFFFF' : (isSender ? 'rgba(255,255,255,0.7)' : Colors[theme].textSecondary) }]}
            >
              {timestamp} {isEdited && <Typography variant="caption" style={{ fontSize: 9, color: isRaw ? 'rgba(255,255,255,0.7)' : (isSender ? 'rgba(255,255,255,0.7)' : Colors[theme].textSecondary) }}>(edited)</Typography>}
            </Typography>
            
            {isSender && status && (
              <Ionicons 
                name={status === 'sent' ? 'checkmark' : 'checkmark-done'} 
                size={14} 
                color={isRaw ? '#FFFFFF' : (status === 'read' ? '#60A5FA' : 'rgba(255,255,255,0.7)')} 
                style={{ marginLeft: 4, marginTop: 1 }}
              />
            )}
          </View>
        )}
      </View>

      {isSender && (
        <View style={{ marginLeft: 8, alignSelf: 'flex-end', marginBottom: 4 }}>
          <Avatar uri={senderAvatar} name={senderName || "Unknown"} size={28} />
        </View>
      )}
    </TouchableOpacity>
    </Swipeable>
  );
}

const styles = StyleSheet.create({
  container: {
    marginVertical: 6,
    paddingHorizontal: 12,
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
  replyBanner: {
    flexDirection: 'row',
    borderRadius: 8,
    padding: 4,
    paddingRight: 12,
    marginBottom: 6,
    overflow: 'hidden',
    minWidth: 160,
  },
  replyLine: {
    width: 4,
    borderRadius: 2,
    marginRight: 8,
  },
  timestamp: {
    fontSize: 8,
    fontFamily: 'Inter_400Regular',
    lineHeight: 10,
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
    justifyContent: 'space-between',
    paddingHorizontal: 12,
    paddingVertical: 6,
    backgroundColor: '#2D2D2D',
  },
  codeMessageContainerRaw: {
    backgroundColor: '#1E1E1E',
    borderRadius: 18,
    overflow: 'hidden',
    width: '100%',
  },
  rawFooter: {
    position: 'absolute',
    bottom: 8,
    right: 8,
    backgroundColor: 'rgba(0,0,0,0.5)',
    paddingHorizontal: 6,
    paddingVertical: 2,
    borderRadius: 12,
  },
  mediaRaw: {
    width: '100%',
    aspectRatio: 0.8,
    borderRadius: 18,
  },
  media: {
    width: '100%',
    aspectRatio: 0.9,
    borderRadius: 8,
  },
  rawSenderName: {
    position: 'absolute',
    top: 8,
    left: 8,
    backgroundColor: 'rgba(0,0,0,0.4)',
    color: '#FFF',
    fontSize: 10,
    paddingHorizontal: 6,
    paddingVertical: 2,
    borderRadius: 10,
    zIndex: 10,
    overflow: 'hidden',
  },
});
