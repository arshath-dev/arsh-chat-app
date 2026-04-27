import { View, Image, StyleSheet } from 'react-native';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Typography } from './Typography';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';

interface AvatarProps {
  uri?: string | null;
  name?: string;
  size?: number;
  isOnline?: boolean;
  showRing?: boolean; // gradient ring for profile emphasis
}

// Palette of vibrant gradient pairs for initials avatars
const AVATAR_PALETTES: [string, string][] = [
  ['#FF6B35', '#FF3CAC'],
  ['#7C3AED', '#2D9CDB'],
  ['#10D98D', '#2D9CDB'],
  ['#FF6B35', '#7C3AED'],
  ['#FF3CAC', '#784BA0'],
  ['#FBBF24', '#EF4444'],
  ['#06B6D4', '#7C3AED'],
  ['#F59E0B', '#FF6B35'],
];

export function Avatar({ uri, name, size = 48, isOnline, showRing = false }: AvatarProps) {
  const theme = useColorScheme() ?? 'light';
  const safeName = name || '';
  const initials = safeName
    ? safeName.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase()
    : '?';

  // Pick a consistent palette from name hash
  const nameHash = (name || '').split('').reduce((acc, c) => acc + c.charCodeAt(0), 0);
  const gradColors = AVATAR_PALETTES[nameHash % AVATAR_PALETTES.length];

  const innerSize = showRing ? size - 6 : size;
  const innerRadius = innerSize / 2;

  return (
    <View style={{ position: 'relative', width: size, height: size }}>
      {showRing ? (
        <LinearGradient
          colors={Colors[theme].gradient}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
          style={{ width: size, height: size, borderRadius: size / 2, padding: 3, justifyContent: 'center', alignItems: 'center' }}
        >
          <View style={{ width: innerSize, height: innerSize, borderRadius: innerRadius, overflow: 'hidden', backgroundColor: Colors[theme].background, justifyContent: 'center', alignItems: 'center' }}>
            {uri
              ? <Image source={{ uri }} style={{ width: innerSize, height: innerSize, borderRadius: innerRadius }} />
              : <LinearGradient colors={gradColors} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={{ width: innerSize, height: innerSize, borderRadius: innerRadius, justifyContent: 'center', alignItems: 'center' }}>
                  <Typography variant={size > 60 ? 'heading' : 'body'} weight="semiBold" color="white">{initials}</Typography>
                </LinearGradient>
            }
          </View>
        </LinearGradient>
      ) : (
        <View style={[styles.container, { width: size, height: size, borderRadius: size / 2 }]}>
          {uri ? (
            <Image source={{ uri }} style={{ width: size, height: size, borderRadius: size / 2 }} />
          ) : (
            <LinearGradient
              colors={gradColors}
              start={{ x: 0, y: 0 }}
              end={{ x: 1, y: 1 }}
              style={{ width: size, height: size, borderRadius: size / 2, justifyContent: 'center', alignItems: 'center' }}
            >
              <Typography
                variant={size > 60 ? 'heading' : size > 36 ? 'body' : 'small'}
                weight="semiBold"
                color="white"
              >
                {initials}
              </Typography>
            </LinearGradient>
          )}
        </View>
      )}

      {isOnline && (
        <View style={[
          styles.onlineDot,
          {
            width: Math.max(size * 0.25, 10),
            height: Math.max(size * 0.25, 10),
            borderRadius: size,
            borderColor: Colors[theme].background,
            backgroundColor: Colors[theme].success,
          }
        ]} />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    justifyContent: 'center',
    alignItems: 'center',
    overflow: 'hidden',
  },
  onlineDot: {
    position: 'absolute',
    bottom: 1,
    right: 1,
    borderWidth: 2.5,
  }
});
