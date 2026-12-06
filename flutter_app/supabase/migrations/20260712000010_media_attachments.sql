-- 1. Storage Cleanup Jobs
CREATE TYPE cleanup_job_status AS ENUM ('pending', 'processing', 'completed', 'failed');
CREATE TABLE public.storage_cleanup_jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    bucket_name TEXT NOT NULL,
    storage_path TEXT NOT NULL,
    thumbnail_path TEXT,
    reason TEXT,
    status cleanup_job_status DEFAULT 'pending',
    attempt_count INT DEFAULT 0,
    next_attempt_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    processed_at TIMESTAMPTZ,
    last_error_code TEXT
);

-- 1.1 Atomic claiming function for Cleanup Jobs
CREATE OR REPLACE FUNCTION claim_storage_cleanup_jobs(p_batch_size INT)
RETURNS SETOF public.storage_cleanup_jobs
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    RETURN QUERY
    UPDATE public.storage_cleanup_jobs
    SET status = 'processing',
        attempt_count = attempt_count + 1,
        processed_at = NOW()
    WHERE id IN (
        SELECT id FROM public.storage_cleanup_jobs
        WHERE status IN ('pending', 'failed')
          AND next_attempt_at <= NOW()
        ORDER BY created_at ASC
        FOR UPDATE SKIP LOCKED
        LIMIT p_batch_size
    )
    RETURNING *;
END;
$$;

-- Revoke default public execution
REVOKE EXECUTE ON FUNCTION public.claim_storage_cleanup_jobs(INT) FROM PUBLIC, anon;

-- Setup pg_cron trigger to invoke edge function (assuming pg_net is available)
-- Note: credentials should be in vault, using placeholders
-- SELECT cron.schedule(
--   'invoke-storage-cleanup',
--   '*/5 * * * *',
--   $$
--   SELECT net.http_post(
--       url:='https://projectref.supabase.co/functions/v1/storage-cleanup',
--       headers:=jsonb_build_object('Content-Type', 'application/json', 'Authorization', 'Bearer ANON_KEY', 'x-cleanup-worker-secret', 'VAULT_SECRET')
--   )
--   $$
-- );

-- 2. Attachment Kinds and Intent Statuses
CREATE TYPE attachment_kind AS ENUM ('image', 'video', 'audio', 'voice_note', 'document');
CREATE TYPE upload_intent_status AS ENUM ('pending', 'uploading', 'uploaded', 'consumed', 'cancelled', 'expired', 'failed');

-- 3. Attachment Upload Intents
CREATE TABLE public.attachment_upload_intents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    uploader_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
    client_message_id TEXT NOT NULL,
    attachment_kind attachment_kind NOT NULL,
    storage_bucket TEXT NOT NULL DEFAULT 'chat-media',
    storage_path TEXT NOT NULL UNIQUE,
    thumbnail_path TEXT,
    original_filename TEXT,
    declared_mime_type TEXT,
    declared_size BIGINT,
    status upload_intent_status DEFAULT 'pending',
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    consumed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ
);

-- 4. Revised Message Attachments
DROP TABLE IF EXISTS public.message_attachments CASCADE;
CREATE TABLE public.message_attachments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id UUID NOT NULL REFERENCES public.messages(id) ON DELETE CASCADE,
    uploader_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    attachment_kind attachment_kind NOT NULL,
    storage_bucket TEXT NOT NULL DEFAULT 'chat-media',
    storage_path TEXT NOT NULL,
    thumbnail_path TEXT,
    mime_type TEXT,
    original_filename TEXT,
    file_size BIGINT,
    width INT,
    height INT,
    duration_ms INT,
    sort_order INT DEFAULT 0,
    checksum TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- 5. Storage Bucket Configuration
INSERT INTO storage.buckets (id, name, public) VALUES 
('chat-media', 'chat-media', false)
ON CONFLICT (id) DO NOTHING;

-- Storage RLS: Upload (Only active intent owner)
CREATE POLICY "Users can upload media via intent" ON storage.objects
FOR INSERT WITH CHECK (
    bucket_id = 'chat-media' AND
    auth.uid() IS NOT NULL AND
    EXISTS (
        SELECT 1 FROM public.attachment_upload_intents i
        JOIN public.conversation_members cm ON cm.conversation_id = i.conversation_id
        WHERE i.storage_path = name
          AND i.uploader_id = auth.uid()
          AND i.status IN ('pending', 'uploading')
          AND i.expires_at > NOW()
          AND cm.user_id = auth.uid()
          AND cm.membership_status = 'active'
    )
);

