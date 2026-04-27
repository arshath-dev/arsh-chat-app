import React, { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';

type FontSizeContextType = {
  fontScale: number;
  setFontScale: (scale: number) => Promise<void>;
  isLoaded: boolean;
};

const FontSizeContext = createContext<FontSizeContextType>({
  fontScale: 1,
  setFontScale: async () => {},
  isLoaded: false,
});

export const FONT_SCALE_KEY = '@app_font_scale';

export const FontSizeProvider = ({ children }: { children: ReactNode }) => {
  const [fontScale, setScaleState] = useState(1);
  const [isLoaded, setIsLoaded] = useState(false);

  useEffect(() => {
    const loadScale = async () => {
      try {
        const stored = await AsyncStorage.getItem(FONT_SCALE_KEY);
        if (stored) {
          setScaleState(parseFloat(stored));
        }
      } catch (e) {
        console.error('Failed to load font scale from storage', e);
      } finally {
        setIsLoaded(true);
      }
    };
    loadScale();
  }, []);

  const setFontScale = async (scale: number) => {
    setScaleState(scale);
    try {
      await AsyncStorage.setItem(FONT_SCALE_KEY, scale.toString());
    } catch (e) {
      console.error('Failed to save font scale to storage', e);
    }
  };

  return (
    <FontSizeContext.Provider value={{ fontScale, setFontScale, isLoaded }}>
      {children}
    </FontSizeContext.Provider>
  );
};

export const useFontSize = () => useContext(FontSizeContext);
