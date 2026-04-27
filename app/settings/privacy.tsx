import { View, StyleSheet, ScrollView, Switch, TouchableOpacity } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useEffect } from 'react';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useMutation, useQuery } from 'convex/react';
import { api } from '@/convex/_generated/api';

export default function PrivacySettingsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const me = useQuery(api.users.me);
  const updateSettings = useMutation(api.users.updateSettings);

  const [receipts, setReceipts] = useState(true);
  const [lastSeen, setLastSeen] = useState(true);

  useEffect(() => {
    if (me?.settings) {
       setReceipts(me.settings.readReceipts);
       setLastSeen(me.settings.lastSeen);
    }
  }, [me?.settings]);

  const toggleReceipts = (val: boolean) => {
    setReceipts(val);
    updateSettings({ readReceipts: val, lastSeen }).catch(console.error);
  };

  const toggleLastSeen = (val: boolean) => {
    setLastSeen(val);
    updateSettings({ readReceipts: receipts, lastSeen: val }).catch(console.error);
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      <View style={[styles.header, { borderBottomColor: Colors[theme].border }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.backButton}>
          <Ionicons name="arrow-back" size={24} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="heading" weight="semiBold">Privacy</Typography>
      </View>

      <ScrollView contentContainerStyle={styles.scrollContent}>
        <Typography variant="small" color="secondary" style={styles.sectionTitle}>ACTIVITY STATUS</Typography>
        
        <View style={[styles.settingBlock, { backgroundColor: Colors[theme].surface }]}>
          <View style={[styles.settingRow, { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border }]}>
            <View>
              <Typography variant="body" weight="semiBold">Read Receipts</Typography>
              <Typography variant="small" color="secondary">Let others know when you've read their messages</Typography>
            </View>
            <Switch
              value={receipts}
              onValueChange={toggleReceipts}
              trackColor={{ true: Colors[theme].primary }}
            />
          </View>

          <View style={styles.settingRow}>
            <View>
              <Typography variant="body" weight="semiBold">Last Seen</Typography>
              <Typography variant="small" color="secondary">Display when you were last active</Typography>
            </View>
            <Switch
              value={lastSeen}
              onValueChange={toggleLastSeen}
              trackColor={{ true: Colors[theme].primary }}
            />
          </View>
        </View>

        <Typography variant="small" color="secondary" style={styles.sectionTitle}>CONNECTIONS</Typography>

        <View style={[styles.settingBlock, { backgroundColor: Colors[theme].surface }]}>
          <TouchableOpacity style={styles.settingRow} onPress={() => router.push('/settings/blocked' as any)}>
             <Typography variant="body" weight="semiBold">Blocked Contacts</Typography>
             <Ionicons name="chevron-forward" size={20} color={Colors[theme].icon} />
          </TouchableOpacity>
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
  settingRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: 16,
  }
});