-- Storage RLS: Download (Only conversation members for finalized attachments)
CREATE POLICY "Users can download finalized media" ON storage.objects
FOR SELECT USING (
    bucket_id = 'chat-media' AND
    auth.uid() IS NOT NULL AND
    EXISTS (
        SELECT 1 FROM public.message_attachments a
        JOIN public.messages m ON m.id = a.message_id
        JOIN public.conversation_members cm ON cm.conversation_id = m.conversation_id
        WHERE a.storage_path = name
          AND a.deleted_at IS NULL
          AND cm.user_id = auth.uid()
          AND cm.membership_status = 'active'
    )
);

-- 6. RPC: Create Attachment Upload Intent
CREATE OR REPLACE FUNCTION create_attachment_upload_intent(
    p_conversation_id UUID,
    p_client_message_id TEXT,
    p_attachment_kind attachment_kind,
    p_original_filename TEXT,
    p_declared_mime_type TEXT,
    p_declared_size BIGINT
)
RETURNS public.attachment_upload_intents
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_active BOOLEAN;
    v_is_member BOOLEAN;
    v_intent_id UUID := extensions.uuid_generate_v4();
    v_storage_path TEXT;
    v_intent public.attachment_upload_intents;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

    SELECT (is_suspended = FALSE AND is_deleted = FALSE) INTO v_is_active FROM public.profiles WHERE id = v_uid;
    IF NOT COALESCE(v_is_active, FALSE) THEN RAISE EXCEPTION 'Account inactive'; END IF;

    SELECT EXISTS (
        SELECT 1 FROM public.conversation_members 
        WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active'
    ) INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not a member of this conversation'; END IF;

    -- Generate secure storage path: {conversation_id}/{intent_id}/original
    v_storage_path := p_conversation_id::text || '/' || v_intent_id::text || '/original';

    INSERT INTO public.attachment_upload_intents (
        id, uploader_id, conversation_id, client_message_id, attachment_kind,
        storage_path, original_filename, declared_mime_type, declared_size, expires_at
    ) VALUES (
        v_intent_id, v_uid, p_conversation_id, p_client_message_id, p_attachment_kind,
        v_storage_path, p_original_filename, p_declared_mime_type, p_declared_size, NOW() + INTERVAL '1 hour'
    ) RETURNING * INTO v_intent;

    RETURN v_intent;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.create_attachment_upload_intent(
    UUID, TEXT, public.attachment_kind, TEXT, TEXT, BIGINT
) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.create_attachment_upload_intent(
    UUID, TEXT, public.attachment_kind, TEXT, TEXT, BIGINT
) TO authenticated;

