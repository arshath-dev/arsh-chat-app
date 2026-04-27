import React, { useState, useRef, useEffect } from 'react';
import {
  View, StyleSheet, KeyboardAvoidingView, Platform,
  TouchableOpacity, Animated, TextInput, Pressable,
} from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useSignUp } from '@clerk/clerk-expo';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';

export default function OTPScreen() {
  const router = useRouter();
  const { email } = useLocalSearchParams();
  const theme = useColorScheme() ?? 'light';

  const [code, setCode] = useState(['', '', '', '', '', '']);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [focusedIndex, setFocusedIndex] = useState<number | null>(null);

  const { signUp, setActive, isLoaded } = useSignUp();
  const inputRefs = useRef<(TextInput | null)[]>([]);

  const fadeAnim = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 400, useNativeDriver: true }).start();
    // Auto-focus first box on mount
    setTimeout(() => inputRefs.current[0]?.focus(), 300);
  }, []);

  const handleVerify = async () => {
    const fullCode = code.join('');
    if (fullCode.length < 6 || !isLoaded || !signUp) return;

    setLoading(true);
    setError('');

    try {
      const signUpAttempt = await signUp.attemptEmailAddressVerification({ code: fullCode });

      if (signUpAttempt.status === 'complete') {
        await setActive({ session: signUpAttempt.createdSessionId });
        router.replace('/(auth)/setup-profile');
      } else {
        setError('Verification failed. Please try again.');
      }
    } catch (err: any) {
      setError(err.errors?.[0]?.message || 'Invalid verification code');
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (text: string, index: number) => {
    setError('');
    // Only keep the last digit typed (handles paste too)
    const digit = text.replace(/[^0-9]/g, '').slice(-1);
    const newCode = [...code];
    newCode[index] = digit;
    setCode(newCode);

    // Auto-advance to next box
    if (digit && index < 5) {
      inputRefs.current[index + 1]?.focus();
    }
  };

  const handleKeyPress = (e: any, index: number) => {
    if (e.nativeEvent.key === 'Backspace') {
      if (code[index]) {
        // Clear current box
        const newCode = [...code];
        newCode[index] = '';
        setCode(newCode);
      } else if (index > 0) {
        // Move to previous and clear it
        const newCode = [...code];
        newCode[index - 1] = '';
        setCode(newCode);
        inputRefs.current[index - 1]?.focus();
      }
    }
  };

  const c = Colors[theme];
  const filled = code.join('').length;

  return (
    <KeyboardAvoidingView
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      style={[styles.container, { backgroundColor: c.background }]}
      keyboardVerticalOffset={Platform.OS === 'ios' ? 0 : 20}
    >
      <Animated.View style={[styles.content, { opacity: fadeAnim }]}>
        <TouchableOpacity
          style={[styles.backBtn, { backgroundColor: c.inputBg }]}
          onPress={() => router.back()}
        >
          <Ionicons name="arrow-back" size={22} color={c.text} />
        </TouchableOpacity>

        <View style={styles.iconSection}>
          <View style={[styles.iconWrap, { backgroundColor: c.primary + '18' }]}>
            <Ionicons name="mail-open" size={32} color={c.primary} />
          </View>
        </View>

        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Check your email
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          We sent a 6-digit code to{'\n'}
          <Typography variant="body" weight="semiBold" color="primary">{email}</Typography>
        </Typography>

        {/* OTP digit boxes — each is a real visible TextInput */}
        <View style={styles.codeContainer}>
          {code.map((digit, index) => {
            const isFocused = focusedIndex === index;
            return (
              <TextInput
                key={index}
                ref={(ref) => { inputRefs.current[index] = ref; }}
                style={[
                  styles.digitBox,
                  {
                    backgroundColor: c.inputBg,
                    color: c.text,
                    borderColor: error
                      ? c.error
                      : isFocused
                        ? c.primary
                        : digit
                          ? c.primary + '80'
                          : 'transparent',
                  },
                ]}
                value={digit}
                onChangeText={(text) => handleChange(text, index)}
                onKeyPress={(e) => handleKeyPress(e, index)}
                onFocus={() => setFocusedIndex(index)}
                onBlur={() => setFocusedIndex(null)}
                keyboardType="number-pad"
                maxLength={1}
                caretHidden
                selectTextOnFocus
              />
            );
          })}
        </View>

        {/* Progress indicator */}
        <View style={styles.progressRow}>
          {code.map((d, i) => (
            <View
              key={i}
              style={[
                styles.progressDot,
                { backgroundColor: d ? c.primary : c.border }
              ]}
            />
          ))}
        </View>

        {error ? (
          <Typography variant="small" color="error" style={styles.errorText}>
            {error}
          </Typography>
        ) : null}

        <Button
          label="Verify Code"
          onPress={handleVerify}
          disabled={filled < 6 || loading}
          loading={loading}
          style={styles.button}
        />

        <TouchableOpacity
          style={styles.resendBtn}
          onPress={async () => {
            if (!signUp) return;
            try {
              await signUp.prepareEmailAddressVerification({ strategy: 'email_code' });
              Alert.alert('Code Sent', 'A new verification code has been sent.');
            } catch (err: any) {
              Alert.alert('Error', err.errors?.[0]?.message || 'Could not resend code');
            }
          }}
        >
          <Typography variant="small" weight="semiBold" color="secondary">
            Didn't receive it?{' '}
            <Typography variant="small" weight="semiBold" color="primary">Resend</Typography>
          </Typography>
        </TouchableOpacity>
      </Animated.View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { flex: 1, padding: Spacing.xl, justifyContent: 'center' },
  backBtn: {
    position: 'absolute', top: 60, left: 20,
    width: 40, height: 40, borderRadius: 20,
    justifyContent: 'center', alignItems: 'center',
  },
  iconSection: { alignItems: 'center', marginBottom: 24 },
  iconWrap: { width: 72, height: 72, borderRadius: 36, justifyContent: 'center', alignItems: 'center' },
  title: { marginBottom: 8, textAlign: 'center' },
  subtitle: { marginBottom: 40, textAlign: 'center', lineHeight: 22 },
  codeContainer: {
    flexDirection: 'row',
    justifyContent: 'center',
    gap: 10,
    marginBottom: 16,
  },
  digitBox: {
    width: 50,
    height: 60,
    borderRadius: Radius.lg,
    borderWidth: 2,
    fontSize: 26,
    fontWeight: '700',
    textAlign: 'center',
  },
  progressRow: {
    flexDirection: 'row',
    justifyContent: 'center',
    gap: 6,
    marginBottom: 24,
  },
  progressDot: {
    width: 6,
    height: 6,
    borderRadius: 3,
  },
  errorText: { textAlign: 'center', marginBottom: 16 },
  button: { marginTop: 8 },
  resendBtn: { alignItems: 'center', marginTop: 24, padding: 8 },
});
