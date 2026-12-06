-- Security hardening + realtime.
--
-- The earlier RLS policies let clients write sensitive tables directly, which
-- allowed e.g. joining any conversation, self-accepting a connection request
-- or clearing one's own suspension. All of those mutations already have
-- SECURITY DEFINER RPCs, so direct writes are revoked here and the RPCs become
-- the only write path.

-- ---------------------------------------------------------------------------
-- 1. Tables that were created without RLS
-- ---------------------------------------------------------------------------
ALTER TABLE public.message_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attachment_upload_intents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.storage_cleanup_jobs ENABLE ROW LEVEL SECURITY;

-- message_attachments was dropped/recreated in 000010, which removed its policy.
CREATE POLICY "Members can view attachments in their conversations"
ON public.message_attachments FOR SELECT TO authenticated USING (
    deleted_at IS NULL
    AND EXISTS (
        SELECT 1 FROM public.messages m
        WHERE m.id = message_attachments.message_id
          AND public.is_member_of(m.conversation_id)
    )
);

CREATE POLICY "Uploaders can view their own upload intents"
ON public.attachment_upload_intents FOR SELECT TO authenticated
USING (uploader_id = auth.uid());
-- storage_cleanup_jobs: no policies -> service_role only.

-- ---------------------------------------------------------------------------
-- 2. Profiles: authenticated-only reads, no phone number, limited updates
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Profiles are viewable by signed-in users" ON public.profiles
    FOR SELECT TO authenticated USING (true);

-- The phone number lives in auth.users already; copying it into a table that
-- every user can read leaked it. Stop storing it here.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (id, created_at, updated_at)
  VALUES (new.id, now(), now())
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.notification_preferences (user_id)
  VALUES (new.id)
  ON CONFLICT (user_id) DO NOTHING;

  RETURN new;
END;
$$;
ALTER TABLE public.profiles DROP COLUMN IF EXISTS phone_number;

-- Users may only edit presentation fields directly. Username, suspension,
-- deletion and completion state change only through RPCs.
REVOKE INSERT, UPDATE, DELETE ON public.profiles FROM anon, authenticated;
GRANT UPDATE (display_name, bio, avatar_path, last_seen_at, email_visibility, phone_visibility, updated_at)
    ON public.profiles TO authenticated;

-- ---------------------------------------------------------------------------
-- 3. Revoke direct writes where RPCs are the intended path
-- ---------------------------------------------------------------------------
REVOKE INSERT, UPDATE, DELETE ON
    public.connections,
    public.blocked_users,
    public.conversations,
    public.conversation_members,
    public.group_permissions,
    public.group_invite_links,
    public.group_join_requests,
    public.messages,
    public.message_receipts,
    public.message_reactions,
    public.message_attachments,
    public.attachment_upload_intents,
    public.storage_cleanup_jobs
FROM anon, authenticated;

-- Nothing about chat is visible to logged-out clients.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon;

-- ---------------------------------------------------------------------------
-- 4. Remove the first search_users overload (it inverted the block filter
--    and only returned users you had blocked / who blocked you).
-- ---------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.search_users(TEXT, INT);

-- ---------------------------------------------------------------------------
-- 5. Conversation list: fall back to the username when the other person has
--    no display name. Same signature as 000008.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_conversation_list()
RETURNS TABLE (
    id UUID,
    conversation_type public.conversation_type,
    display_name TEXT,
    avatar_path TEXT,
    last_message_id UUID,
    last_message_preview TEXT,
    last_activity_at TIMESTAMPTZ,
    unread_count BIGINT,
    is_muted BOOLEAN,
    is_archived BOOLEAN,
    is_pinned BOOLEAN,
    membership_status public.membership_status,
    server_updated_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    RETURN QUERY
    SELECT
        c.id,
        c.conversation_type,
        CASE
            WHEN c.conversation_type = 'group' THEN c.title
            ELSE (
                SELECT COALESCE(NULLIF(p.display_name, ''), p.username)
                FROM public.conversation_members other_cm
                JOIN public.profiles p ON p.id = other_cm.user_id
                WHERE other_cm.conversation_id = c.id AND other_cm.user_id <> v_uid
                LIMIT 1
            )
        END,
        CASE
            WHEN c.conversation_type = 'group' THEN c.avatar_path
            ELSE (
                SELECT p.avatar_path
                FROM public.conversation_members other_cm
                JOIN public.profiles p ON p.id = other_cm.user_id
                WHERE other_cm.conversation_id = c.id AND other_cm.user_id <> v_uid
                LIMIT 1
            )
        END,
        c.last_message_id,
        (
            SELECT
                CASE
                    WHEN m.deleted_for_everyone_at IS NOT NULL THEN 'This message was deleted'
                    WHEN m.message_type = 'image' THEN COALESCE(NULLIF(m.text_content, ''), 'Photo')
                    WHEN m.message_type = 'video' THEN COALESCE(NULLIF(m.text_content, ''), 'Video')
                    WHEN m.message_type IN ('audio', 'voice_note') THEN 'Audio'
                    WHEN m.message_type = 'document' THEN COALESCE(NULLIF(m.text_content, ''), 'Document')
                    ELSE m.text_content
                END
            FROM public.messages m
            WHERE m.id = c.last_message_id
        ),
        c.last_activity_at,
        (
            SELECT COUNT(*)
            FROM public.messages m
            WHERE m.conversation_id = c.id
              AND (cm.last_read_at IS NULL OR m.created_at > cm.last_read_at)
              AND m.sender_id <> v_uid
              AND m.deleted_for_everyone_at IS NULL
              AND NOT EXISTS (
                  SELECT 1 FROM public.hidden_messages hm
                  WHERE hm.message_id = m.id AND hm.user_id = v_uid
              )
        ),
        cm.is_muted,
        cm.is_archived,
        cm.is_pinned,
        cm.membership_status,
        c.updated_at
    FROM public.conversations c
    JOIN public.conversation_members cm ON cm.conversation_id = c.id
    WHERE cm.user_id = v_uid
      AND cm.membership_status IN ('active', 'pending')
      AND c.is_deleted = FALSE
    ORDER BY cm.is_pinned DESC, c.last_activity_at DESC;
END;
$$;

-- ---------------------------------------------------------------------------
-- 6. Mark a conversation read (used by the app when a chat is open).
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.mark_conversation_read(p_conversation_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

    UPDATE public.conversation_members cm
    SET last_read_at = NOW(),
        last_read_message_id = (SELECT c.last_message_id FROM public.conversations c WHERE c.id = p_conversation_id),
        updated_at = NOW()
    WHERE cm.conversation_id = p_conversation_id
      AND cm.user_id = v_uid
      AND cm.membership_status = 'active';
END;
$$;
REVOKE EXECUTE ON FUNCTION public.mark_conversation_read(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_conversation_read(UUID) TO authenticated;

-- ---------------------------------------------------------------------------
-- 7. Realtime: the app listens for row changes (Postgres Changes). Realtime
--    applies each subscriber's RLS SELECT policies, so users only receive rows
--    they are allowed to read.
-- ---------------------------------------------------------------------------
DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'profiles', 'connections', 'blocked_users', 'conversations',
        'conversation_members', 'messages', 'message_attachments'
    ] LOOP
        IF NOT EXISTS (
            SELECT 1 FROM pg_publication_tables
            WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = t
        ) THEN
            EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', t);
        END IF;
    END LOOP;
END;
$$;
