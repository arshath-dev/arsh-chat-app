import { TextInput, TextInputProps, StyleSheet, View } from 'react-native';
import { Colors, Fonts, Radius, Spacing } from '@/constants/theme';
import { useColorScheme } from '@/hooks/use-color-scheme';
import { Typography } from './Typography';
import { useState } from 'react';

interface InputProps extends TextInputProps {
  label?: string;
  error?: string;
}

export function Input({
  style,
  label,
  error,
  ...props
}: InputProps) {
  const theme = useColorScheme() ?? 'light';
  const [isFocused, setIsFocused] = useState(false);

  const borderColor = error
    ? Colors[theme].error
    : isFocused
    ? Colors[theme].primary
    : 'transparent';
  
  const bgColor = isFocused ? Colors[theme].surface : Colors[theme].inputBg;

  return (
    <View style={styles.container}>
      {label && (
        <Typography variant="small" weight="semiBold" color="secondary" style={styles.label}>
          {label}
        </Typography>
      )}
      <TextInput
        style={[
          styles.input,
          {
            backgroundColor: bgColor,
            borderColor,
            color: Colors[theme].text,
            fontFamily: Fonts.regular,
          },
          isFocused && styles.inputFocused,
          style,
        ]}
        placeholderTextColor={Colors[theme].textSecondary}
        onFocus={(e) => {
          setIsFocused(true);
          props.onFocus?.(e);
        }}
        onBlur={(e) => {
          setIsFocused(false);
          props.onBlur?.(e);
        }}
        {...props}
      />
      {error && (
        <Typography variant="caption" color="error" style={styles.error}>
          {error}
        </Typography>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    marginBottom: Spacing.md,
  },
  label: {
    marginBottom: 6,
    marginLeft: 6,
    textTransform: 'uppercase',
    letterSpacing: 0.6,
  },
  input: {
    height: 54,
    borderRadius: Radius.xl,
    borderWidth: 2,
    paddingHorizontal: 18,
    fontSize: 15,
  },
  inputFocused: {
    shadowColor: '#7C3AED',
    shadowOffset: { width: 0, height: 0 },
    shadowOpacity: 0.2,
    shadowRadius: 12,
    elevation: 4,
  },
  error: {
    marginTop: 4,
    marginLeft: 6,
  },
});
