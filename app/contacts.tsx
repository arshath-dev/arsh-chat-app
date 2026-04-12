import { View, StyleSheet, FlatList, TouchableOpacity, TextInput, ActivityIndicator, Alert } from 'react-native';
import { useRouter } from 'expo-router';
import { Colors, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Avatar } from '@/components/ui/Avatar';
import { Ionicons } from '@expo/vector-icons';
import { useState, useEffect } from 'react';
import { Share } from 'react-native';
import * as Linking from 'expo-linking';
import { useQuery, useMutation } from 'convex/react';
import { api } from '../convex/_generated/api';
import * as Haptics from 'expo-haptics';

let Contacts: any = null;

export default function ContactsScreen() {
  const router = useRouter();
  const theme = useColorScheme() ?? 'light';
  
  const [search, setSearch] = useState('');
  const [startingChat, setStartingChat] = useState(false);
  const [phoneNumbers, setPhoneNumbers] = useState<string[]>([]);
  const [loadingContacts, setLoadingContacts] = useState(true);

  const me = useQuery(api.users.me);
  
  // Conditionally use syncContacts if there's no active local search, otherwise fallback to global search
  const syncedContacts = useQuery(api.users.syncContacts, phoneNumbers.length > 0 ? { phoneNumbers } : 'skip');
  const globalSearch = useQuery(api.users.search, search.length > 0 ? { searchQuery: search } : 'skip');
  
  const getOrCreate = useMutation(api.conversations.getOrCreate);

  useEffect(() => {
    (async () => {
      try {
        Contacts = require('expo-contacts');
      } catch (e) {
        console.warn("expo-contacts not available locally.");
      }

      if (!Contacts || !Contacts.requestPermissionsAsync) {
        setLoadingContacts(false);
        return;
      }
      try {
        const { status } = await Contacts.requestPermissionsAsync();
        if (status === 'granted') {
          const { data } = await Contacts.getContactsAsync({
            fields: [Contacts.Fields.PhoneNumbers],
          });

          if (data.length > 0) {
            const extractedNumbers = new Set<string>();
            data.forEach((contact: any) => {
              if (contact.phoneNumbers) {
                contact.phoneNumbers.forEach((pn: any) => {
                  if (pn.number) {
                    const clean = pn.number.replace(/\D/g, '');
                    if (clean.length >= 10) extractedNumbers.add(clean);
                  }
                });
              }
            });
            setPhoneNumbers(Array.from(extractedNumbers));
          }
        }
      } catch (error) {
        console.error("Error fetching contacts:", error);
      } finally {
        setLoadingContacts(false);
      }
    })();
  }, []);

  const handleStartChat = async (userId: string) => {
    Haptics.selectionAsync();
    setStartingChat(true);
    try {
      const convoId = await getOrCreate({ otherUserId: userId as any });
      router.replace(`/chat/${convoId}` as any);
    } catch (e) {
      console.error(e);
      setStartingChat(false);
    }
  };

  const handleOpenProfile = (userId: string) => {
    Haptics.selectionAsync();
    router.push(`/user/${userId}` as any);
  };

  const handleInvite = async () => {
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    if (!me) return;
    try {
      const inviteUrl = Linking.createURL(`/invite/${me._id}`);
      await Share.share({
        message: `Hey! Join me on Arsh Chat. Tap this link to chat safely: ${inviteUrl}`,
      });
    } catch (error) {
      console.error(error);
    }
  };

  // Decide which list to display
  const displayList = search.length > 0 ? globalSearch : syncedContacts;
  const isLoading = search.length > 0 ? globalSearch === undefined : (loadingContacts || (phoneNumbers.length > 0 && syncedContacts === undefined));

  return (
    <View style={[styles.container, { backgroundColor: Colors[theme].background }]}>
      {/* Header */}
      <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
        <TouchableOpacity style={styles.backButton} onPress={() => router.back()}>
          <Ionicons name="chevron-back" size={26} color={Colors[theme].primary} />
        </TouchableOpacity>
        <Typography variant="subheading" weight="semiBold">Contacts</Typography>
        <View style={{ width: 44 }} />
      </View>

      {/* Search */}
      <View style={styles.searchSection}>
        <View style={[styles.searchBar, { backgroundColor: Colors[theme].inputBg }]}>
          <Ionicons name="search" size={18} color={Colors[theme].textSecondary} />
          <TextInput
            style={[styles.searchInput, { color: Colors[theme].text }]}
            placeholder="Search global directory..."
            placeholderTextColor={Colors[theme].textSecondary}
            value={search}
            onChangeText={setSearch}
          />
          {search.length > 0 && (
            <TouchableOpacity onPress={() => setSearch('')}>
              <Ionicons name="close-circle" size={18} color={Colors[theme].textSecondary} />
            </TouchableOpacity>
          )}
        </View>
      </View>

      {/* Invite card */}
      <TouchableOpacity
        style={[styles.inviteCard, { backgroundColor: Colors[theme].surfaceElevated }]}
        onPress={handleInvite}
        activeOpacity={0.7}
      >
        <View style={[styles.inviteIconCircle, { backgroundColor: Colors[theme].primary + '20' }]}>
          <Ionicons name="share-social" size={22} color={Colors[theme].primary} />
        </View>
        <View style={{ flex: 1 }}>
          <Typography variant="body" weight="semiBold">Invite Friends</Typography>
          <Typography variant="small" color="secondary">Share via link or social</Typography>
        </View>
        <Ionicons name="chevron-forward" size={18} color={Colors[theme].icon} />
      </TouchableOpacity>

      <Typography variant="caption" weight="semiBold" color="secondary" style={styles.sectionTitle}>
        {search.length > 0 ? "GLOBAL RESULTS" : "ON ARSH"}
      </Typography>

      {isLoading ? (
        <ActivityIndicator style={{ marginTop: 40 }} color={Colors[theme].primary} size="large" />
      ) : (
        <FlatList
          data={displayList}
          keyExtractor={item => item._id}
          showsVerticalScrollIndicator={false}
          ListEmptyComponent={
            <View style={styles.emptyContainer}>
              <Ionicons name="people-outline" size={48} color={Colors[theme].icon} />
              <Typography variant="body" color="secondary" style={{ marginTop: 12, textAlign: 'center' }}>
                {search.length > 0 
                  ? `No users found for "${search}"` 
                  : "None of your contacts are on Arsh yet. Invite them!"}
              </Typography>
            </View>
          }
          renderItem={({ item }) => (
            <TouchableOpacity
              style={styles.contactItem}
              onPress={() => handleOpenProfile(item._id)}
              disabled={startingChat}
              activeOpacity={0.7}
            >
              <Avatar uri={item.avatarUrl} name={item.name || item.email} size={50} isOnline={item.isOnline} />
              <View style={styles.contactInfo}>
                <Typography variant="body" weight="semiBold">{item.name || item.email}</Typography>
                <Typography variant="small" color="secondary">{item.about || "Available"}</Typography>
              </View>
            </TouchableOpacity>
          )}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 8,
    paddingTop: 56,
    paddingBottom: 14,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.04,
    shadowRadius: 8,
    elevation: 2,
    zIndex: 10,
  },
  backButton: { padding: 8 },
  searchSection: {
    paddingHorizontal: 20,
    paddingVertical: 12,
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 14,
    borderRadius: Radius.lg,
    height: 44,
    gap: 10,
  },
  searchInput: {
    flex: 1,
    fontSize: 16,
    height: '100%',
  },
  inviteCard: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 20,
    padding: 14,
    borderRadius: Radius.lg,
    marginBottom: 8,
  },
  inviteIconCircle: {
    width: 44,
    height: 44,
    borderRadius: 14,
    justifyContent: 'center',
    alignItems: 'center',
    marginRight: 14,
  },
  sectionTitle: {
    marginLeft: 24,
    marginTop: 16,
    marginBottom: 8,
    letterSpacing: 1,
  },
  contactItem: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 12,
    paddingHorizontal: 20,
  },
  contactInfo: {
    marginLeft: 14,
    flex: 1,
  },
  emptyContainer: {
    padding: 40,
    alignItems: 'center',
  },
});
