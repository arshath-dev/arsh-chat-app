import { useEffect } from 'react';
import { View, ActivityIndicator, StyleSheet } from 'react-native';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { useMutation, useConvexAuth } from 'convex/react';
import { api } from '../../convex/_generated/api';
import { Typography } from '@/components/ui/Typography';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';

export default function InviteHandlerScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  const { id } = useLocalSearchParams();
  const { isAuthenticated } = useConvexAuth();

  const getOrCreate = useMutation(api.conversations.getOrCreate);

  useEffect(() => {
    // Only fire if Convex has fully acquired the Clerk JWT identity 
    if (isAuthenticated && id) {
      const connectInvite = async () => {
        try {
          const convoId = await getOrCreate({ otherUserId: id as any });
          // Use replace to prevent going back to this ghost route
          router.replace(`/chat/${convoId}` as any);
        } catch(err) {
          console.error("Invite linking failed:", err);
          // Fallback to chats index
          router.replace('/(tabs)');
        }
      };
      
      connectInvite();
    }
  }, [isAuthenticated, id]);

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      <ActivityIndicator size="large" color={Colors[theme].primary} />
      <Typography variant="body" weight="semiBold" style={styles.text}>
        Connecting to chat...
      </Typography>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  text: {
    marginTop: 16,
  }
});
