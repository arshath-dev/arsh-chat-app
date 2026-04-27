/**
 * AvatarPickerModal — Full-screen avatar picker using DiceBear avatars
 *
 * Props:
 *   visible        – controls modal visibility
 *   currentAvatar  – the currently selected avatar URL (or null)
 *   name           – used as a seed fallback
 *   onSelect       – callback(url: string) when user picks
 *   onClose        – callback when user dismisses
 *   isGroup        – when true, uses group-style multi-face avatars
 */

import {
  Modal, View, StyleSheet, FlatList, TouchableOpacity,
  SafeAreaView, Image, ActivityIndicator
} from 'react-native';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from '@/components/ui/Typography';
import { Ionicons } from '@expo/vector-icons';
import { useState } from 'react';

// ─── DiceBear Styles ──────────────────────────────────────────────────────────
const PERSON_STYLES = ['avataaars', 'adventurer', 'lorelei', 'notionists', 'open-peeps', 'personas'];
const GROUP_STYLES  = ['bottts', 'fun-emoji', 'shapes', 'rings', 'thumbs', 'icons'];

// Seeds that produce consistently nice-looking avatars
const PERSON_SEEDS = [
  'Arjun', 'Priya', 'Ethan', 'Olivia', 'Liam', 'Emma', 'Noah', 'Ava',
  'Vikram', 'Ananya', 'James', 'Isabella', 'Rohan', 'Kavya', 'Alexander',
  'Harper', 'Benjamin', 'Mia', 'Lucas', 'Abigail', 'Aditya', 'Sneha',
  'Karan', 'Divya', 'Sofia', 'Henry', 'Elijah', 'Charlotte', 'Tyler',
  'Zara', 'Mason', 'Caleb', 'Leila', 'Ryan', 'Aditi', 'Jordan',
  'William', 'Evelyn', 'Nikhil', 'Tanvi', 'Varun', 'Ishaan', 'Riya',
  'Nadia', 'Samira', 'Pooja', 'Akash', 'Meera', 'Siddharth', 'Rahul',
];

const GROUP_SEEDS = [
  'Alpha', 'Beta', 'Gamma', 'Delta', 'Epsilon', 'Zeta', 'Eta', 'Theta',
  'Lambda', 'Sigma', 'Omega', 'Phoenix', 'Nova', 'Zenith', 'Apex',
  'Nexus', 'Vortex', 'Fusion', 'Cosmos', 'Eclipse',
];

const BG_COLORS = 'b6e3f4,c0aede,d1d4f9,ffd5dc,ffdfbf,f9e4b7,b5ead7,c7ceea';

function buildUrl(style: string, seed: string, size = 120): string {
  return `https://api.dicebear.com/8.x/${style}/png?seed=${encodeURIComponent(seed)}&backgroundColor=${BG_COLORS}&size=${size}`;
}

// Build avatar grid items
function buildAvatars(isGroup: boolean) {
  const styles_list = isGroup ? GROUP_STYLES : PERSON_STYLES;
  const seeds = isGroup ? GROUP_SEEDS : PERSON_SEEDS;
  const items: { key: string; url: string }[] = [];
  for (const seed of seeds) {
    for (const style of styles_list) {
      items.push({ key: `${style}-${seed}`, url: buildUrl(style, seed) });
      if (items.length >= 60) break;
    }
    if (items.length >= 60) break;
  }
  return items;
}

// ─── Component ────────────────────────────────────────────────────────────────
interface Props {
  visible: boolean;
  currentAvatar?: string | null;
  name?: string;
  onSelect: (url: string) => void;
  onClose: () => void;
  isGroup?: boolean;
}

