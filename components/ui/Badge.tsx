import { View, StyleSheet } from 'react-native';
import { Typography } from './Typography';
import { Colors } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';

interface BadgeProps {
  count?: number;
  status?: 'online' | 'offline';
  size?: number;
}

export function Badge({ count, status, size = 20 }: BadgeProps) {
  const theme = useColorScheme() ?? 'light';

  if (status) {
    return (
      <View
        style={[
          styles.statusBadge,
          {
            width: size / 1.5,
            height: size / 1.5,
            borderRadius: size,
            backgroundColor: status === 'online' ? Colors[theme].success : Colors[theme].border,
            borderColor: Colors[theme].background,
          }
        ]}
      />
    );
  }

  if (!count || count === 0) return null;

  return (
    <View
      style={[
        styles.countBadge,
        {
          minWidth: size,
          height: size,
          borderRadius: size / 2,
          backgroundColor: Colors[theme].primary,
        }
      ]}
    >
      <Typography variant="small" weight="semiBold" color="white" style={styles.countText}>
        {count > 99 ? '99+' : count}
      </Typography>
    </View>
  );
}

const styles = StyleSheet.create({
  statusBadge: {
    borderWidth: 2,
    position: 'absolute',
    bottom: 0,
    right: 0,
  },
  countBadge: {
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 6,
  },
  countText: {
    fontSize: 11,
    lineHeight: 14,
  },
});
