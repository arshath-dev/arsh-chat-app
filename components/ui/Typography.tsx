import { Text, TextProps, StyleSheet } from 'react-native';
import { Colors, Fonts } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';

interface TypographyProps extends TextProps {
  variant?: 'title' | 'heading' | 'subheading' | 'body' | 'small' | 'caption';
  weight?: 'regular' | 'semiBold';
  color?: 'primary' | 'secondary' | 'error' | 'success' | 'white' | 'accent';
}

export function Typography({
  style,
  variant = 'body',
  weight = 'regular',
  color = 'primary',
  ...props
}: TypographyProps) {
  const theme = useColorScheme() ?? 'light';
  
  const getTextColor = () => {
    switch (color) {
      case 'secondary': return Colors[theme].textSecondary;
      case 'error': return Colors[theme].error;
      case 'success': return Colors[theme].success;
      case 'white': return '#FFFFFF';
      case 'accent': return Colors[theme].primary;
      default: return Colors[theme].text;
    }
  };

  return (
    <Text
      style={[
        styles[variant],
        { fontFamily: Fonts[weight] },
        { color: getTextColor() },
        style,
      ]}
      {...props}
    />
  );
}

const styles = StyleSheet.create({
  title: {
    fontSize: 32,
    lineHeight: 40,
    letterSpacing: -0.5,
  },
  heading: {
    fontSize: 24,
    lineHeight: 32,
    letterSpacing: -0.3,
  },
  subheading: {
    fontSize: 18,
    lineHeight: 26,
  },
  body: {
    fontSize: 16,
    lineHeight: 24,
  },
  small: {
    fontSize: 13,
    lineHeight: 18,
  },
  caption: {
    fontSize: 11,
    lineHeight: 14,
    letterSpacing: 0.3,
  },
});
