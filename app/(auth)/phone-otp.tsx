import { View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity, Animated } from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { useState, useRef, useEffect } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { verifyPhoneOtp, usePhoneToken } from '@/hooks/use-unified-auth';

export default function PhoneOtpScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { phone, reqId } = useLocalSearchParams<{ phone: string; reqId: string }>();
  const { setPhoneToken } = usePhoneToken();

  const [otp, setOtp] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const fadeAnim = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 500, useNativeDriver: true }).start();
  }, []);

  const handleVerify = async () => {
    if (otp.length < 4) {
      setError('Enter the OTP sent to your number');
      return;
    }
    setLoading(true);
    setError('');
    try {
      const { token } = await verifyPhoneOtp(reqId, otp, phone);
      await setPhoneToken(token);
    } catch (err: any) {
      setError(err.message || 'Invalid OTP, please try again');
      setLoading(false);
    }
  };

  const maskedPhone = phone ? `+${phone.slice(0, 2)} ••••• ${phone.slice(-5)}` : '';

  return (
    <KeyboardAvoidingView
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      <Animated.View style={[styles.content, { opacity: fadeAnim }]}>
        <TouchableOpacity style={[styles.backBtn, { backgroundColor: Colors[theme].inputBg }]} onPress={() => router.back()}>
          <Ionicons name="arrow-back" size={22} color={Colors[theme].text} />
        </TouchableOpacity>

        <View style={styles.iconSection}>
          <LinearGradient
            colors={Colors[theme].gradient}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={styles.iconBg}
          >
            <Ionicons name="shield-checkmark" size={32} color="#FFFFFF" />
          </LinearGradient>
        </View>

        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Verify your number
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Enter the code sent to {maskedPhone}
        </Typography>

        <Input
          label="OTP Code"
          placeholder="• • • • • •"
          value={otp}
          onChangeText={(t) => { setOtp(t.replace(/\D/g, '')); setError(''); }}
          keyboardType="number-pad"
          maxLength={6}
          error={error}
          style={styles.otpInput}
        />

        <Button
          label="Verify & Sign In"
          onPress={handleVerify}
          disabled={otp.length < 4 || loading}
          loading={loading}
          icon={<Ionicons name="checkmark-circle" size={18} color="#FFFFFF" />}
          style={styles.button}
        />

        <TouchableOpacity style={styles.resend} onPress={() => router.back()}>
          <Typography variant="body" color="accent" weight="semiBold">
            Change number / Resend
          </Typography>
        </TouchableOpacity>
      </Animated.View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { flex: 1, padding: Spacing.lg, justifyContent: 'center' },
  backBtn: { position: 'absolute', top: 60, left: 20, width: 40, height: 40, borderRadius: 20, justifyContent: 'center', alignItems: 'center' },
  iconSection: { alignItems: 'center', marginBottom: 24 },
  iconBg: { width: 72, height: 72, borderRadius: 24, justifyContent: 'center', alignItems: 'center' },
  title: { marginBottom: 8, textAlign: 'center' },
  subtitle: { marginBottom: 32, textAlign: 'center' },
  otpInput: { fontSize: 24, letterSpacing: 8, textAlign: 'center' },
  button: { marginTop: 8 },
  resend: { marginTop: 24, alignItems: 'center' },
});
