import { TouchableOpacity, TouchableOpacityProps, StyleSheet, ActivityIndicator, View } from 'react-native';
import { SafeGradient as LinearGradient } from '@/components/ui/SafeGradient';
import { Colors, Radius } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from './Typography';

interface ButtonProps extends TouchableOpacityProps {
  variant?: 'primary' | 'secondary' | 'ghost';
  label: string;
  loading?: boolean;
  icon?: React.ReactNode;
}

export function Button({
  style,
  variant = 'primary',
  label,
  loading,
  disabled,
  icon,
  ...props
}: ButtonProps) {
  const theme = useColorScheme() ?? 'light';
  const isDisabled = disabled || loading;

  if (variant === 'primary') {
    return (
      <TouchableOpacity
        disabled={isDisabled}
        style={[
          styles.shadow,
          { opacity: isDisabled ? 0.5 : 1 },
          style
        ]}
        activeOpacity={0.82}
        {...props}
      >
        <LinearGradient
          colors={isDisabled ? [Colors[theme].border, Colors[theme].border] : Colors[theme].gradient}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 0 }}
          style={styles.gradient}
        >
          {loading ? (
            <ActivityIndicator color="#FFFFFF" />
          ) : (
            <View style={styles.labelRow}>
              {icon && <View style={{ marginRight: 8 }}>{icon}</View>}
              <Typography variant="body" weight="semiBold" color="white">{label}</Typography>
            </View>
          )}
        </LinearGradient>
      </TouchableOpacity>
    );
  }

  const isGhost = variant === 'ghost';

  return (
    <TouchableOpacity
      disabled={isDisabled}
      style={[
        styles.container,
        {
          backgroundColor: isGhost ? 'transparent' : Colors[theme].surface,
          borderColor: isGhost ? 'transparent' : Colors[theme].border,
          borderWidth: isGhost ? 0 : 1.5,
          opacity: isDisabled ? 0.5 : 1,
        },
        style,
      ]}
      activeOpacity={0.7}
      {...props}
    >
      {loading ? (
        <ActivityIndicator color={Colors[theme].primary} />
      ) : (
        <View style={styles.labelRow}>
          {icon && <View style={{ marginRight: 8 }}>{icon}</View>}
          <Typography
            variant="body"
            weight="semiBold"
            style={{ color: isGhost ? Colors[theme].primary : Colors[theme].text }}
          >
            {label}
          </Typography>
        </View>
      )}
    </TouchableOpacity>
  );
}

const styles = StyleSheet.create({
  shadow: {
    shadowColor: '#7C3AED',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.28,
    shadowRadius: 10,
    elevation: 6,
    borderRadius: Radius.full,
  },
  gradient: {
    height: 54,
    borderRadius: Radius.full,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 28,
  },
  container: {
    height: 54,
    borderRadius: Radius.full,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 28,
  },
  labelRow: {
    flexDirection: 'row',
    alignItems: 'center',
  },
});
