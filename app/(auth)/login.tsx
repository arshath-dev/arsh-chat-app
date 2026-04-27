import { View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity, Animated } from 'react-native';
import { useRouter } from 'expo-router';
import { useState, useRef, useEffect } from 'react';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useSignIn } from '@clerk/clerk-expo';
import { CustomAlert as Alert } from '@/components/ui/CustomAlert';

export default function LoginScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { signIn, setActive, isLoaded } = useSignIn();

  const [emailAddress, setEmailAddress] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const fadeAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 400, useNativeDriver: true }).start();
  }, []);

  const onSignInPress = async () => {
    if (!isLoaded) return;
    setLoading(true);
    setError('');

    try {
      const signInAttempt = await signIn.create({
        identifier: emailAddress.trim(),
        password,
      });

      if (signInAttempt.status === 'complete') {
        await setActive({ session: signInAttempt.createdSessionId });
        router.replace('/(tabs)');
      } else {
        // If further steps are required (like MFA), handle it or show error
        setError('Additional verification required. This app only supports password login.');
      }
    } catch (err: any) {
      console.error(JSON.stringify(err, null, 2));
      setError(err.errors?.[0]?.message || 'Sign in failed. Please check your credentials.');
    } finally {
      setLoading(false);
    }
  };

  const handleForgotPassword = () => {
    Alert.alert("Reset Password", "Please contact support to reset your password in this beta version.", [{ text: "OK" }]);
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
          Welcome back
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Enter your details to sign in to your account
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
            placeholder="••••••••"
            value={password}
            onChangeText={(text) => { setPassword(text); setError(''); }}
            secureTextEntry
            autoCapitalize="none"
          />

          {error ? (
            <Typography variant="small" color="error" style={styles.errorText}>
              {error}
            </Typography>
          ) : null}

          <TouchableOpacity style={styles.forgotBtn} onPress={handleForgotPassword}>
            <Typography variant="small" weight="semiBold" color="primary">
              Forgot password?
            </Typography>
          </TouchableOpacity>

          <Button
            label="Log In"
            onPress={onSignInPress}
            disabled={!emailAddress.includes('@') || password.length < 6 || loading}
            loading={loading}
            style={styles.button}
          />
        </View>

        <View style={styles.footer}>
          <Typography variant="body" color="secondary">Don't have an account? </Typography>
          <TouchableOpacity onPress={() => router.replace('/(auth)/register')}>
            <Typography variant="body" weight="semiBold" color="primary">Create one</Typography>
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
  errorText: { marginTop: -4, marginBottom: 4 },
  forgotBtn: { alignSelf: 'flex-end', marginBottom: 16 },
  button: { marginTop: 8 },
  footer: { flexDirection: 'row', justifyContent: 'center', marginTop: 40 },
});
