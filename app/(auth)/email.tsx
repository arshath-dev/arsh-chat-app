import { View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity, Animated } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useRef, useEffect } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useSignIn, useSignUp } from '@clerk/clerk-expo';

export default function EmailLoginScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const [emailAddress, setEmailAddress] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const { signIn } = useSignIn();
  const { signUp } = useSignUp();

  const fadeAnim = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 500, useNativeDriver: true }).start();
  }, []);

  const handleContinue = async () => {
    if (!signIn || !signUp) return;
    setLoading(true);
    setError('');

    try {
      const email = emailAddress.trim();
      const { supportedFirstFactors } = await signIn.create({ identifier: email });
      const isEmailFactor = supportedFirstFactors?.find((f) => f.strategy === 'email_code');
      const { emailAddressId } = isEmailFactor as any;
      await signIn.prepareFirstFactor({ strategy: 'email_code', emailAddressId });
      router.push({ pathname: '/(auth)/otp', params: { email, action: 'signin' } } as any);
    } catch (err: any) {
      if (err.errors?.[0]?.code === 'form_identifier_not_found') {
        try {
          const email = emailAddress.trim();
          await signUp.create({ emailAddress: email });
          await signUp.prepareEmailAddressVerification({ strategy: 'email_code' });
          router.push({ pathname: '/(auth)/otp', params: { email, action: 'signup' } } as any);
        } catch (signupErr: any) {
          setError(signupErr.errors?.[0]?.message || 'Sign up failed');
        }
      } else {
        setError(err.errors?.[0]?.message || 'Sign in failed');
      }
    } finally {
      setLoading(false);
    }
  };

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
            <Ionicons name="mail" size={32} color="#FFFFFF" />
          </LinearGradient>
        </View>

        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Sign in with Email
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          We'll send you a verification code
        </Typography>

        <Input
          label="Email Address"
          placeholder="you@hello.com"
          value={emailAddress}
          onChangeText={(text) => { setEmailAddress(text); setError(''); }}
          keyboardType="email-address"
          autoCapitalize="none"
          error={error}
        />

        <Button
          label="Continue"
          onPress={handleContinue}
          disabled={!emailAddress.includes('@') || loading}
          loading={loading}
          icon={<Ionicons name="arrow-forward" size={18} color="#FFFFFF" />}
          style={styles.button}
        />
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
  button: { marginTop: 8 },
});
