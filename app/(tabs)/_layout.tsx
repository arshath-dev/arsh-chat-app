import { Tabs } from 'expo-router';
import { Ionicons } from '@expo/vector-icons';
import { View, StyleSheet, Platform } from 'react-native';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { useEffect } from 'react';
import { AppState } from 'react-native';
import { useQuery, useMutation, useConvexAuth } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useUser } from '@clerk/clerk-expo';
import { useRouter } from 'expo-router';
import * as Notifications from 'expo-notifications';
import Constants from 'expo-constants';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

export default function TabLayout() {
  const colorScheme = useColorScheme() ?? 'light';
  const insets = useSafeAreaInsets();

  const { user } = useUser();
  const { isAuthenticated } = useConvexAuth();
  const storeUser = useMutation(api.users.store);
  const updatePresence = useMutation(api.users.updatePresence);
  const updatePushToken = useMutation(api.users.updatePushToken);
  const me = useQuery(api.users.me);
  const router = useRouter();

  useEffect(() => {
    if (isAuthenticated && user && user.primaryEmailAddress) {
      storeUser({ email: user.primaryEmailAddress.emailAddress }).catch(console.error);
    }
  }, [isAuthenticated, user]);

  useEffect(() => {
    if (me !== undefined && me !== null) {
      if (!me.name) {
        router.replace('/(auth)/setup-profile' as any);
      } else {
        // Register for push notifications if profile is complete
        const registerForPushNotificationsAsync = async () => {
          if (Platform.OS === 'android') {
            await Notifications.setNotificationChannelAsync('default', {
              name: 'default',
              importance: Notifications.AndroidImportance.MAX,
            });
          }
          const { status: existingStatus } = await Notifications.getPermissionsAsync();
          let finalStatus = existingStatus;
          if (existingStatus !== 'granted') {
            const { status } = await Notifications.requestPermissionsAsync();
            finalStatus = status;
          }
          if (finalStatus !== 'granted') return;
          
          const projectId = Constants.expoConfig?.extra?.eas?.projectId ?? '924dfd50-aa4d-4dd4-84b3-0790a4693983';
          try {
            const token = (await Notifications.getExpoPushTokenAsync({ projectId })).data;
            if (token) {
              updatePushToken({ pushToken: token }).catch(console.error);
            }
          } catch (e) {
            console.error("Failed to fetch push token", e);
          }
        };
        registerForPushNotificationsAsync();
      }
    }
  }, [me]);

  useEffect(() => {
    updatePresence({ isOnline: true }).catch(console.error);

    const subscription = AppState.addEventListener("change", (next) => {
      if (next === "active") {
        updatePresence({ isOnline: true }).catch(console.error);
      } else {
        updatePresence({ isOnline: false }).catch(console.error);
      }
    });

    return () => {
      subscription.remove();
      updatePresence({ isOnline: false }).catch(console.error);
    }
  }, []);

  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: Colors[colorScheme].primary,
        tabBarInactiveTintColor: Colors[colorScheme].tabIconDefault,
        headerShown: false,
        tabBarStyle: {
          backgroundColor: Colors[colorScheme].surface,
          borderTopWidth: 0,
          height: (Platform.OS === 'ios' ? 88 : 68) + insets.bottom,
          paddingTop: 8,
          paddingBottom: insets.bottom > 0 ? insets.bottom : 8,
          shadowColor: Colors[colorScheme].cardShadow,
          shadowOffset: { width: 0, height: -4 },
          shadowOpacity: 1,
          shadowRadius: 12,
          elevation: 12,
        },
        tabBarLabelStyle: {
          fontSize: 11,
          fontFamily: 'Inter_600SemiBold',
          marginTop: 2,
        },
      }}>
      <Tabs.Screen
        name="index"
        options={{
          title: 'Chats',
          tabBarIcon: ({ color, focused }) => (
            <View style={focused ? [styles.activeIconBg, { backgroundColor: Colors[colorScheme].surfaceElevated }] : undefined}>
              <Ionicons size={24} name={focused ? "chatbubbles" : "chatbubbles-outline"} color={color} />
            </View>
          ),
        }}
      />
      <Tabs.Screen
        name="settings"
        options={{
          title: 'Settings',
          tabBarIcon: ({ color, focused }) => (
            <View style={focused ? [styles.activeIconBg, { backgroundColor: Colors[colorScheme].surfaceElevated }] : undefined}>
              <Ionicons size={24} name={focused ? "settings" : "settings-outline"} color={color} />
            </View>
          ),
        }}
      />
    </Tabs>
  );
}

const styles = StyleSheet.create({
  activeIconBg: {
    width: 48,
    height: 32,
    borderRadius: 16,
    justifyContent: 'center',
    alignItems: 'center',
  },
});
