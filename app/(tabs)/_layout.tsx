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
  const incomingRequests = useQuery(api.connections.listIncomingRequests) || [];
  const friendsStories = useQuery(api.stories.getFriendsStories) || [];
  const hasUnseenStories = (friendsStories as any[]).some((g: any) => g.hasUnseen);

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
          height: (Platform.OS === 'ios' ? 90 : 72) + insets.bottom,
          paddingTop: 10,
          paddingBottom: insets.bottom > 0 ? insets.bottom : 10,
          shadowColor: Colors[colorScheme].cardShadow,
          shadowOffset: { width: 0, height: -8 },
          shadowOpacity: 1,
          shadowRadius: 20,
          elevation: 20,
        },
        tabBarLabelStyle: {
          fontSize: 10,
          fontFamily: 'Inter_600SemiBold',
          marginTop: 3,
          letterSpacing: 0.2,
        },
      }}>
      <Tabs.Screen
        name="index"
        options={{
          title: 'Chats',
          tabBarIcon: ({ color, focused }) => (
            <View style={focused ? [styles.activeIconBg, { backgroundColor: Colors[colorScheme].surfaceElevated }] : undefined}>
              <Ionicons size={24} name={focused ? 'chatbubbles' : 'chatbubbles-outline'} color={focused ? Colors[colorScheme].primary : color} />
            </View>
          ),
        }}
      />
      <Tabs.Screen
        name="stories"
        options={{
          title: 'Stories',
          tabBarIcon: ({ color, focused }) => (
            <View style={focused ? [styles.activeIconBg, { backgroundColor: Colors[colorScheme].surfaceElevated }] : undefined}>
              <Ionicons size={24} name={focused ? 'play-circle' : 'play-circle-outline'} color={focused ? Colors[colorScheme].primary : color} />
              {hasUnseenStories && (
                <View style={styles.badge}>
                  <View style={styles.badgeDot} />
                </View>
              )}
            </View>
          ),
        }}
      />
      <Tabs.Screen
        name="discover"
        options={{
          title: 'Discover',
          tabBarIcon: ({ color, focused }) => (
            <View style={focused ? [styles.activeIconBg, { backgroundColor: Colors[colorScheme].hype + '20' }] : undefined}>
              <Ionicons size={24} name={focused ? 'compass' : 'compass-outline'} color={focused ? Colors[colorScheme].hype : color} />
              {incomingRequests.length > 0 && (
                <View style={styles.badge}>
                  <View style={styles.badgeDot} />
                </View>
              )}
            </View>
          ),
          tabBarActiveTintColor: Colors[colorScheme].hype,
        }}
      />
      <Tabs.Screen
        name="settings"
        options={{
          title: 'Settings',
          tabBarIcon: ({ color, focused }) => (
            <View style={focused ? [styles.activeIconBg, { backgroundColor: Colors[colorScheme].surfaceElevated }] : undefined}>
              <Ionicons size={24} name={focused ? 'person-circle' : 'person-circle-outline'} color={focused ? Colors[colorScheme].primary : color} />
            </View>
          ),
        }}
      />
    </Tabs>
  );
}

const styles = StyleSheet.create({
  activeIconBg: {
    width: 48, height: 32, borderRadius: 16,
    justifyContent: 'center', alignItems: 'center',
  },
  badge: {
    position: 'absolute', top: 0, right: 0,
    width: 10, height: 10, borderRadius: 5,
    backgroundColor: '#EF4444',
    justifyContent: 'center', alignItems: 'center',
  },
  badgeDot: {
    width: 6, height: 6, borderRadius: 3, backgroundColor: '#FFF',
  },
});
