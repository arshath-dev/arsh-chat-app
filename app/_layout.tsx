import { Inter_400Regular, Inter_600SemiBold, useFonts } from '@expo-google-fonts/inter';
import { DarkTheme, DefaultTheme, ThemeProvider } from '@react-navigation/native';
import { AlertRoot } from '@/components/ui/CustomAlert';
import { Stack, useRouter, useSegments } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';
import { LogBox } from 'react-native';
import * as Notifications from 'expo-notifications';

LogBox.ignoreLogs([
  'Clerk: Clerk has been loaded with development keys',
  'The native view manager for module(ExpoLinearGradient)',
  'Unable to get the view config',
]);

Notifications.setNotificationHandler({
  handleNotification: async () => ({
    shouldShowAlert: true,
    shouldPlaySound: true,
    shouldSetBadge: false,
    shouldShowBanner: true,
    shouldShowList: true,
  }),
});

import { useColorScheme } from '@/hooks/use-color-scheme';

import { tokenCache } from '@/utils/cache';
import { ClerkProvider, useAuth } from '@clerk/clerk-expo';
import { ConvexReactClient } from 'convex/react';
import { ConvexProviderWithAuth } from 'convex/react';
import { useUnifiedAuth } from '@/hooks/use-unified-auth';
import { FontSizeProvider } from '@/hooks/use-font-size';

const convex = new ConvexReactClient(process.env.EXPO_PUBLIC_CONVEX_URL!, {
  unsavedChangesWarning: false,
});

SplashScreen.preventAutoHideAsync();

function InitialLayout() {
  const colorScheme = useColorScheme();
  const [loaded] = useFonts({
    Inter_400Regular,
    Inter_600SemiBold,
  });

  const { isLoaded, isSignedIn } = useAuth();         // Clerk
  const segments = useSegments();
  const router = useRouter();

  const isAuthenticated = isSignedIn === true;
  const isReady = loaded && isLoaded;

  useEffect(() => {
    if (!isReady) return;

    SplashScreen.hideAsync();

    const inAuthGroup = segments[0] === '(auth)';

    if (isAuthenticated && inAuthGroup) {
      if (segments[1] === 'setup-profile') return;
      router.replace('/(tabs)' as any);
    } else if (!isAuthenticated && !inAuthGroup) {
      router.replace('/(auth)' as any);
    }
  }, [isAuthenticated, isReady, segments]);

  useEffect(() => {
    const requestPerms = async () => {
      const { status: existingStatus } = await Notifications.getPermissionsAsync();
      let finalStatus = existingStatus;
      if (existingStatus !== 'granted') {
        const { status } = await Notifications.requestPermissionsAsync();
        finalStatus = status;
      }
    };
    requestPerms();
  }, []);

  if (!isReady) {
    return null;
  }

  return (
    <ThemeProvider value={colorScheme === 'dark' ? DarkTheme : DefaultTheme}>
      <Stack screenOptions={{ headerShown: false }}>
        <Stack.Screen name="(auth)" />
        <Stack.Screen name="(tabs)" />
        <Stack.Screen name="chat/[id]" />
        <Stack.Screen name="contacts" />
        <Stack.Screen name="search" />
        <Stack.Screen name="profile" />
        <Stack.Screen name="media-preview" />
        <Stack.Screen name="story/view" options={{ animation: 'fade', presentation: 'fullScreenModal' }} />
        <Stack.Screen name="story/create" options={{ animation: 'slide_from_bottom', presentation: 'modal' }} />
        <Stack.Screen name="story/manage" options={{ animation: 'slide_from_right' }} />
      </Stack>
      <AlertRoot />
      <StatusBar style="auto" />
    </ThemeProvider>
  );
}

import { GestureHandlerRootView } from 'react-native-gesture-handler';

export default function RootLayout() {
  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <ClerkProvider
        publishableKey={process.env.EXPO_PUBLIC_CLERK_PUBLISHABLE_KEY!}
        tokenCache={tokenCache}
      >
        <ConvexProviderWithAuth client={convex} useAuth={useUnifiedAuth}>
          <FontSizeProvider>
            <InitialLayout />
          </FontSizeProvider>
        </ConvexProviderWithAuth>
      </ClerkProvider>
    </GestureHandlerRootView>
  );
}
