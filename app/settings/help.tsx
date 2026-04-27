import { View, StyleSheet, ScrollView, TouchableOpacity } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import * as Linking from 'expo-linking';

export default function HelpSettingsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const handleSupport = () => {
     Linking.openURL('mailto:support@arsh.com');
  };

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      <View style={[styles.header, { borderBottomColor: Colors[theme].border }]}>
        <TouchableOpacity onPress={() => router.back()} style={styles.backButton}>
          <Ionicons name="arrow-back" size={24} color={Colors[theme].text} />
        </TouchableOpacity>
        <Typography variant="heading" weight="semiBold">Help Center</Typography>
      </View>

      <ScrollView contentContainerStyle={styles.scrollContent}>
        <View style={styles.logoContainer}>
            <Ionicons name="help-buoy" size={64} color={Colors[theme].primary} />
            <Typography variant="heading" weight="semiBold" style={{marginTop: 10}}>Arsh Chat Support</Typography>
            <Typography variant="body" color="secondary">Version 1.0.0</Typography>
        </View>

        <Typography variant="small" color="secondary" style={styles.sectionTitle}>CONTACT</Typography>
        
        <View style={[styles.settingBlock, { backgroundColor: Colors[theme].surface }]}>
          <TouchableOpacity style={[styles.settingRow, { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: Colors[theme].border }]} onPress={handleSupport}>
             <View style={{flexDirection: 'row', alignItems: 'center'}}>
                 <Ionicons name="mail" size={20} color={Colors[theme].primary} style={{marginRight: 10}} />
                 <Typography variant="body" weight="semiBold">Email Support</Typography>
             </View>
             <Ionicons name="chevron-forward" size={20} color={Colors[theme].icon} />
          </TouchableOpacity>

          <TouchableOpacity style={styles.settingRow} onPress={() => Linking.openURL('https://arsh.com/terms')}>
             <View style={{flexDirection: 'row', alignItems: 'center'}}>
                 <Ionicons name="document-text" size={20} color={Colors[theme].primary} style={{marginRight: 10}} />
                 <Typography variant="body" weight="semiBold">Terms and Policies</Typography>
             </View>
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
  logoContainer: { alignItems: 'center', marginVertical: 40 },
  sectionTitle: { marginTop: 10, marginBottom: 8, paddingHorizontal: 12 },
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
