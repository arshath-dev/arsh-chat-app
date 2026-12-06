# Session Revocation

Session revocation is handled through both active token expiry and strict database-level restrictions.

## Authorization Restriction (Immediate)
When a user is suspended or deleted via an admin action:
1. `profiles.is_suspended` or `profiles.is_deleted` is set to `true`.
2. Every database RLS policy and Storage policy automatically rejects requests from the user's `auth.uid()`, because all policies incorporate the `is_active_account()` check.
3. This is an **immediate** lockout that supersedes the validity of any unexpired JWT access tokens.

## Client-Side Handling
If a network request returns a permission denied error (due to suspension), the Flutter client will:
1. Stop Realtime subscriptions.
2. Terminate all database streams.
3. Call the `DataCleanupService` to wipe the Drift database and media cache.
4. Call `Supabase.instance.client.auth.signOut()` to clear the local session.
5. Navigate the user to the login screen with an appropriate error message.
