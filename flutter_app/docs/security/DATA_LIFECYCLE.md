# Data Lifecycle

## Device Registration
- Devices register their push tokens (FCM/APNs) against the `user_devices` table.
- Push tokens are upserted when they change and marked inactive on logout.
- Push tokens are strictly used for routing and are **never** used to authorize database operations.

## Local Data Cleanup on Logout
When a user logs out or is revoked, the `DataCleanupService` executes the following sequence:
1. Stops Realtime subscriptions.
2. Closes Drift streams.
3. Deletes the user-specific Drift SQLite database, WAL, and SHM files.
4. Clears downloaded chat media, thumbnails, and temp uploads.
5. Clears Riverpod states.
6. Instructs Supabase Auth to sign out (which clears local token storage).

## Account Deletion
- Account deletion must trigger cascading deletes across PostgreSQL (`ON DELETE CASCADE`), effectively removing the user's presence from tables.
- Storage objects associated with the user must be scrubbed by an asynchronous background worker or Edge Function.
