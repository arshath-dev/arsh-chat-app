# Storage Security Model

## Private Buckets
All user-generated sensitive media (`message_attachments`, `stories`, `report_evidence`) are stored in strictly **private** Supabase Storage buckets. The `avatars` bucket is the only public bucket.

## Authorization (Storage RLS)
Storage object access is gated by RLS policies on the `storage.objects` table.
- **Attachments**: The policy must verify that the requesting user's `auth.uid()` belongs to an active member of the conversation linked to the attachment.
- **Stories**: The policy must verify story audience rules (e.g., checking the `connections` table) before allowing download.
- **Evidence**: The policy strictly limits reads to the reporter or trusted admin backend roles.

## Short-lived Signed URLs
When delivering media to the Flutter client, the backend must rely on **short-lived signed URLs**.
We do **not** store signed URLs in the database rows permanently, because a generated signed URL remains usable until its expiry. If access is revoked, a long-lived signed URL would bypass RLS.
