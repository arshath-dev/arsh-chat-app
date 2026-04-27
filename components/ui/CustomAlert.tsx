import React, { useState, useEffect, useRef } from 'react';
import {
  View, StyleSheet, Modal, Animated, TouchableOpacity,
  TouchableWithoutFeedback, Easing, Platform
} from 'react-native';
import { Typography } from './Typography';
import { Colors, Radius } from '@/constants/theme';
import * as Haptics from 'expo-haptics';

export type AlertButton = {
  text: string;
  onPress?: () => void;
  style?: 'default' | 'cancel' | 'destructive';
};

export type AlertOptions = {
  title: string;
  message?: string;
  buttons?: AlertButton[];
};

// Module-level listener so we can trigger alerts from outside React context
let alertListener: ((options: AlertOptions | null) => void) | null = null;

export const CustomAlert = {
  alert: (title: string, message?: string, buttons?: AlertButton[]) => {
    if (alertListener) {
      alertListener({
        title,
        message,
        buttons: buttons || [{ text: 'OK', style: 'default' }],
      });
    } else {
      // Fallback for extreme edge cases where root isn't mounted
      console.warn("CustomAlert called before AlertRoot was mounted:", title, message);
    }
  },
};

export function AlertRoot() {
  const [config, setConfig] = useState<AlertOptions | null>(null);
  const [visible, setVisible] = useState(false);

  // Animations
  const scaleAnim = useRef(new Animated.Value(1.1)).current;
  const opacityAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    alertListener = (newConfig) => {
      if (newConfig) {
        setConfig(newConfig);
        setVisible(true);
        Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning);

        Animated.parallel([
          Animated.timing(opacityAnim, {
            toValue: 1,
            duration: 200,
            easing: Easing.out(Easing.ease),
            useNativeDriver: true,
          }),
          Animated.spring(scaleAnim, {
            toValue: 1,
            friction: 20,
            tension: 300,
            useNativeDriver: true,
          }),
        ]).start();
      } else {
        close();
      }
    };

    return () => {
      alertListener = null;
    };
  }, []);

  const close = () => {
    Animated.parallel([
      Animated.timing(opacityAnim, {
        toValue: 0,
        duration: 150,
        easing: Easing.in(Easing.ease),
        useNativeDriver: true,
      }),
      Animated.timing(scaleAnim, {
        toValue: 0.95,
        duration: 150,
        easing: Easing.in(Easing.ease),
        useNativeDriver: true,
      }),
    ]).start(() => {
      setVisible(false);
      setConfig(null);
    });
  };

  const handlePress = (button: AlertButton) => {
    close();
    // Allow animation to start before executing callback
    setTimeout(() => {
      if (button.onPress) button.onPress();
    }, 100);
  };

  if (!visible && !config) return null;

  // Use a completely dark surface as requested
  const surfaceColor = '#121214'; // Sleek dark surface
  const elevatedColor = '#1C1C1F'; // Slightly lighter for buttons
  const textColor = '#FFFFFF';
  const textMuted = '#9CA3AF';

  return (
    <Modal transparent visible={visible} animationType="none" statusBarTranslucent>
      <TouchableWithoutFeedback>
        <View style={styles.overlay}>
          {/* Backdrop */}
          <Animated.View style={[styles.backdrop, { opacity: opacityAnim }]} />

          {/* Alert Box */}
          <Animated.View
            style={[
              styles.alertBox,
              {
                backgroundColor: surfaceColor,
                opacity: opacityAnim,
                transform: [{ scale: scaleAnim }],
              },
            ]}
          >
            <View style={styles.content}>
              <Typography variant="body" weight="semiBold" style={[styles.title, { color: textColor }]}>
                {config?.title}
              </Typography>
              {!!config?.message && (
                <Typography variant="small" style={[styles.message, { color: textMuted }]}>
                  {config.message}
                </Typography>
              )}
            </View>

            <View style={styles.buttonContainer}>
              {config?.buttons?.map((btn, index) => {
                const isDestructive = btn.style === 'destructive';
                const isCancel = btn.style === 'cancel';
                const isLast = index === config.buttons!.length - 1;

                let btnBg = elevatedColor;
                let btnTextColor = textColor;

                if (isDestructive) {
                  btnBg = Colors.dark.error + '20'; // Soft red bg
                  btnTextColor = Colors.dark.error;
                } else if (isCancel) {
                  btnBg = 'transparent';
                  btnTextColor = textMuted;
                } else {
                  // Default primary
                  btnBg = Colors.dark.primary + '20'; // Soft purple/spark bg
                  btnTextColor = Colors.dark.primary;
                }

                return (
                  <TouchableOpacity
                    key={index}
                    activeOpacity={0.7}
                    onPress={() => handlePress(btn)}
                    style={[
                      styles.button,
                      { backgroundColor: btnBg },
                      !isLast && { marginBottom: 8 },
                      isCancel && { borderWidth: 1, borderColor: elevatedColor }
                    ]}
                  >
                    <Typography
                      variant="body"
                      weight={isCancel ? 'regular' : 'semiBold'}
                      style={{ color: btnTextColor, textAlign: 'center' }}
                    >
                      {btn.text}
                    </Typography>
                  </TouchableOpacity>
                );
              })}
            </View>
          </Animated.View>
        </View>
      </TouchableWithoutFeedback>
    </Modal>
  );
}

const styles = StyleSheet.create({
  overlay: {
    ...StyleSheet.absoluteFillObject,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 24,
    zIndex: 9999,
  },
  backdrop: {
    ...StyleSheet.absoluteFillObject,
    backgroundColor: 'rgba(0,0,0,0.65)',
  },
  alertBox: {
    width: '100%',
    maxWidth: 340,
    borderRadius: 24,
    overflow: 'hidden',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 10 },
    shadowOpacity: 0.3,
    shadowRadius: 20,
    elevation: 10,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.05)',
  },
  content: {
    padding: 24,
    paddingBottom: 20,
    alignItems: 'center',
  },
  title: {
    textAlign: 'center',
    fontSize: 18,
    marginBottom: 8,
  },
  message: {
    textAlign: 'center',
    lineHeight: 20,
  },
  buttonContainer: {
    paddingHorizontal: 20,
    paddingBottom: 20,
    width: '100%',
  },
  button: {
    width: '100%',
    paddingVertical: 14,
    borderRadius: 16,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
