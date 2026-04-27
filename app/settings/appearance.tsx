import React from 'react';
import { View, StyleSheet, TouchableOpacity } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useFontSize } from '@/hooks/use-font-size';

export default function AppearanceSettingsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { fontScale, setFontScale } = useFontSize();

  const FONT_OPTIONS = [
    { label: 'Small', scale: 0.85 },
    { label: 'Medium (Default)', scale: 1 },
    { label: 'Large', scale: 1.15 },
    { label: 'Extra Large', scale: 1.3 },
  ];

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surfaceElevated }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="arrow-back" size={24} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="heading" weight="semiBold" style={{ flex: 1, marginLeft: 16 }}>
          Text Size
        </Typography>
      </View>

      {/* Preview Area */}
      <View style={[styles.previewContainer, { backgroundColor: Colors[theme].surface }]}>
        <Typography variant="small" color="secondary" style={styles.previewLabel}>PREVIEW</Typography>
        
        {/* Receiver Mock Bubble */}
        <View style={styles.receiverRow}>
          <View style={[styles.receiverBubble, { backgroundColor: Colors[theme].bubbleReceiver }]}>
            <Typography variant="caption" weight="semiBold" style={{ color: Colors[theme].primary, marginBottom: 2 }}>
              Sarah
            </Typography>
            <Typography variant="body" style={{ color: Colors[theme].bubbleReceiverText }}>
              Hey! I noticed you can change the text size now. How does it look?
            </Typography>
            <Typography style={[styles.timestamp, { color: Colors[theme].textSecondary }]}>
              10:42 AM
            </Typography>
          </View>
        </View>

        {/* Sender Mock Bubble */}
        <View style={styles.senderRow}>
          <View style={[styles.senderBubble, { backgroundColor: Colors[theme].bubbleSender }]}>
            <Typography variant="body" style={{ color: '#FFFFFF' }}>
              It looks great! The whole app scales perfectly.
            </Typography>
            <Typography style={[styles.timestamp, { color: 'rgba(255,255,255,0.7)' }]}>
              10:43 AM
            </Typography>
          </View>
        </View>
      </View>

      {/* Options */}
      <View style={styles.optionsContainer}>
        <View style={{ borderRadius: Radius.xl, overflow: 'hidden' }}>
          {FONT_OPTIONS.map((opt, i) => (
            <TouchableOpacity
              key={i}
              style={[
                styles.optionRow,
                { backgroundColor: Colors[theme].surface },
                i < FONT_OPTIONS.length - 1 && { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border },
              ]}
              onPress={() => setFontScale(opt.scale)}
              activeOpacity={0.7}
            >
              <Typography variant="body" style={styles.optionLabel}>{opt.label}</Typography>
              {fontScale === opt.scale && (
                <Ionicons name="checkmark-circle" size={24} color={Colors[theme].primary} />
              )}
              {fontScale !== opt.scale && (
                <Ionicons name="ellipse-outline" size={24} color={Colors[theme].icon} />
              )}
            </TouchableOpacity>
          ))}
        </View>
      </View>

    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingTop: 60,
    paddingBottom: 16,
    paddingHorizontal: 20,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: 'rgba(0,0,0,0.05)',
  },
  backButton: {
    width: 40,
    height: 40,
    borderRadius: 20,
    justifyContent: 'center',
    alignItems: 'center',
  },
  previewContainer: {
    padding: 20,
    paddingTop: 32,
    paddingBottom: 40,
    borderBottomLeftRadius: 32,
    borderBottomRightRadius: 32,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.05,
    shadowRadius: 12,
    elevation: 4,
  },
  previewLabel: {
    textAlign: 'center',
    letterSpacing: 1.5,
    marginBottom: 24,
  },
  receiverRow: {
    flexDirection: 'row',
    justifyContent: 'flex-start',
    marginBottom: 16,
  },
  receiverBubble: {
    maxWidth: '80%',
    padding: 12,
    paddingBottom: 8,
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    borderBottomLeftRadius: 6,
    borderBottomRightRadius: 20,
  },
  senderRow: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
  },
  senderBubble: {
    maxWidth: '80%',
    padding: 12,
    paddingBottom: 8,
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    borderBottomLeftRadius: 20,
    borderBottomRightRadius: 6,
  },
  timestamp: {
    fontSize: 9,
    fontFamily: 'Inter_400Regular',
    lineHeight: 12,
    alignSelf: 'flex-end',
    marginTop: 4,
  },
  optionsContainer: {
    padding: 20,
    marginTop: 16,
  },
  optionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingVertical: 18,
    paddingHorizontal: 20,
  },
  optionLabel: {
    flex: 1,
  },
});
