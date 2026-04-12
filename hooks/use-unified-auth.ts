import { useCallback, useEffect, useState, useRef } from 'react';
import * as SecureStore from 'expo-secure-store';
import { useAuth as useClerkAuth } from '@clerk/clerk-expo';

const PHONE_TOKEN_KEY = 'phone_jwt_token';
const CONVEX_SITE_URL = process.env.EXPO_PUBLIC_CONVEX_SITE_URL ?? 'https://handsome-mosquito-855.convex.site';

export function usePhoneToken() {
  const [phoneToken, setPhoneTokenState] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    SecureStore.getItemAsync(PHONE_TOKEN_KEY).then((token) => {
      setPhoneTokenState(token);
      setLoading(false);
    });
  }, []);

  const setPhoneToken = async (token: string | null) => {
    if (token) {
      await SecureStore.setItemAsync(PHONE_TOKEN_KEY, token);
    } else {
      await SecureStore.deleteItemAsync(PHONE_TOKEN_KEY);
    }
    setPhoneTokenState(token);
  };

  return { phoneToken, setPhoneToken, loading };
}

/**
 * Unified auth hook that works with BOTH:
 * - Clerk (email OTP) — uses Clerk's getToken()
 * - MSG91 Phone OTP — uses JWT stored in SecureStore
 *
 * Returns the shape required by ConvexProviderWithAuth:
 * { isLoading, isAuthenticated, fetchAccessToken }
 */
export function useUnifiedAuth() {
  const clerk = useClerkAuth();
  const { phoneToken, loading: phoneLoading } = usePhoneToken();

  const isLoading = !clerk.isLoaded || phoneLoading;
  const isAuthenticated = clerk.isSignedIn === true || !!phoneToken;

  const authRef = useRef({ clerk, phoneToken });
  useEffect(() => {
    authRef.current = { clerk, phoneToken };
  });

  const fetchAccessToken = useCallback(
    async ({ forceRefreshToken }: { forceRefreshToken: boolean }) => {
      const { clerk: currentClerk, phoneToken: currentPhone } = authRef.current;
      // Clerk takes priority if signed in
      if (currentClerk.isSignedIn) {
        return currentClerk.getToken({ template: 'convex' }) ?? null;
      }
      // Fallback to stored phone JWT
      if (currentPhone) {
        return currentPhone;
      }
      return null;
    },
    [] // Stable reference
  );

  return { isLoading, isAuthenticated, fetchAccessToken };
}

// ─────────────────────────────────────────────
// MSG91 API helpers (call Convex HTTP actions)
// ─────────────────────────────────────────────

export async function sendPhoneOtp(phone: string): Promise<{ reqId: string }> {
  const res = await fetch(`${CONVEX_SITE_URL}/otp/send`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ phone }),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error || 'Failed to send OTP');
  return { reqId: data.reqId };
}

export async function verifyPhoneOtp(
  reqId: string,
  otp: string,
  phone: string
): Promise<{ token: string }> {
  const res = await fetch(`${CONVEX_SITE_URL}/otp/verify`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ reqId, otp, phone }),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error || 'Invalid OTP');
  return { token: data.token };
}