export function AvatarPickerModal({ visible, currentAvatar, name, onSelect, onClose, isGroup = false }: Props) {
  const theme = useColorScheme() ?? 'light';
  const [selected, setSelected] = useState<string | null>(currentAvatar || null);
  const [loadedMap, setLoadedMap] = useState<Record<string, boolean>>({});

  const avatars = buildAvatars(isGroup);

  const handleConfirm = () => {
    if (selected) onSelect(selected);
    onClose();
  };

  const markLoaded = (key: string) => setLoadedMap(prev => ({ ...prev, [key]: true }));

  return (
    <Modal visible={visible} animationType="slide" onRequestClose={onClose}>
      <SafeAreaView style={[styles.container, { backgroundColor: Colors[theme].background }]}>
        {/* Header */}
        <View style={[styles.header, { backgroundColor: Colors[theme].surface }]}>
          <TouchableOpacity onPress={onClose} style={styles.headerBtn}>
            <Ionicons name="close" size={26} color={Colors[theme].text} />
          </TouchableOpacity>
          <Typography variant="title" weight="semiBold">Choose Avatar</Typography>
          <TouchableOpacity
            onPress={handleConfirm}
            disabled={!selected}
            style={[styles.doneBtn, { backgroundColor: selected ? Colors[theme].primary : Colors[theme].surfaceElevated }]}
          >
            <Typography variant="small" weight="semiBold" style={{ color: selected ? '#FFF' : Colors[theme].textSecondary }}>
              Done
            </Typography>
          </TouchableOpacity>
        </View>

        {/* Currently selected preview */}
        {selected && (
          <View style={[styles.previewBar, { backgroundColor: Colors[theme].surface }]}>
            <View style={[styles.previewRing, { borderColor: Colors[theme].primary }]}>
              <Image source={{ uri: selected }} style={styles.previewImage} />
            </View>
            <Typography variant="body" color="secondary" style={{ marginLeft: 14, flex: 1 }}>
              {isGroup ? 'Group avatar selected' : 'Your avatar selected'} — tap Done to apply
            </Typography>
            <Ionicons name="checkmark-circle" size={24} color={Colors[theme].primary} />
          </View>
        )}

        {/* Grid */}
        <FlatList
          data={avatars}
          keyExtractor={item => item.key}
          numColumns={4}
          contentContainerStyle={styles.grid}
          showsVerticalScrollIndicator={false}
          renderItem={({ item }) => {
            const isSelected = selected === item.url;
            return (
              <TouchableOpacity
                onPress={() => setSelected(item.url)}
                style={[
                  styles.avatarCell,
                  isSelected && { borderColor: Colors[theme].primary, borderWidth: 3 },
                  { backgroundColor: Colors[theme].surfaceElevated }
                ]}
                activeOpacity={0.7}
              >
                {!loadedMap[item.key] && (
                  <ActivityIndicator size="small" color={Colors[theme].primary} style={StyleSheet.absoluteFill} />
                )}
                <Image
                  source={{ uri: item.url }}
                  style={[styles.avatarImage, !loadedMap[item.key] && { opacity: 0 }]}
                  onLoad={() => markLoaded(item.key)}
                />
                {isSelected && (
                  <View style={styles.selectedOverlay}>
                    <Ionicons name="checkmark-circle" size={22} color="#FFF" />
                  </View>
                )}
              </TouchableOpacity>
            );
          }}
        />
      </SafeAreaView>
    </Modal>
  );
}

// ─── Styles ───────────────────────────────────────────────────────────────────
const CELL = 80;

const styles = StyleSheet.create({
  container: { flex: 1 },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 14,
  },
  headerBtn: { padding: 4 },
  doneBtn: {
    paddingHorizontal: 18,
    paddingVertical: 8,
    borderRadius: 20,
    minWidth: 64,
    alignItems: 'center',
  },
  previewBar: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingVertical: 12,
  },
  previewRing: {
    width: 56,
    height: 56,
    borderRadius: 28,
    borderWidth: 2,
    overflow: 'hidden',
  },
  previewImage: {
    width: 56,
    height: 56,
  },
  grid: {
    padding: 12,
    gap: 10,
  },
  avatarCell: {
    width: CELL,
    height: CELL,
    borderRadius: Radius.md,
    margin: 5,
    overflow: 'hidden',
    justifyContent: 'center',
    alignItems: 'center',
    position: 'relative',
  },
  avatarImage: {
    width: CELL,
    height: CELL,
  },
  selectedOverlay: {
    ...StyleSheet.absoluteFillObject,
    backgroundColor: 'rgba(124,58,237,0.35)',
    justifyContent: 'flex-end',
    alignItems: 'flex-end',
    padding: 4,
  },
});
