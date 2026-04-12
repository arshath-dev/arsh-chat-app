import { View, StyleSheet, Animated } from 'react-native';
import { useRouter } from 'expo-router';
import { useEffect, useRef } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';

export default function SplashScreenComponent() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';

  const logoScale = useRef(new Animated.Value(0.3)).current;
  const logoOpacity = useRef(new Animated.Value(0)).current;
  const textOpacity = useRef(new Animated.Value(0)).current;
  const textTranslateY = useRef(new Animated.Value(20)).current;

  useEffect(() => {
    // Animate logo + text
    Animated.sequence([
      Animated.parallel([
        Animated.spring(logoScale, { toValue: 1, friction: 5, tension: 80, useNativeDriver: true }),
        Animated.timing(logoOpacity, { toValue: 1, duration: 400, useNativeDriver: true }),
      ]),
      Animated.parallel([
        Animated.timing(textOpacity, { toValue: 1, duration: 300, useNativeDriver: true }),
        Animated.timing(textTranslateY, { toValue: 0, duration: 300, useNativeDriver: true }),
      ]),
    ]).start();

    const timer = setTimeout(() => {
      router.replace('/(auth)/index' as any);
    }, 2200);
    return () => clearTimeout(timer);
  }, []);

  return (
    <LinearGradient
      colors={Colors[theme].gradient}
      start={{ x: 0, y: 0 }}
      end={{ x: 1, y: 1 }}
      style={styles.container}
    >
      <Animated.View style={[styles.logoBox, { transform: [{ scale: logoScale }], opacity: logoOpacity }]}>
        <View style={styles.iconCircle}>
          <Ionicons name="chatbubbles" size={48} color="#FFFFFF" />
        </View>
      </Animated.View>
      <Animated.View style={{ opacity: textOpacity, transform: [{ translateY: textTranslateY }] }}>
        <Typography variant="title" weight="semiBold" color="white" style={styles.title}>
          Arsh
        </Typography>
        <Typography variant="small" color="white" style={styles.tagline}>
          Secure. Private. Simple.
        </Typography>
      </Animated.View>
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  logoBox: {
    marginBottom: 20,
  },
  iconCircle: {
    width: 96,
    height: 96,
    borderRadius: 32,
    backgroundColor: 'rgba(255,255,255,0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  title: {
    textAlign: 'center',
  },
  tagline: {
    textAlign: 'center',
    opacity: 0.8,
    marginTop: 4,
  },
});
