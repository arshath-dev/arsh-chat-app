import { View, StyleSheet, TouchableOpacity, ScrollView, ActivityIndicator, Animated } from 'react-native';
import { useRouter, useLocalSearchParams } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Button } from '@/components/ui/Button';
import { Ionicons } from '@expo/vector-icons';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { useEffect, useRef, useState } from 'react';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import * as Haptics from 'expo-haptics';

export default function UserProfileScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams<{ id: string }>();
  const theme = useColorScheme() ?? 'light';
  
  const user = useQuery(api.users.getUser, { userId: id as any });
  const getOrCreate = useMutation(api.conversations.getOrCreate);

  const [loading, setLoading] = useState(false);
  const fadeAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(fadeAnim, { toValue: 1, duration: 600, useNativeDriver: true }).start();
  }, []);

  const handleMessage = async () => {
    Haptics.selectionAsync();
    setLoading(true);
    try {
      const convoId = await getOrCreate({ otherUserId: id as any });
      // Go back to previous stack then replace, or just push
      router.replace(`/chat/${convoId}` as any);
    } catch (e) {
      console.error(e);
      setLoading(false);
    }
  };

  if (user === undefined) {
    return (
      <View style={[styles.container, { backgroundColor: Colors[theme].background, justifyContent: 'center' }]}>
        <ActivityIndicator size="large" color={Colors[theme].primary} />
      </View>
    );
  }

  if (user === null) {
    return (
      <View style={[styles.container, { backgroundColor: Colors[theme].background, justifyContent: 'center', alignItems: 'center' }]}>
        <Ionicons name="person-remove" size={64} color={Colors[theme].textSecondary} />
        <Typography variant="heading" style={{ marginTop: 16 }}>User Not Found</Typography>
        <Button label="Go Back" onPress={() => router.back()} style={{ marginTop: 24 }} />
      </View>
    );
  }

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header]}>
        <TouchableOpacity style={[styles.backButton, { backgroundColor: Colors[theme].inputBg }]} onPress={() => router.back()}>
          <Ionicons name="arrow-back" size={24} color={Colors[theme].text} />
        </TouchableOpacity>
      </View>

      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.scroll}>
        <Animated.View style={[styles.profileCard, { opacity: fadeAnim }]}>
          <View style={styles.avatarContainer}>
            <View style={styles.avatarRing}>
              <LinearGradient
                colors={Colors[theme].gradient}
                start={{ x: 0, y: 0 }}
                end={{ x: 1, y: 1 }}
                style={styles.gradientRing}
              >
                <View style={[styles.avatarInner, { backgroundColor: Colors[theme].background }]}>
                  <Avatar uri={user.avatarUrl} name={user.name || user.email} size={130} />
                </View>
              </LinearGradient>
            </View>
            {user.isOnline && (
              <View style={[styles.onlineBadge, { borderColor: Colors[theme].background, backgroundColor: Colors[theme].success }]} />
            )}
          </View>

          <Typography variant="title" weight="semiBold" style={styles.name}>
            {user.name || "Unknown User"}
          </Typography>
          
          <Typography variant="body" color="secondary" style={styles.activity}>
            {user.isOnline ? "Online now" : "Offline"}
          </Typography>

          <View style={[styles.infoBox, { backgroundColor: Colors[theme].surfaceElevated }]}>
            <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>ABOUT</Typography>
            <Typography variant="body">{user.about || "Available"}</Typography>
          </View>

          {user.phone && (
             <View style={[styles.infoBox, { backgroundColor: Colors[theme].surfaceElevated }]}>
               <Typography variant="small" weight="semiBold" color="secondary" style={styles.infoLabel}>PHONE NUMBER</Typography>
               <Typography variant="body">+{user.phone}</Typography>
             </View>
          )}

          <Button 
            label="Send Message" 
            icon={<Ionicons name="chatbubbles" size={20} color="#FFF" />}
            onPress={handleMessage}
            loading={loading}
            style={styles.msgButton}
          />
        </Animated.View>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    paddingHorizontal: 20,
    paddingTop: 60,
    paddingBottom: 10,
    flexDirection: 'row',
  },
  backButton: {
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  scroll: {
    paddingHorizontal: 24,
    paddingBottom: 60,
  },
  profileCard: {
    alignItems: 'center',
    marginTop: 20,
  },
  avatarContainer: {
    position: 'relative',
    marginBottom: 24,
  },
  avatarRing: {},
  gradientRing: {
    width: 144,
    height: 144,
    borderRadius: 72,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 4,
  },
  avatarInner: {
    borderRadius: 70,
    overflow: 'hidden',
  },
  onlineBadge: {
    position: 'absolute',
    bottom: 8,
    right: 8,
    width: 28,
    height: 28,
    borderRadius: 14,
    borderWidth: 4,
  },
  name: {
    marginBottom: 8,
    textAlign: 'center',
  },
  activity: {
    marginBottom: 32,
  },
  infoBox: {
    width: '100%',
    padding: 16,
    borderRadius: Radius.lg,
    marginBottom: 16,
  },
  infoLabel: {
    marginBottom: 8,
    letterSpacing: 0.5,
  },
  msgButton: {
    width: '100%',
    marginTop: 16,
    height: 60,
    borderRadius: 30,
  },
});
