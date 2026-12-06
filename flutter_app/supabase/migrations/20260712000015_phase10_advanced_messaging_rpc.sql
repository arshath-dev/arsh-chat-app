-- Phase 10: Advanced Messaging RPCs

-- Drop the old send_message to replace it with the new signature
DROP FUNCTION IF EXISTS public.send_message(UUID, TEXT, public.message_type, TEXT, JSONB, UUID, UUID[]);

-- 1. Send Message (with mentions and strict role checks)
CREATE OR REPLACE FUNCTION send_message(
    p_conversation_id UUID,
    p_client_message_id TEXT,
    p_message_type public.message_type,
    p_text_content TEXT,
    p_metadata JSONB,
    p_reply_to_message_id UUID DEFAULT NULL,
    p_attachment_intent_ids UUID[] DEFAULT NULL,
    p_mentioned_user_ids UUID[] DEFAULT NULL
)
RETURNS public.messages
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_active BOOLEAN;
    v_role public.conversation_role;
    v_conv_type public.conversation_type;
    v_msg public.messages;
    v_intent_id UUID;
    v_intent public.attachment_upload_intents;
    v_perms RECORD;
    v_target_id UUID;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

    SELECT (is_suspended = FALSE AND is_deleted = FALSE) INTO v_is_active FROM public.profiles WHERE id = v_uid;
    IF NOT COALESCE(v_is_active, FALSE) THEN RAISE EXCEPTION 'Account inactive'; END IF;

    SELECT role INTO v_role FROM public.conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active';
    IF v_role IS NULL THEN RAISE EXCEPTION 'Not an active member of this conversation'; END IF;

    SELECT conversation_type INTO v_conv_type FROM public.conversations WHERE id = p_conversation_id AND is_deleted = FALSE;
    IF v_conv_type IS NULL THEN RAISE EXCEPTION 'Conversation deleted or not found'; END IF;

    IF v_conv_type = 'group' THEN
        SELECT * INTO v_perms FROM public.group_permissions WHERE conversation_id = p_conversation_id;
        IF v_role NOT IN ('owner', 'admin') THEN
            IF NOT v_perms.members_can_send_messages THEN RAISE EXCEPTION 'Members cannot send messages in this group'; END IF;
            IF p_attachment_intent_ids IS NOT NULL AND array_length(p_attachment_intent_ids, 1) > 0 AND NOT v_perms.members_can_send_media THEN
                RAISE EXCEPTION 'Members cannot send media in this group';
            END IF;
        END IF;
    END IF;

    -- Idempotency check
    SELECT * INTO v_msg FROM public.messages WHERE sender_id = v_uid AND client_message_id = p_client_message_id;
    IF FOUND THEN RETURN v_msg; END IF;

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

    -- Process mentions
    IF p_mentioned_user_ids IS NOT NULL AND array_length(p_mentioned_user_ids, 1) > 0 THEN
        IF array_length(p_mentioned_user_ids, 1) > 50 THEN RAISE EXCEPTION 'Too many mentions'; END IF;
        FOREACH v_target_id IN ARRAY p_mentioned_user_ids LOOP
            -- Verify target is an active member
            IF EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_target_id AND membership_status = 'active') THEN
                INSERT INTO public.message_mentions (message_id, mentioned_user_id) VALUES (v_msg.id, v_target_id) ON CONFLICT DO NOTHING;
            END IF;
        END LOOP;
    END IF;

    -- Insert canonical attachments and consume intents
    IF p_attachment_intent_ids IS NOT NULL AND array_length(p_attachment_intent_ids, 1) > 0 THEN
        FOR i IN 1..array_length(p_attachment_intent_ids, 1) LOOP
            v_intent_id := p_attachment_intent_ids[i];
            
            INSERT INTO public.message_attachments (
                message_id, uploader_id, attachment_kind, storage_bucket, storage_path, thumbnail_path,
                mime_type, original_filename, file_size, sort_order
            )
            SELECT 
                v_msg.id, v_uid, attachment_kind, storage_bucket, storage_path, thumbnail_path,
                declared_mime_type, original_filename, declared_size, i
            FROM public.attachment_upload_intents
            WHERE id = v_intent_id;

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

-- 2. Edit Message
CREATE OR REPLACE FUNCTION edit_message(
    p_message_id UUID,
    p_new_text_content TEXT,
    p_new_metadata JSONB DEFAULT NULL
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_msg public.messages;
    v_is_active BOOLEAN;
BEGIN
    SELECT * INTO v_msg FROM public.messages WHERE id = p_message_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Message not found'; END IF;
    IF v_msg.sender_id != v_uid THEN RAISE EXCEPTION 'Cannot edit someone else''s message'; END IF;
    IF v_msg.message_type = 'system' THEN RAISE EXCEPTION 'Cannot edit system messages'; END IF;
    IF v_msg.deleted_for_everyone_at IS NOT NULL THEN RAISE EXCEPTION 'Cannot edit a deleted message'; END IF;

    -- Check if within edit window (e.g., 24 hours). We'll enforce a generous window or leave it flexible.
    IF v_msg.created_at < NOW() - INTERVAL '48 hours' THEN
        RAISE EXCEPTION 'Edit time window expired';
    END IF;

    -- Save to edit history
    INSERT INTO public.message_edit_history (message_id, editor_id, version, previous_text_content, previous_metadata)
    VALUES (p_message_id, v_uid, COALESCE(v_msg.edit_count, 0) + 1, v_msg.text_content, v_msg.metadata);

    -- Update message
    UPDATE public.messages
    SET text_content = p_new_text_content,
        metadata = COALESCE(p_new_metadata, metadata),
        edited_at = NOW(),
        edit_count = COALESCE(edit_count, 0) + 1,
        updated_at = NOW()
    WHERE id = p_message_id;
END;
$$;

-- 3. Search Conversation Messages
CREATE OR REPLACE FUNCTION search_conversation_messages(
    p_conversation_id UUID,
    p_query TEXT,
    p_limit INT DEFAULT 50,
    p_offset INT DEFAULT 0
) RETURNS SETOF public.messages
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_member BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM public.conversation_members 
        WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active'
    ) INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not authorized'; END IF;

    RETURN QUERY
    SELECT m.* FROM public.messages m
    WHERE m.conversation_id = p_conversation_id
      AND m.deleted_for_everyone_at IS NULL
      AND m.message_type != 'system'
      AND m.text_search_vector @@ to_tsquery('simple', p_query || ':*')
      AND NOT EXISTS (SELECT 1 FROM public.hidden_messages hm WHERE hm.message_id = m.id AND hm.user_id = v_uid)
    ORDER BY ts_rank(m.text_search_vector, to_tsquery('simple', p_query || ':*')) DESC, m.created_at DESC
    LIMIT p_limit OFFSET p_offset;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.send_message(UUID, TEXT, public.message_type, TEXT, JSONB, UUID, UUID[], UUID[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.send_message(UUID, TEXT, public.message_type, TEXT, JSONB, UUID, UUID[], UUID[]) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.edit_message(UUID, TEXT, JSONB) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.edit_message(UUID, TEXT, JSONB) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.search_conversation_messages(UUID, TEXT, INT, INT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.search_conversation_messages(UUID, TEXT, INT, INT) TO authenticated;
