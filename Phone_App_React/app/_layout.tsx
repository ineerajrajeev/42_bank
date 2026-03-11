import { DarkTheme, DefaultTheme, ThemeProvider } from '@react-navigation/native';
import { Stack } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import 'react-native-reanimated';
import React, { useState, useEffect } from 'react';
import { View } from 'react-native';

import { useColorScheme } from '@/hooks/use-color-scheme';
import LockScreenView from '@/src/screens/LockScreenView';
import { WatchBridgeService } from '@/src/services/WatchBridge';

export const unstable_settings = {
  anchor: '(tabs)',
};

export default function RootLayout() {
  const colorScheme = useColorScheme();
  const [isUnlocked, setIsUnlocked] = useState(false);

  useEffect(() => {
    WatchBridgeService.init();
  }, []);

  if (!isUnlocked) {
    return (
      <View style={{ flex: 1, backgroundColor: '#121226' }}>
        <LockScreenView onUnlock={() => setIsUnlocked(true)} />
        <StatusBar style="light" />
      </View>
    );
  }

  return (
    <ThemeProvider value={colorScheme === 'dark' ? DarkTheme : DefaultTheme}>
      <Stack>
        <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
        <Stack.Screen name="modal" options={{ presentation: 'modal', title: 'Modal' }} />
      </Stack>
      <StatusBar style="auto" />
    </ThemeProvider>
  );
}
