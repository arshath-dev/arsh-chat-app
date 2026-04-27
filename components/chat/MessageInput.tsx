import { View, StyleSheet, TextInput, TouchableOpacity, ActivityIndicator, Modal, Image, KeyboardAvoidingView, Platform, SafeAreaView } from 'react-native';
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
  replyingToMsg?: any;
  editingMsg?: any;
  onCancelAction?: () => void;
}

export function MessageInput({ onSendText, onSendMedia, onSendAudio, onSendCode, onTyping, disabled, replyingToMsg, editingMsg, onCancelAction }: MessageInputProps) {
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

  const [previewMedia, setPreviewMedia] = useState<{ uri: string, type: 'image' | 'video' } | null>(null);
  const [previewCaption, setPreviewCaption] = useState('');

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

  useEffect(() => {
    if (editingMsg) {
      if (editingMsg.type === 'code') {
        setIsCodeEditorOpen(true);
        setCodeSnippet(editingMsg.body || '');
      } else {
        setText(editingMsg.body || '');
      }
    } else {
      setText('');
      setCodeSnippet('');
      setIsCodeEditorOpen(false);
    }
  }, [editingMsg]);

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
      allowsEditing: false,
      quality: 0.8,
    });
    if (!result.canceled && onSendMedia) {
      const asset = result.assets[0];
      setPreviewMedia({ uri: asset.uri, type: asset.type === 'video' ? 'video' : 'image' });
    }
  };

  const handleSendPreview = async () => {
    if (!previewMedia || !onSendMedia || isPressingRef.current) return;
    isPressingRef.current = true;
    setIsUploading(true);
    const media = previewMedia;
    const caption = previewCaption.trim();
    setPreviewMedia(null);
    setPreviewCaption('');
    await onSendMedia(media.uri, media.type, caption.length > 0 ? caption : undefined);
    setIsUploading(false);
    isPressingRef.current = false;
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
      <View style={[styles.inputContainer, { backgroundColor: Colors[theme].inputBg, borderColor: 'transparent', paddingHorizontal: 0, paddingVertical: 0 }]}>
        {(replyingToMsg || editingMsg) && (
          <View style={[styles.contextBanner, { backgroundColor: theme === 'dark' ? 'rgba(0,0,0,0.2)' : 'rgba(0,0,0,0.04)' }]}>
            <View style={[styles.replyLine, { backgroundColor: Colors[theme].primary }]} />
            <View style={{ flex: 1, paddingVertical: 4 }}>
              <Typography variant="caption" weight="semiBold" style={{ color: Colors[theme].primary }}>
                {editingMsg ? 'Editing Message' : replyingToMsg?.senderName || 'Unknown'}
              </Typography>
              <Typography variant="small" color="secondary" numberOfLines={1}>
                {editingMsg?.body || replyingToMsg?.body || 'Attachment'}
              </Typography>
            </View>
            <TouchableOpacity onPress={onCancelAction} style={{ padding: 8, alignSelf: 'flex-start' }}>
              <Ionicons name="close" size={20} color={Colors[theme].textSecondary} />
            </TouchableOpacity>
          </View>
        )}
        <View style={{ flexDirection: 'row', alignItems: 'flex-end', paddingHorizontal: 16, paddingVertical: 8 }}>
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
      </View>
    );
  };

  const renderPreviewModal = () => (
    <Modal visible={previewMedia !== null} animationType="slide" transparent={false} onRequestClose={() => setPreviewMedia(null)}>
      <SafeAreaView style={[styles.previewModalContainer, { backgroundColor: theme === 'dark' ? '#000' : '#111' }]}>
        <View style={styles.previewHeader}>
          <TouchableOpacity onPress={() => setPreviewMedia(null)} style={styles.previewCloseBtn}>
            <Ionicons name="close" size={28} color="#FFF" />
          </TouchableOpacity>
        </View>

        <View style={styles.previewContent}>
          {previewMedia?.type === 'image' && (
            <Image source={{ uri: previewMedia.uri }} style={styles.previewImage} resizeMode="contain" />
          )}
          {previewMedia?.type === 'video' && (
            <View style={styles.previewVideoPlaceholder}>
              <Ionicons name="videocam-outline" size={64} color="rgba(255,255,255,0.5)" />
              <Typography variant="body" color="white" style={{ marginTop: 16 }}>Video selected</Typography>
            </View>
          )}
        </View>

        <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
          <View style={styles.previewFooter}>
            <TextInput
              style={styles.previewInput}
              placeholder="Add a caption..."
              placeholderTextColor="rgba(255,255,255,0.5)"
              value={previewCaption}
              onChangeText={setPreviewCaption}
              multiline
            />
            <TouchableOpacity style={[styles.previewSendBtn, { backgroundColor: Colors[theme].primary }]} onPress={handleSendPreview}>
              {isUploading ? (
                <ActivityIndicator color="#FFF" size="small" />
              ) : (
                <Ionicons name="send" size={20} color="#FFF" style={{ marginLeft: 2 }} />
              )}
            </TouchableOpacity>
          </View>
        </KeyboardAvoidingView>
      </SafeAreaView>
    </Modal>
  );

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
        <TouchableOpacity style={styles.iconButton} onPress={handlePickMedia} disabled={disabled || isUploading || !!editingMsg}>
          <Ionicons name="add" size={28} color={Colors[theme].primary} />
        </TouchableOpacity>
      )}

      <View style={{ flex: 1, marginRight: 8 }}>

        {showVoiceToast && (
          <View style={styles.voiceToast}>
            <Typography variant="small" style={{ color: '#FFFFFF' }}>Hold down to record</Typography>
          </View>
        )}

        {renderInputArea()}
      </View>

      <TouchableOpacity 
        style={[styles.sendButton, { backgroundColor: (text.length > 0 || isRecording) ? Colors[theme].primary : Colors[theme].inputBg }]}
        onPress={text.length > 0 ? handleSend : undefined}
        onPressIn={(text.length === 0 && !editingMsg) ? handleStartRecord : undefined}
        onPressOut={(text.length === 0 && !editingMsg) ? handleStopRecord : undefined}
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

      {renderPreviewModal()}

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
  contextBanner: {
    flexDirection: 'row',
    alignItems: 'stretch',
    paddingRight: 8,
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    marginBottom: 0,
    overflow: 'hidden',
    paddingVertical: 2,
  },
  replyLine: {
    width: 4,
    marginRight: 10,
    marginLeft: 12,
    marginVertical: 6,
    borderRadius: 2,
  },
  inputContainer: {
    flexDirection: 'column',
    alignItems: 'stretch',
    borderWidth: 1,
    borderRadius: 24,
    minHeight: 40,
    marginHorizontal: 0,
    zIndex: 1,
    overflow: 'hidden',
  },
  input: {
    flex: 1,
    fontSize: 16,
    paddingTop: 0,
    paddingBottom: 0,
    marginRight: 8,
    maxHeight: 120,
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
  previewModalContainer: {
    flex: 1,
  },
  previewHeader: {
    paddingHorizontal: 16,
    paddingVertical: 12,
  },
  previewCloseBtn: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: 'rgba(255,255,255,0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  previewContent: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  previewImage: {
    width: '100%',
    height: '100%',
  },
  previewVideoPlaceholder: {
    justifyContent: 'center',
    alignItems: 'center',
  },
  previewFooter: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 16,
    backgroundColor: 'rgba(0,0,0,0.5)',
  },
  previewInput: {
    flex: 1,
    backgroundColor: 'rgba(255,255,255,0.15)',
    borderRadius: 24,
    color: '#FFF',
    paddingHorizontal: 16,
    paddingVertical: 12,
    fontSize: 16,
    maxHeight: 120,
    marginRight: 12,
  },
  previewSendBtn: {
    width: 48,
    height: 48,
    borderRadius: 24,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
