import { View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity, TextInput, Animated } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useRef, useEffect } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { sendPhoneOtp } from '@/hooks/use-unified-auth';

export default function LoginScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const [phone, setPhone] = useState('');
  const [countryCode] = useState('91');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const fadeAnim = useRef(new Animated.Value(0)).current;
  const slideAnim = useRef(new Animated.Value(30)).current;

  useEffect(() => {
    Animated.parallel([
      Animated.timing(fadeAnim, { toValue: 1, duration: 600, useNativeDriver: true }),
      Animated.timing(slideAnim, { toValue: 0, duration: 600, useNativeDriver: true }),
    ]).start();
  }, []);

  const fullPhone = `${countryCode}${phone.replace(/\D/g, '')}`;

  const handleSendOtp = async () => {
    if (phone.replace(/\D/g, '').length < 10) {
      setError('Enter a valid 10-digit mobile number');
      return;
    }
    setLoading(true);
    setError('');
    try {
      const { reqId } = await sendPhoneOtp(fullPhone);
      router.push({
        pathname: '/(auth)/phone-otp',
        params: { phone: fullPhone, reqId },
      } as any);
    } catch (err: any) {
      setError(err.message || 'Failed to send OTP');
    } finally {
      setLoading(false);
    }
  };

  return (
    <KeyboardAvoidingView
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      <Animated.View style={[styles.content, { opacity: fadeAnim, transform: [{ translateY: slideAnim }] }]}>
        {/* Header with gradient icon */}
        <View style={styles.headerSection}>
          <LinearGradient
            colors={Colors[theme].gradient}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={styles.iconBg}
          >
            <Ionicons name="chatbubbles" size={36} color="#FFFFFF" />
          </LinearGradient>
          <Typography variant="title" weight="semiBold" style={styles.title}>
            Welcome to Arsh
          </Typography>
          <Typography variant="body" color="secondary" style={styles.subtitle}>
            Enter your phone number to get started
          </Typography>
        </View>

        {/* Phone input */}
        <View style={styles.inputSection}>
          <Typography variant="small" weight="semiBold" color="secondary" style={styles.inputLabel}>
            PHONE NUMBER
          </Typography>
          <View style={[styles.phoneRow, { backgroundColor: Colors[theme].inputBg, borderColor: error ? Colors[theme].error : (phone.length > 0 ? Colors[theme].primary : 'transparent') }]}>
            <View style={[styles.countryBox, { borderRightColor: Colors[theme].border }]}>
              <Typography variant="body" weight="semiBold" style={{ color: Colors[theme].text }}>
                +{countryCode}
              </Typography>
            </View>
            <TextInput
              style={[styles.phoneInput, { color: Colors[theme].text }]}
              placeholder="98765 43210"
              placeholderTextColor={Colors[theme].textSecondary}
              value={phone}
              onChangeText={(t) => { setPhone(t); setError(''); }}
              keyboardType="phone-pad"
              maxLength={15}
            />
          </View>
          {!!error && (
            <Typography variant="caption" style={[styles.errorText, { color: Colors[theme].error }]}>
              {error}
            </Typography>
          )}
        </View>

        <Button
          label="Send OTP"
          onPress={handleSendOtp}
          disabled={phone.replace(/\D/g, '').length < 10 || loading}
          loading={loading}
          icon={<Ionicons name="arrow-forward" size={18} color="#FFFFFF" />}
          style={styles.ctaButton}
        />

        {/* Divider */}
        <View style={styles.dividerRow}>
          <View style={[styles.divider, { backgroundColor: Colors[theme].border }]} />
          <Typography variant="caption" color="secondary" style={styles.dividerText}>OR</Typography>
          <View style={[styles.divider, { backgroundColor: Colors[theme].border }]} />
        </View>

        {/* Email fallback */}
        <Button
          variant="secondary"
          label="Continue with Email"
          onPress={() => router.push('/(auth)/email' as any)}
          icon={<Ionicons name="mail-outline" size={18} color={Colors[theme].text} />}
        />
      </Animated.View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { flex: 1, padding: Spacing.lg, justifyContent: 'center' },
  headerSection: { alignItems: 'center', marginBottom: 40 },
  iconBg: {
    width: 72,
    height: 72,
    borderRadius: 24,
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 20,
  },
  title: { marginBottom: 8, textAlign: 'center' },
  subtitle: { textAlign: 'center' },
  inputSection: { marginBottom: Spacing.md },
  inputLabel: { marginBottom: 8, marginLeft: 4, letterSpacing: 1 },
  phoneRow: {
    flexDirection: 'row',
    alignItems: 'center',
    borderWidth: 1.5,
    borderRadius: Radius.lg,
    overflow: 'hidden',
    height: 56,
  },
  countryBox: {
    paddingHorizontal: 16,
    borderRightWidth: 1,
    height: '100%',
    justifyContent: 'center',
  },
  phoneInput: {
    flex: 1,
    paddingHorizontal: 16,
    fontSize: 17,
    height: '100%',
    letterSpacing: 1,
  },
  errorText: { marginTop: 6, marginLeft: 4 },
  ctaButton: { marginBottom: 8 },
  dividerRow: { flexDirection: 'row', alignItems: 'center', marginVertical: 20 },
  divider: { flex: 1, height: 1 },
  dividerText: { marginHorizontal: 16, letterSpacing: 2 },
});
