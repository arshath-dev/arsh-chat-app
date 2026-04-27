import { View, StyleSheet, TextInput, TouchableOpacity, ActivityIndicator, Modal } from 'react-native';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';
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
  onSendCode?: (code: string) => Promise<void>;
  onTyping?: (isTyping: boolean) => void;
  disabled?: boolean;
}

export function MessageInput({ onSendText, onSendMedia, onSendAudio, onSendCode, onTyping, disabled }: MessageInputProps) {
  const theme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();
  
  const [text, setText] = useState('');
  const [isUploading, setIsUploading] = useState(false);

  const [recording, setRecording] = useState<Audio.Recording | null>(null);
  const [isRecording, setIsRecording] = useState(false);
  const [recordDuration, setRecordDuration] = useState(0);
  const [isAttachmentOpen, setIsAttachmentOpen] = useState(false);
  const [isCodeEditorOpen, setIsCodeEditorOpen] = useState(false);
  const [codeSnippet, setCodeSnippet] = useState('');
  const [showVoiceToast, setShowVoiceToast] = useState(false);
  const isPressingRef = useRef(false);

  const displayVoiceToast = () => {
    setShowVoiceToast(true);
    setTimeout(() => setShowVoiceToast(false), 2000);
  };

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

  const handleSend = async () => {
    if (text.trim().length > 0 && onSendText && !isPressingRef.current) {
      isPressingRef.current = true;
      const currentText = text.trim();
      setText('');
      if (onTyping) onTyping(false);
      setIsUploading(true);
      await onSendText(currentText);
      setIsUploading(false);
      isPressingRef.current = false;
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
         displayVoiceToast();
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
         displayVoiceToast();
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
    setIsAttachmentOpen(true);
  };

  const handleSelectPhoto = async () => {
    setIsAttachmentOpen(false);
    let result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: ['images', 'videos'],
      allowsEditing: true,
      quality: 0.8,
    });
    if (!result.canceled && onSendMedia) {
      const asset = result.assets[0];
      setIsUploading(true);
      await onSendMedia(asset.uri, asset.type === 'video' ? 'video' : 'image');
      setIsUploading(false);
    }
  };

  const handleSelectDocument = async () => {
    setIsAttachmentOpen(false);
    let result = await DocumentPicker.getDocumentAsync({
      type: '*/*',
      copyToCacheDirectory: true,
    });
    if (!result.canceled && onSendMedia) {
      const doc = result.assets[0];
      setIsUploading(true);
      await onSendMedia(doc.uri, 'document', doc.name);
      setIsUploading(false);
    }
  };

  const handleChangeText = (val: string) => {
    setText(val);
    if (onTyping) {
      onTyping(val.length > 0);
    }
  };

  const handleSendCode = async () => {
    if (codeSnippet.trim().length > 0 && onSendCode && !isPressingRef.current) {
      isPressingRef.current = true;
      setIsUploading(true);
      await onSendCode(codeSnippet.trim());
      setIsUploading(false);
      setCodeSnippet('');
      setIsCodeEditorOpen(false);
      isPressingRef.current = false;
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
      
      {showVoiceToast && (
        <View style={styles.voiceToast}>
          <Typography variant="small" style={{ color: '#FFFFFF' }}>Hold down to record</Typography>
        </View>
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

      {/* Custom Attachment Bottom Sheet */}
      <Modal visible={isAttachmentOpen} transparent animationType="fade" onRequestClose={() => setIsAttachmentOpen(false)}>
         <TouchableOpacity style={styles.modalBgOptions} activeOpacity={1} onPress={() => setIsAttachmentOpen(false)}>
            <View style={[styles.optionsContent, { backgroundColor: Colors[theme].surface }]} onStartShouldSetResponder={() => true}>
               <View style={styles.dragHandle} />
               
               <Typography variant="subheading" weight="semiBold" style={{ textAlign: 'center', marginBottom: 16 }}>
                 Choose Attachment
               </Typography>

               <TouchableOpacity style={styles.optionRow} onPress={handleSelectPhoto}>
                 <View style={[styles.iconCircle, { backgroundColor: '#3B82F6' }]}>
                   <Ionicons name="images" size={24} color="#FFFFFF" />
                 </View>
                 <Typography variant="body" weight="semiBold" style={styles.optionText}>Photo or Video</Typography>
               </TouchableOpacity>

               <TouchableOpacity style={styles.optionRow} onPress={handleSelectDocument}>
                 <View style={[styles.iconCircle, { backgroundColor: '#8B5CF6' }]}>
                   <Ionicons name="document-text" size={24} color="#FFFFFF" />
                 </View>
                 <Typography variant="body" weight="semiBold" style={styles.optionText}>Document</Typography>
               </TouchableOpacity>

               <TouchableOpacity style={styles.optionRow} onPress={() => { setIsAttachmentOpen(false); setIsCodeEditorOpen(true); }}>
                 <View style={[styles.iconCircle, { backgroundColor: '#10B981' }]}>
                   <Ionicons name="code-slash" size={24} color="#FFFFFF" />
                 </View>
                 <Typography variant="body" weight="semiBold" style={styles.optionText}>Code Snippet</Typography>
               </TouchableOpacity>

               <TouchableOpacity style={[styles.optionRow, { borderBottomWidth: 0, marginTop: 8, justifyContent: 'center' }]} onPress={() => setIsAttachmentOpen(false)}>
                 <Typography variant="body" weight="semiBold" style={{ color: Colors[theme].textSecondary }}>Cancel</Typography>
               </TouchableOpacity>
            </View>
         </TouchableOpacity>
      </Modal>

      {/* Code Editor Modal */}
      <Modal visible={isCodeEditorOpen} animationType="slide" onRequestClose={() => setIsCodeEditorOpen(false)}>
        <View style={[styles.codeEditorContainer, { backgroundColor: Colors[theme].background, paddingTop: insets.top }]}>
          <View style={[styles.codeEditorHeader, { backgroundColor: Colors[theme].surface }]}>
            <TouchableOpacity onPress={() => setIsCodeEditorOpen(false)} style={styles.codeHeaderButton}>
              <Typography variant="body" color="primary">Cancel</Typography>
            </TouchableOpacity>
            <Typography variant="subheading" weight="semiBold">New Snippet</Typography>
            <TouchableOpacity onPress={handleSendCode} style={styles.codeHeaderButton} disabled={isUploading || codeSnippet.trim().length === 0}>
              {isUploading ? <ActivityIndicator size="small" color={Colors[theme].primary} /> : <Typography variant="body" weight="semiBold" style={{ color: codeSnippet.trim().length === 0 ? Colors[theme].textSecondary : Colors[theme].primary }}>Send</Typography>}
            </TouchableOpacity>
          </View>
          <TextInput
            style={[styles.codeEditorInput, { backgroundColor: theme === 'dark' ? '#1E1E1E' : '#2D2D2D', color: '#D4D4D4' }]}
            placeholder="Paste or write your code here..."
            placeholderTextColor="#808080"
            value={codeSnippet}
            onChangeText={setCodeSnippet}
            multiline
            autoCapitalize="none"
            autoCorrect={false}
            spellCheck={false}
            textAlignVertical="top"
          />
        </View>
      </Modal>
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
  modalBgOptions: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.5)',
    justifyContent: 'flex-end',
  },
  optionsContent: {
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    paddingBottom: 36,
    paddingHorizontal: 20,
    paddingTop: 8,
  },
  dragHandle: {
    width: 40,
    height: 4,
    borderRadius: 2,
    backgroundColor: 'rgba(150,150,150,0.3)',
    alignSelf: 'center',
    marginBottom: 16,
  },
  optionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(150,150,150,0.1)',
  },
  iconCircle: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  optionText: {
    marginLeft: 16,
    fontSize: 16,
  },
  voiceToast: {
    position: 'absolute',
    top: -24,
    right: 16,
    backgroundColor: 'rgba(0,0,0,0.75)',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 16,
    zIndex: 100,
  },
  codeEditorContainer: {
    flex: 1,
  },
  codeEditorHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(150,150,150,0.2)',
  },
  codeHeaderButton: {
    paddingVertical: 8,
    minWidth: 60,
  },
  codeEditorInput: {
    flex: 1,
    padding: 16,
    fontFamily: 'monospace',
    fontSize: 14,
  },
});
