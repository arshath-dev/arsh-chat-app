import { View, StyleSheet, TextInput, TouchableOpacity, ActivityIndicator, Alert } from 'react-native';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Ionicons } from '@expo/vector-icons';
import { useState, useEffect, useRef } from 'react';
import * as ImagePicker from 'expo-image-picker';
import * as DocumentPicker from 'expo-document-picker';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Audio } from 'expo-av';
import { Typography } from '@/components/ui/Typography';

interface MessageInputProps {
  onSendText?: (text: string) => void;
  onSendMedia?: (uri: string, type: 'image' | 'video' | 'document', name?: string) => Promise<void>;
  onSendAudio?: (uri: string) => Promise<void>;
  onTyping?: (isTyping: boolean) => void;
  disabled?: boolean;
}

export function MessageInput({ onSendText, onSendMedia, onSendAudio, onTyping, disabled }: MessageInputProps) {
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();
  
  const [text, setText] = useState('');
  const [isUploading, setIsUploading] = useState(false);

  const [recording, setRecording] = useState<Audio.Recording | null>(null);
  const [isRecording, setIsRecording] = useState(false);
  const [recordDuration, setRecordDuration] = useState(0);
  const isPressingRef = useRef(false);

  useEffect(() => {
    let interval: ReturnType<typeof setInterval>;
    if (isRecording) {
      interval = setInterval(() => {
        setRecordDuration(prev => prev + 1);
      }, 1000);
    } else {
      setRecordDuration(0);
    }
    return () => clearInterval(interval);
  }, [isRecording]);

  const handleSend = () => {
    if (text.trim().length > 0 && onSendText) {
      onSendText(text.trim());
      setText('');
      if (onTyping) onTyping(false);
    }
  };

  const handleStartRecord = async () => {
    try {
      if (text.length > 0) return; 
      isPressingRef.current = true;

      if (recording) {
        await recording.stopAndUnloadAsync().catch(()=>{});
        setRecording(null);
      }

      const perm = await Audio.requestPermissionsAsync();
      if (perm.status !== 'granted') {
        Alert.alert('Permission needed', 'Please grant microphone access to send voice messages.');
        isPressingRef.current = false;
        return;
      }
      
      await Audio.setAudioModeAsync({
        allowsRecordingIOS: true,
        playsInSilentModeIOS: true,
      });

      const { recording: newRecording } = await Audio.Recording.createAsync(
        Audio.RecordingOptionsPresets.HIGH_QUALITY
      );
      
      if (!isPressingRef.current) {
         await newRecording.stopAndUnloadAsync().catch(()=>{});
         Alert.alert('Voice Message', 'Hold down the microphone button to record.');
         return;
      }

      setRecording(newRecording);
      setIsRecording(true);
      if (onTyping) onTyping(true);
    } catch (err) {
      console.error('Failed to start recording', err);
      setIsRecording(false);
      isPressingRef.current = false;
    }
  };

  const handleStopRecord = async () => {
    isPressingRef.current = false;
    if (!recording) return; 
    try {
      setIsRecording(false);
      await recording.stopAndUnloadAsync();
      await Audio.setAudioModeAsync({ 
        allowsRecordingIOS: false,
        playsInSilentModeIOS: true
      });
      
      const uri = recording.getURI();
      if (uri && onSendAudio && recordDuration >= 1) { 
        setIsUploading(true);
        await onSendAudio(uri);
        setIsUploading(false);
      } else if (recordDuration < 1) {
         Alert.alert('Voice Message', 'Hold down the microphone button to record.');
      }
      setRecording(null);
      if (onTyping) onTyping(false);
    } catch(err) {
      console.error('Failed to stop recording', err);
      setIsUploading(false);
      setRecording(null);
    }
  };

  const handlePickMedia = () => {
    if (!onSendMedia) return;
    Alert.alert(
      'Attach File',
      'Choose what to send',
      [
        {
          text: 'Photo or Video',
          onPress: async () => {
            let result = await ImagePicker.launchImageLibraryAsync({
              mediaTypes: ['images', 'videos'],
              allowsEditing: true,
              quality: 0.8,
            });
            if (!result.canceled) {
              const asset = result.assets[0];
              setIsUploading(true);
              await onSendMedia(asset.uri, asset.type === 'video' ? 'video' : 'image');
              setIsUploading(false);
            }
          }
        },
        {
          text: 'Document',
          onPress: async () => {
             let result = await DocumentPicker.getDocumentAsync({
               type: '*/*',
               copyToCacheDirectory: true,
             });
             if (!result.canceled) {
               const doc = result.assets[0];
               setIsUploading(true);
               await onSendMedia(doc.uri, 'document', doc.name);
               setIsUploading(false);
             }
          }
        },
        { text: 'Cancel', style: 'cancel' }
      ]
    );
  };

  const handleChangeText = (val: string) => {
    setText(val);
    if (onTyping) {
      onTyping(val.length > 0);
    }
  };

  const renderInputArea = () => {
    if (isRecording) {
      const mins = Math.floor(recordDuration / 60);
      const secs = recordDuration % 60;
      const timeStr = `${mins}:${secs.toString().padStart(2, '0')}`;

      return (
      <View style={[styles.inputContainer, { backgroundColor: Colors[theme].inputBg, borderColor: Colors[theme].primary, justifyContent: 'center' }]}>
          <Typography variant="body" color="primary" weight="semiBold" style={{ marginLeft: 8 }}>
            Recording...
          </Typography>
          <Typography variant="body" color="primary" style={{ marginLeft: 'auto', marginRight: 8 }}>
            {timeStr}
          </Typography>
        </View>
      );
    }

    return (
    <View style={[styles.inputContainer, { backgroundColor: Colors[theme].inputBg, borderColor: 'transparent' }]}>
        <TextInput
          style={[styles.input, { color: Colors[theme].text }]}
          placeholder="Message"
          placeholderTextColor={Colors[theme].textSecondary}
          value={text}
          onChangeText={handleChangeText}
          editable={!disabled && !isUploading}
          multiline
        />
        <TouchableOpacity style={styles.cameraIcon} onPress={handlePickMedia} disabled={disabled || isUploading}>
          <Ionicons name="attach-outline" size={24} color={Colors[theme].textSecondary} />
        </TouchableOpacity>
      </View>
    );
  };

  return (
    <View style={[
      styles.container, 
      { 
        backgroundColor: Colors[theme].background, 
        borderTopColor: Colors[theme].border,
        paddingBottom: Math.max(insets.bottom, 8) 
      }
    ]}>
      {isUploading ? (
        <View style={[styles.iconButton, { justifyContent: 'center' }]}>
          <ActivityIndicator size="small" color={Colors[theme].primary} />
        </View>
      ) : (
        <TouchableOpacity style={styles.iconButton} onPress={handlePickMedia} disabled={disabled || isUploading}>
          <Ionicons name="add" size={28} color={Colors[theme].primary} />
        </TouchableOpacity>
      )}
      
      {renderInputArea()}

      <TouchableOpacity 
        style={[styles.sendButton, { backgroundColor: (text.length > 0 || isRecording) ? Colors[theme].primary : Colors[theme].inputBg }]}
        onPress={text.length > 0 ? handleSend : undefined}
        onPressIn={text.length === 0 ? handleStartRecord : undefined}
        onPressOut={text.length === 0 ? handleStopRecord : undefined}
        disabled={disabled || isUploading}
      >
        <Ionicons 
          name={text.length > 0 ? "send" : "mic"} 
          size={20} 
          color={(text.length > 0 || isRecording) ? "#FFFFFF" : Colors[theme].text} 
          style={text.length > 0 ? { marginLeft: 4 } : {}}
        />
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    alignItems: 'flex-end',
    paddingHorizontal: 8,
    paddingVertical: 8,
    borderTopWidth: StyleSheet.hairlineWidth,
  },
  iconButton: {
    padding: 8,
    marginBottom: 4,
  },
  inputContainer: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'flex-end',
    borderWidth: 1,
    borderRadius: 24,
    minHeight: 40,
    maxHeight: 120,
    paddingHorizontal: 16,
    paddingVertical: 8,
    marginHorizontal: 8,
  },
  input: {
    flex: 1,
    fontSize: 16,
    paddingTop: 0,
    paddingBottom: 0,
    marginRight: 8,
  },
  cameraIcon: {
    marginBottom: 0,
  },
  sendButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 4,
  },
});
