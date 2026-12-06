# RLS Security Model

Row Level Security (RLS) is the primary authorization mechanism for the Arsh Chat App.

## Core Rules
1. **Deny by Default**: RLS is enabled on all tables, denying access implicitly unless a policy is explicitly defined.
2. **User Identity**: All policies strictly rely on `auth.uid()` to determine the caller's identity. User-supplied sender IDs in payloads are ignored.
3. **Suspension Enforcement**: Every sensitive read and write policy appends `AND is_active_account()` (which asserts `is_suspended = false AND is_deleted = false`).

## Specific Policies
- **Messages**: Users can only read messages in conversations where they have an `active` membership.
- **Stories**: Users can only read stories matching the owner's privacy enum (connections, close friends).
- **Reports**: Reporters can only read their own reports and evidence.

## Important Note
RLS is an **authorization** feature, not an encryption feature. It prevents a logged-in user from querying another user's data, but it does not encrypt the data on disk against the database administrator.
