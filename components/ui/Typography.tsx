import { Text, TextProps, StyleSheet } from 'react-native';
import { Colors, Fonts } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';

interface TypographyProps extends TextProps {
  variant?: 'title' | 'heading' | 'subheading' | 'body' | 'small' | 'caption';
  weight?: 'regular' | 'semiBold';
  color?: 'primary' | 'secondary' | 'muted' | 'error' | 'success' | 'white' | 'accent' | 'hype';
}

import { useFontSize } from '@/hooks/use-font-size';

export function Typography({
  style,
  variant = 'body',
  weight = 'regular',
  color = 'primary',
  ...props
}: TypographyProps) {
  const theme = useColorScheme() ?? 'light';
  const { fontScale } = useFontSize();

  const getTextColor = () => {
    switch (color) {
      case 'secondary': return Colors[theme].textSecondary;
      case 'muted':     return Colors[theme].textMuted;
      case 'error':     return Colors[theme].error;
      case 'success':   return Colors[theme].success;
      case 'white':     return '#FFFFFF';
      case 'accent':    return Colors[theme].primary;
      case 'hype':      return Colors[theme].hype;
      default:          return Colors[theme].text;
    }
  };

  const baseStyle = styles[variant];
  const scaledStyle = {
    fontSize: baseStyle.fontSize * fontScale,
    lineHeight: baseStyle.lineHeight ? baseStyle.lineHeight * fontScale : undefined,
  };

  return (
    <Text
      allowFontScaling={false}
      style={[
        baseStyle,
        scaledStyle,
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
    fontSize: 30,
    lineHeight: 38,
    letterSpacing: -0.8,
  },
  heading: {
    fontSize: 22,
    lineHeight: 30,
    letterSpacing: -0.4,
  },
  subheading: {
    fontSize: 17,
    lineHeight: 24,
    letterSpacing: -0.1,
  },
  body: {
    fontSize: 15,
    lineHeight: 22,
  },
  small: {
    fontSize: 13,
    lineHeight: 18,
  },
  caption: {
    fontSize: 11,
    lineHeight: 14,
    letterSpacing: 0.4,
  },
});
