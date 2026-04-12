import { View, StyleSheet, ScrollView, Switch, TouchableOpacity } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useEffect } from 'react';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import * as SecureStore from 'expo-secure-store';

export default function NotificationsSettingsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const [messageAlerts, setMessageAlerts] = useState(true);
  const [vibrate, setVibrate] = useState(true);
  const [previewMessages, setPreviewMessages] = useState(true);

  useEffect(() => {
    SecureStore.getItemAsync('settings_msgAlerts').then(val => { if (val !== null) setMessageAlerts(val === 'true') });
    SecureStore.getItemAsync('settings_vibrate').then(val => { if (val !== null) setVibrate(val === 'true') });
    SecureStore.getItemAsync('settings_previewMessages').then(val => { if (val !== null) setPreviewMessages(val === 'true') });
  }, []);

  const toggleSetting = (key: string, val: boolean, setter: (v: boolean) => void) => {
    setter(val);
    SecureStore.setItemAsync(key, String(val));
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      <View style={[styles.header, { borderBottomColor: Colors[theme].border }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.backButton}>
          <Ionicons name="arrow-back" size={24} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="heading" weight="semiBold">Notifications</Typography>
      </View>

      <ScrollView contentContainerStyle={styles.scrollContent}>
        <Typography variant="small" color="secondary" style={styles.sectionTitle}>MESSAGES</Typography>

        <View style={[styles.settingBlock, { backgroundColor: Colors[theme].surface }]}>
          <View style={[styles.settingRow, { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border }]}>
            <View style={styles.settingText}>
              <Typography variant="body" weight="semiBold">Message Alerts</Typography>
              <Typography variant="small" color="secondary">Show notifications for new messages</Typography>
            </View>
            <Switch
              value={messageAlerts}
              onValueChange={(val) => toggleSetting('settings_msgAlerts', val, setMessageAlerts)}
              trackColor={{ true: Colors[theme].primary }}
            />
          </View>

          <View style={[styles.settingRow, { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border }]}>
            <View style={styles.settingText}>
              <Typography variant="body" weight="semiBold">Message Preview</Typography>
              <Typography variant="small" color="secondary">Show message content in notifications</Typography>
            </View>
            <Switch
              value={previewMessages}
              onValueChange={(val) => toggleSetting('settings_previewMessages', val, setPreviewMessages)}
              trackColor={{ true: Colors[theme].primary }}
            />
          </View>

          <View style={styles.settingRow}>
            <View style={styles.settingText}>
              <Typography variant="body" weight="semiBold">Vibrate</Typography>
              <Typography variant="small" color="secondary">Vibrate on new messages</Typography>
            </View>
            <Switch
              value={vibrate}
              onValueChange={(val) => toggleSetting('settings_vibrate', val, setVibrate)}
              trackColor={{ true: Colors[theme].primary }}
            />
          </View>
        </View>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingTop: 60,
    paddingBottom: 16,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  backButton: { marginRight: 15 },
  scrollContent: { padding: 20 },
  sectionTitle: { marginTop: 24, marginBottom: 8, paddingHorizontal: 12 },
  settingBlock: {
    borderRadius: 12,
    overflow: 'hidden',
  },
  settingText: { flex: 1, marginRight: 12 },
  settingRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: 16,
  }
});
