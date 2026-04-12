import { Platform } from 'react-native';

// ─── Premium Palette ──────────────────────────────────
// Inspired by modern messaging apps with a warm violet accent
const accent = '#7C3AED';       // Vibrant violet  
const accentLight = '#A78BFA';  // Soft lavender
const accentGlow = '#8B5CF6';   // Mid-range for gradients

export const Colors = {
  light: {
    text: '#1A1A2E',
    textSecondary: '#7C7C8A',
    background: '#FAFAFA',
    surface: '#FFFFFF',
    surfaceElevated: '#F4F0FF',
    primary: accent,
    primaryLight: accentLight,
    primaryGlow: accentGlow,
    border: '#EAEAEF',
    success: '#10B981',
    error: '#EF4444',
    warning: '#F59E0B',
    tint: accent,
    icon: '#9CA3AF',
    tabIconDefault: '#C4C4CC',
    tabIconSelected: accent,
    gradient: [accent, accentGlow] as [string, string],
    bubbleSender: accent,
    bubbleReceiver: '#F0EDFF',
    bubbleReceiverText: '#1A1A2E',
    cardShadow: 'rgba(124, 58, 237, 0.08)',
    overlay: 'rgba(0, 0, 0, 0.5)',
    inputBg: '#F3F4F6',
  },
  dark: {
    text: '#F5F5FA',
    textSecondary: '#8B8B99',
    background: '#0D0D14',
    surface: '#16162A',
    surfaceElevated: '#1E1E36',
    primary: accentLight,
    primaryLight: accentGlow,
    primaryGlow: accent,
    border: '#262640',
    success: '#34D399',
    error: '#F87171',
    warning: '#FBBF24',
    tint: accentLight,
    icon: '#6B6B80',
    tabIconDefault: '#4A4A5E',
    tabIconSelected: accentLight,
    gradient: [accentGlow, accent] as [string, string],
    bubbleSender: accentGlow,
    bubbleReceiver: '#1E1E36',
    bubbleReceiverText: '#F5F5FA',
    cardShadow: 'rgba(0, 0, 0, 0.3)',
    overlay: 'rgba(0, 0, 0, 0.7)',
    inputBg: '#1A1A2E',
  },
};

export const Fonts = {
  regular: 'Inter_400Regular',
  semiBold: 'Inter_600SemiBold',
};

// Spacing scale
export const Spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
};

// Border radius scale
export const Radius = {
  sm: 8,
  md: 12,
  lg: 16,
  xl: 20,
  xxl: 28,
  full: 9999,
};
