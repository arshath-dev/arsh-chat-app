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
}

export function Avatar({ uri, name, size = 48, isOnline }: AvatarProps) {
  const theme = useColorScheme() ?? 'light';
  const initials = name
    ? name.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase()
    : '?';

  // Generate a consistent hue from name for gradient placeholder
  const nameHash = (name || '').split('').reduce((acc, c) => acc + c.charCodeAt(0), 0);
  const hue = nameHash % 360;
  const gradColors = [
    `hsl(${hue}, 70%, 65%)`,
    `hsl(${(hue + 40) % 360}, 70%, 55%)`,
  ] as [string, string];

  return (
    <View style={{ position: 'relative', width: size, height: size }}>
      <View
        style={[
          styles.container,
          {
            width: size,
            height: size,
            borderRadius: size / 2,
          }
        ]}
      >
        {uri ? (
          <Image
            source={{ uri }}
            style={{ width: size, height: size, borderRadius: size / 2 }}
          />
        ) : (
          <LinearGradient
            colors={gradColors}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={[styles.gradient, { width: size, height: size, borderRadius: size / 2 }]}
          >
            <Typography
              variant={size > 60 ? 'heading' : 'body'}
              weight="semiBold"
              color="white"
            >
              {initials}
            </Typography>
          </LinearGradient>
        )}
      </View>
      {isOnline && (
        <View style={[
          styles.onlineDot,
          {
            width: size * 0.26,
            height: size * 0.26,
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
  gradient: {
    justifyContent: 'center',
    alignItems: 'center',
  },
  onlineDot: {
    position: 'absolute',
    bottom: 0,
    right: 0,
    borderWidth: 2.5,
  }
});
