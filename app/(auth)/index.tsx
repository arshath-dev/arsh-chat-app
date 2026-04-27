import { View, StyleSheet, TouchableOpacity, Animated } from 'react-native';
import { useRouter } from 'expo-router';
import { useRef, useEffect } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';

export default function WelcomeScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const fadeAnim = useRef(new Animated.Value(0)).current;
  const slideAnim = useRef(new Animated.Value(30)).current;

  useEffect(() => {
    Animated.parallel([
      Animated.timing(fadeAnim, { toValue: 1, duration: 800, useNativeDriver: true }),
      Animated.spring(slideAnim, { toValue: 0, tension: 50, friction: 8, useNativeDriver: true }),
    ]).start();
  }, []);

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      <Animated.View style={[styles.content, { opacity: fadeAnim, transform: [{ translateY: slideAnim }] }]}>
        
        <View style={styles.iconSection}>
          <LinearGradient
            colors={Colors[theme].gradient}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={styles.iconBg}
          >
            <Ionicons name="chatbubbles" size={42} color="#FFFFFF" />
          </LinearGradient>
        </View>

        <Typography variant="heading" weight="semiBold" style={styles.title}>
          Welcome to Spark
        </Typography>
        <Typography variant="body" color="secondary" style={styles.subtitle}>
          Connect, chat, and spark meaningful relationships.
        </Typography>

        <View style={styles.buttonContainer}>
          <Button
            label="Log In"
            onPress={() => router.push('/(auth)/login')}
            icon={<Ionicons name="log-in-outline" size={20} color="#FFFFFF" />}
            style={styles.button}
          />
          
          <TouchableOpacity 
            style={[styles.secondaryButton, { backgroundColor: Colors[theme].surfaceElevated, borderColor: Colors[theme].border }]}
            onPress={() => router.push('/(auth)/register')}
            activeOpacity={0.7}
          >
            <Ionicons name="person-add-outline" size={20} color={Colors[theme].text} style={{ marginRight: 8 }} />
            <Typography variant="body" weight="semiBold">Create Account</Typography>
          </TouchableOpacity>
        </View>

      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  content: { 
    flex: 1, 
    padding: Spacing.xl, 
    justifyContent: 'center',
    alignItems: 'center'
  },
  iconSection: { marginBottom: 32 },
  iconBg: { 
    width: 96, 
    height: 96, 
    borderRadius: 32, 
    justifyContent: 'center', 
    alignItems: 'center',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 10 },
    shadowOpacity: 0.15,
    shadowRadius: 20,
    elevation: 8,
  },
  title: { marginBottom: 12, textAlign: 'center', fontSize: 32 },
  subtitle: { marginBottom: 48, textAlign: 'center', paddingHorizontal: 20, lineHeight: 24 },
  buttonContainer: { width: '100%', gap: 16 },
  button: { width: '100%' },
  secondaryButton: {
    flexDirection: 'row',
    width: '100%',
    paddingVertical: 16,
    borderRadius: Radius.xl,
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 1,
  }
});
