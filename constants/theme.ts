import { Platform } from 'react-native';

// ─────────────────────────────────────────────────────────────────────────────
// SPARK — Playful Social Discovery Theme
// Identity: warm fire (🔥 Hype) meets electric connection (⚡ Friends)
// Palette: Coral-Orange → Hot Violet, on deep midnight dark / warm white light
// ─────────────────────────────────────────────────────────────────────────────

// Core accent: energetic coral-to-violet
const hype      = '#FF6B35';   // 🔥 Hype orange
const hypeLight = '#FF9A6C';   // soft fire
const spark     = '#7C3AED';   // ⚡ connection violet
const sparkSoft = '#A78BFA';   // lavender
const sparkGlow = '#C4B5FD';   // glow

// Semantic
const green  = '#10D98D';
const red    = '#FF4D6D';
const yellow = '#FFD93D';

export const Colors = {
  light: {
    // Text
    text:           '#1A0A2E',
    textSecondary:  '#7A6B8A',
    textMuted:      '#B0A8BF',

    // Surfaces
    background:     '#FAF8FF',
    surface:        '#FFFFFF',
    surfaceElevated:'#F3EFFF',
    surfaceHigh:    '#EDE8FF',
    inputBg:        '#F0EDF9',
    border:         '#E8E2F4',

    // Brand
    primary:        spark,
    primaryLight:   sparkSoft,
    primaryGlow:    sparkGlow,
    hype:           hype,
    hypeLight:      hypeLight,

    // Gradient: fire → electric
    gradient:       [hype, spark] as [string, string],
    gradientHype:   [hype, '#FF3CAC'] as [string, string],
    gradientSpark:  [spark, '#2D9CDB'] as [string, string],
    gradientSoft:   [sparkSoft, sparkGlow] as [string, string],

    // Chat bubbles
    bubbleSender:   spark,
    bubbleSenderGradient: [spark, '#9333EA'] as [string, string],
    bubbleReceiver: '#EDE8FF',
    bubbleReceiverText: '#1A0A2E',

    // States
    success:        green,
    error:          red,
    warning:        yellow,

    // Utility
    tint:           spark,
    icon:           '#9B8BB0',
    tabIconDefault: '#C5B8D8',
    tabIconSelected:spark,
    cardShadow:     'rgba(124, 58, 237, 0.12)',
    hypeShadow:     'rgba(255, 107, 53, 0.18)',
    overlay:        'rgba(26, 10, 46, 0.5)',
  },
  dark: {
    // Text
    text:           '#F0EBFF',
    textSecondary:  '#9B8BB0',
    textMuted:      '#5E5070',

    // Surfaces — deep midnight purple, not flat black
    background:     '#0C0817',
    surface:        '#130F20',
    surfaceElevated:'#1C1630',
    surfaceHigh:    '#241D3A',
    inputBg:        '#1C1630',
    border:         '#2C2444',

    // Brand
    primary:        sparkSoft,
    primaryLight:   sparkGlow,
    primaryGlow:    spark,
    hype:           hype,
    hypeLight:      hypeLight,

    // Gradients
    gradient:       [hype, spark] as [string, string],
    gradientHype:   [hype, '#FF3CAC'] as [string, string],
    gradientSpark:  [spark, '#2D9CDB'] as [string, string],
    gradientSoft:   [sparkSoft, sparkGlow] as [string, string],

    // Chat bubbles
    bubbleSender:   spark,
    bubbleSenderGradient: [spark, '#9333EA'] as [string, string],
    bubbleReceiver: '#1C1630',
    bubbleReceiverText: '#F0EBFF',

    // States
    success:        green,
    error:          red,
    warning:        yellow,

    // Utility
    tint:           sparkSoft,
    icon:           '#6B5B80',
    tabIconDefault: '#3D3050',
    tabIconSelected:sparkSoft,
    cardShadow:     'rgba(0, 0, 0, 0.4)',
    hypeShadow:     'rgba(255, 107, 53, 0.25)',
    overlay:        'rgba(0, 0, 0, 0.75)',
  },
};

export const Fonts = {
  regular:  'Inter_400Regular',
  semiBold: 'Inter_600SemiBold',
};

export const Spacing = {
  xs:  4,
  sm:  8,
  md:  16,
  lg:  24,
  xl:  32,
  xxl: 48,
};

export const Radius = {
  sm:   8,
  md:   14,
  lg:   20,
  xl:   28,
  xxl:  36,
  full: 9999,
};

// ─── Hype orange color (usable anywhere without theme) ───────────────────────
export const HYPE_COLOR   = hype;
export const SPARK_COLOR  = spark;
