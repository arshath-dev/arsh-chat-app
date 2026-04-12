import React from 'react';
import { View, ViewProps, StyleSheet } from 'react-native';

interface SafeGradientProps extends ViewProps {
  colors: string[];
  start?: { x: number; y: number };
  end?: { x: number; y: number };
  children?: React.ReactNode;
}

export const SafeGradient: React.FC<SafeGradientProps> = ({ colors, style, children, ...rest }) => {
  // Graceful fallback that grabs the first color of the gradient 
  // Prevents hard native crashing on Dev Clients missing the native binary
  const fallbackColor = colors && colors.length > 0 ? colors[0] : 'transparent';
  return (
    <View style={[{ backgroundColor: fallbackColor }, style]} {...rest}>
      {children}
    </View>
  );
};
