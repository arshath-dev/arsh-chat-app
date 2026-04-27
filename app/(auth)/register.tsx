import { View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity, Animated } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useRef, useEffect } from 'react';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useSignUp } from '@clerk/clerk-expo';

export default function RegisterScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { signUp, isLoaded } = useSignUp();

  const [emailAddress, setEmailAddress] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const fadeAnim = useRef(new Animated.Value(0)).current;

  const isStrongPassword = (pw: string) => {
    return (
      pw.length >= 8 &&
      /[A-Z]/.test(pw) &&
      /[a-z]/.test(pw) &&
      /[0-9]/.test(pw) &&
      /[^A-Za-z0-9]/.test(pw)
    );
  };
  const isPasswordValid = isStrongPassword(password);

  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 400, useNativeDriver: true }).start();
  }, []);

  const onSignUpPress = async () => {
    if (!isLoaded) return;
    setLoading(true);
    setError('');

    try {
      await signUp.create({
        emailAddress: emailAddress.trim(),
        password,
      });

      // Prepare email address verification
      await signUp.prepareEmailAddressVerification({ strategy: 'email_code' });

      // Navigate to OTP screen for email verification
      router.push({ pathname: '/(auth)/otp', params: { email: emailAddress.trim(), action: 'signup' } } as any);
    } catch (err: any) {
      console.error(JSON.stringify(err, null, 2));
      setError(err.errors?.[0]?.message || 'Sign up failed. Please check your information.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <KeyboardAvoidingView
      behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      <Animated.View style={[styles.content, { opacity: fadeAnim }]}>
        <TouchableOpacity style={[styles.backBtn, { backgroundColor: Colors[theme].inputBg }]} onPress={() => router.back()}>
          <Ionicons name="arrow-back" size={22} color={Colors[theme].text} />
        </TouchableOpacity>

        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Create Account
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Sign up to get started and find your friends
        </Typography>

        <View style={styles.form}>
          <Input
            label="Email Address"
            placeholder="you@hello.com"
            value={emailAddress}
            onChangeText={(text) => { setEmailAddress(text); setError(''); }}
            keyboardType="email-address"
            autoCapitalize="none"
            autoCorrect={false}
          />

          <Input
            label="Password"
            placeholder="Create a strong password"
            value={password}
            onChangeText={(text) => { setPassword(text); setError(''); }}
            secureTextEntry
            autoCapitalize="none"
          />
          <Typography 
            variant="caption" 
            color={password.length > 0 && !isPasswordValid ? "error" : "secondary"} 
            style={{ marginTop: -8, marginLeft: 4 }}
          >
            {password.length > 0 && !isPasswordValid 
              ? "Include 8+ chars, uppercase, lowercase, number, & symbol" 
              : "8+ chars, mix of letters, numbers & symbols"}
          </Typography>

          {error ? (
            <Typography variant="small" color="error" style={styles.errorText}>
              {error}
            </Typography>
          ) : null}

          <Button
            label="Continue"
            onPress={onSignUpPress}
            disabled={!emailAddress.includes('@') || !isPasswordValid || loading}
            loading={loading}
            style={styles.button}
            icon={<Ionicons name="arrow-forward" size={18} color="#FFFFFF" />}
          />
        </View>

        <View style={styles.footer}>
          <Typography variant="body" color="secondary">Already have an account? </Typography>
          <TouchableOpacity onPress={() => router.replace('/(auth)/login')}>
            <Typography variant="body" weight="semiBold" color="primary">Log in</Typography>
          </TouchableOpacity>
        </View>

      </Animated.View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { flex: 1, padding: Spacing.xl, paddingTop: 120 },
  backBtn: { position: 'absolute', top: 60, left: 20, width: 40, height: 40, borderRadius: 20, justifyContent: 'center', alignItems: 'center' },
  title: { marginBottom: 8, fontSize: 32 },
  subtitle: { marginBottom: 40 },
  form: { gap: 16 },
  errorText: { marginTop: 4, marginBottom: 4 },
  button: { marginTop: 16 },
  footer: { flexDirection: 'row', justifyContent: 'center', marginTop: 40 },
});
