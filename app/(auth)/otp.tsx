import { View, StyleSheet, KeyboardAvoidingView, Platform, TouchableOpacity } from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Input } from '@/components/ui/Input';
import { Button } from '@/components/ui/Button';
import { useSignIn, useSignUp } from '@clerk/clerk-expo';

export default function OTPScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { email, action } = useLocalSearchParams<{ email: string, action: string }>();
  
  const [code, setCode] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const { signIn, setActive: setSignInActive } = useSignIn();
  const { signUp, setActive: setSignUpActive } = useSignUp();

  const handleVerify = async () => {
    if (code.length !== 6) {
      setError('Please enter a valid 6-digit code');
      return;
    }

    setLoading(true);
    setError('');

    try {
      if (action === 'signin') {
        const completeSignIn = await signIn!.attemptFirstFactor({
          strategy: 'email_code',
          code,
        });
        
        console.log("SignIn Attempt Result:", completeSignIn.status);

        if (completeSignIn.status === 'complete') {
          await setSignInActive!({ session: completeSignIn.createdSessionId });
          return; // Skip turning off loading so layout can redirect
        } else {
          console.warn("SignIn not complete:", JSON.stringify(completeSignIn, null, 2));
          setError('Invalid OTP or missing requirements');
        }
      } else if (action === 'signup') {
        const completeSignUp = await signUp!.attemptEmailAddressVerification({
          code,
        });
        
        console.log("SignUp Attempt Result:", completeSignUp.status);

        if (completeSignUp.status === 'complete') {
          await setSignUpActive!({ session: completeSignUp.createdSessionId });
          return; // Skip turning off loading so layout can redirect
        } else {
          console.warn("SignUp not complete:", JSON.stringify(completeSignUp, null, 2));
          // If the status is missing_requirements, might need to collect name
          if (completeSignUp.status === 'missing_requirements') {
             router.push('/(auth)/setup-profile' as any);
             return;
          }
          setError('Invalid OTP');
        }
      }
    } catch (err: any) {
      console.error("Verification Error:", JSON.stringify(err, null, 2));
      setError(err.errors?.[0]?.longMessage || 'Verification failed');
    } finally {
      // Only runs if we didn't explicitly return above (meaning an error occurred)
      setLoading(false);
    }
  };

  return (
    <KeyboardAvoidingView 
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      style={[styles.container, { backgroundColor: Colors[theme].background }]}
    >
      <View style={styles.content}>
        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Verify your email
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Enter the 6-digit code we sent to {email}.
        </Typography>

        <Input
          placeholder="000000"
          value={code}
          onChangeText={(text) => {
            setCode(text);
            setError('');
          }}
          keyboardType="number-pad"
          maxLength={6}
          error={error}
          style={styles.input}
        />

        <Button 
          label="Verify" 
          onPress={handleVerify} 
          disabled={code.length < 6 || loading}
          loading={loading}
          style={styles.button}
        />

        <TouchableOpacity 
          style={styles.resendButton}
          onPress={() => router.back()}
        >
          <Typography variant="body" weight="semiBold" color="primary">
            Change email address
          </Typography>
        </TouchableOpacity>
      </View>
    </KeyboardAvoidingView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { flex: 1, padding: 24, justifyContent: 'center' },
  title: { marginBottom: 8 },
  subtitle: { marginBottom: 32 },
  input: { fontSize: 24, letterSpacing: 8, textAlign: 'center' },
  button: { marginTop: 16 },
  resendButton: { marginTop: 24, alignItems: 'center' },
});
