import { useCallback, useEffect, useRef } from 'react';
import { useAuth as useClerkAuth } from '@clerk/clerk-expo';

/**
 * Unified auth hook that bridges Clerk with ConvexProviderWithAuth.
 * Retained the hook name to avoid refactoring the layout file extensively.
 */
export function useUnifiedAuth() {
  const clerk = useClerkAuth();

  const isLoading = !clerk.isLoaded;
  const isAuthenticated = clerk.isSignedIn === true;

  const authRef = useRef({ clerk });
  useEffect(() => {
    authRef.current = { clerk };
  }, [clerk]);

  const fetchAccessToken = useCallback(
    async ({ forceRefreshToken }: { forceRefreshToken: boolean }) => {
      const { clerk: currentClerk } = authRef.current;
      if (currentClerk.isSignedIn) {
        return currentClerk.getToken({ template: 'convex' }) ?? null;
      }
      return null;
    },
    []
  );

  return { isLoading, isAuthenticated, fetchAccessToken };
}