-- 7. RPC: Mark Attachment Upload Complete
CREATE OR REPLACE FUNCTION mark_attachment_upload_complete(p_intent_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_intent public.attachment_upload_intents;
BEGIN
    SELECT * INTO v_intent FROM public.attachment_upload_intents WHERE id = p_intent_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Intent not found'; END IF;
    IF v_intent.uploader_id != v_uid THEN RAISE EXCEPTION 'Not authorized'; END IF;
    IF v_intent.status IN ('consumed', 'cancelled', 'failed') THEN RAISE EXCEPTION 'Intent in invalid state'; END IF;
    IF v_intent.expires_at < NOW() THEN RAISE EXCEPTION 'Intent expired'; END IF;
    
    -- Idempotency
    IF v_intent.status = 'uploaded' THEN
        RETURN;
    END IF;

    -- Verify object exists in storage
    IF NOT EXISTS (
        SELECT 1 FROM storage.objects 
        WHERE bucket_id = 'chat-media' 
          AND name = v_intent.storage_path
          AND owner = v_uid
    ) THEN
        RAISE EXCEPTION 'Object not found in storage or not owned by user';
    END IF;

    UPDATE public.attachment_upload_intents
    SET status = 'uploaded', updated_at = NOW()
    WHERE id = p_intent_id;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.mark_attachment_upload_complete(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_attachment_upload_complete(UUID) TO authenticated;

-- 8. RPC: Cancel Attachment Upload
CREATE OR REPLACE FUNCTION cancel_attachment_upload(p_intent_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    UPDATE public.attachment_upload_intents
    SET status = 'cancelled', cancelled_at = NOW(), updated_at = NOW()
    WHERE id = p_intent_id AND uploader_id = v_uid AND status NOT IN ('consumed', 'cancelled');
    
    -- Insert cleanup job
    INSERT INTO public.storage_cleanup_jobs (bucket_name, storage_path, reason)
    SELECT storage_bucket, storage_path, 'cancelled_intent'
    FROM public.attachment_upload_intents WHERE id = p_intent_id;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.cancel_attachment_upload(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cancel_attachment_upload(UUID) TO authenticated;

-- 9. RPC: Send Message (The Finalization Step)
CREATE OR REPLACE FUNCTION send_message(
    p_conversation_id UUID,
    p_client_message_id TEXT,
    p_message_type public.message_type,
    p_text_content TEXT,
    p_metadata JSONB,
    p_reply_to_message_id UUID DEFAULT NULL,
    p_attachment_intent_ids UUID[] DEFAULT NULL
)
RETURNS public.messages
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_active BOOLEAN;
    v_is_member BOOLEAN;
    v_msg public.messages;
    v_intent_id UUID;
    v_intent public.attachment_upload_intents;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

    SELECT (is_suspended = FALSE AND is_deleted = FALSE) INTO v_is_active FROM public.profiles WHERE id = v_uid;
    IF NOT COALESCE(v_is_active, FALSE) THEN RAISE EXCEPTION 'Account inactive'; END IF;

    SELECT EXISTS (
        SELECT 1 FROM public.conversation_members 
        WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active'
    ) INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not a member of this conversation'; END IF;

    -- Idempotency check: if message already exists, return it
    SELECT * INTO v_msg FROM public.messages WHERE sender_id = v_uid AND client_message_id = p_client_message_id;
    IF FOUND THEN
        RETURN v_msg;
    END IF;

    -- Validate intents if provided
    IF p_attachment_intent_ids IS NOT NULL AND array_length(p_attachment_intent_ids, 1) > 0 THEN
        FOREACH v_intent_id IN ARRAY p_attachment_intent_ids LOOP
            SELECT * INTO v_intent FROM public.attachment_upload_intents WHERE id = v_intent_id FOR UPDATE;
            IF NOT FOUND THEN RAISE EXCEPTION 'Intent not found: %', v_intent_id; END IF;
            IF v_intent.uploader_id != v_uid THEN RAISE EXCEPTION 'Intent belongs to someone else'; END IF;
            IF v_intent.conversation_id != p_conversation_id THEN RAISE EXCEPTION 'Intent for wrong conversation'; END IF;
            IF v_intent.status != 'uploaded' THEN RAISE EXCEPTION 'Intent not fully uploaded'; END IF;
            IF v_intent.expires_at < NOW() THEN RAISE EXCEPTION 'Intent expired'; END IF;
        END LOOP;
    END IF;

    -- Insert Message
    INSERT INTO public.messages (
        conversation_id, sender_id, client_message_id, message_type, text_content, metadata, reply_to_message_id
    ) VALUES (
        p_conversation_id, v_uid, p_client_message_id, p_message_type, p_text_content, p_metadata, p_reply_to_message_id
    ) RETURNING * INTO v_msg;

    -- Insert canonical attachments and consume intents
    IF p_attachment_intent_ids IS NOT NULL AND array_length(p_attachment_intent_ids, 1) > 0 THEN
        FOR i IN 1..array_length(p_attachment_intent_ids, 1) LOOP
            v_intent_id := p_attachment_intent_ids[i];
            
            -- Move data
            INSERT INTO public.message_attachments (
                message_id, uploader_id, attachment_kind, storage_bucket, storage_path, thumbnail_path,
                mime_type, original_filename, file_size, sort_order
            )
            SELECT 
                v_msg.id, v_uid, attachment_kind, storage_bucket, storage_path, thumbnail_path,
                declared_mime_type, original_filename, declared_size, i
            FROM public.attachment_upload_intents
            WHERE id = v_intent_id;

            -- Consume
            UPDATE public.attachment_upload_intents
            SET status = 'consumed', consumed_at = NOW(), updated_at = NOW()
            WHERE id = v_intent_id;
        END LOOP;
    END IF;

    -- Update conversation
    UPDATE public.conversations 
    SET last_message_id = v_msg.id, last_activity_at = NOW(), updated_at = NOW()
    WHERE id = p_conversation_id;

    RETURN v_msg;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.send_message(
    UUID, TEXT, public.message_type, TEXT, JSONB, UUID, UUID[]
) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.send_message(
    UUID, TEXT, public.message_type, TEXT, JSONB, UUID, UUID[]
) TO authenticated;

-- 10. RPC: Get Message Details
CREATE OR REPLACE FUNCTION get_message_details(p_message_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_msg public.messages;
    v_attachments JSONB;
    v_result JSONB;
BEGIN
    SELECT * INTO v_msg FROM public.messages WHERE id = p_message_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Message not found'; END IF;

    SELECT jsonb_agg(to_jsonb(a)) INTO v_attachments
    FROM public.message_attachments a
    WHERE a.message_id = p_message_id;

    v_result := to_jsonb(v_msg) || jsonb_build_object('attachments', COALESCE(v_attachments, '[]'::jsonb));
    RETURN v_result;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_message_details(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_message_details(UUID) TO authenticated;
