-- Phase 10: Media Forward RPCs

-- 1. Prepare Media Forward
CREATE OR REPLACE FUNCTION prepare_media_forward(
    p_source_message_id UUID,
    p_destination_conversation_id UUID,
    p_client_message_id TEXT
) RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_source_msg public.messages;
    v_dest_conv_type public.conversation_type;
    v_dest_role public.conversation_role;
    v_dest_perms RECORD;
    v_job_id UUID;
    v_has_attachments BOOLEAN;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

    -- Validate source message
    SELECT * INTO v_source_msg FROM public.messages WHERE id = p_source_message_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Source message not found'; END IF;
    IF v_source_msg.deleted_for_everyone_at IS NOT NULL THEN RAISE EXCEPTION 'Source message is deleted'; END IF;

    -- Validate caller can read source
    IF NOT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = v_source_msg.conversation_id AND user_id = v_uid AND membership_status = 'active') THEN
        RAISE EXCEPTION 'Cannot read source message';
    END IF;

    -- Validate caller can write to destination
    SELECT conversation_type INTO v_dest_conv_type FROM public.conversations WHERE id = p_destination_conversation_id AND is_deleted = FALSE;
    IF v_dest_conv_type IS NULL THEN RAISE EXCEPTION 'Destination not found or deleted'; END IF;

    SELECT role INTO v_dest_role FROM public.conversation_members WHERE conversation_id = p_destination_conversation_id AND user_id = v_uid AND membership_status = 'active';
    IF v_dest_role IS NULL THEN RAISE EXCEPTION 'Not a member of destination'; END IF;

    IF v_dest_conv_type = 'group' THEN
        SELECT * INTO v_dest_perms FROM public.group_permissions WHERE conversation_id = p_destination_conversation_id;
        IF v_dest_role NOT IN ('owner', 'admin') THEN
            IF NOT v_dest_perms.members_can_send_messages THEN RAISE EXCEPTION 'Cannot send messages to destination'; END IF;
        END IF;
    END IF;

    SELECT EXISTS (SELECT 1 FROM public.message_attachments WHERE message_id = p_source_message_id AND deleted_at IS NULL) INTO v_has_attachments;

    IF NOT v_has_attachments THEN
        -- Insert immediately
        INSERT INTO public.messages (conversation_id, sender_id, client_message_id, message_type, text_content, metadata)
        VALUES (p_destination_conversation_id, v_uid, p_client_message_id, v_source_msg.message_type, v_source_msg.text_content, v_source_msg.metadata);
        
        UPDATE public.conversations SET last_activity_at = NOW(), updated_at = NOW() WHERE id = p_destination_conversation_id;
        RETURN '{"status": "completed"}'::jsonb;
    ELSE
        IF v_dest_conv_type = 'group' AND v_dest_role NOT IN ('owner', 'admin') AND NOT v_dest_perms.members_can_send_media THEN
            RAISE EXCEPTION 'Cannot send media to destination';
        END IF;

        INSERT INTO public.message_forward_jobs (requested_by, source_message_id, destination_conversation_id, client_message_id)
        VALUES (v_uid, p_source_message_id, p_destination_conversation_id, p_client_message_id)
        RETURNING id INTO v_job_id;

        RETURN jsonb_build_object('status', 'pending', 'job_id', v_job_id);
    END IF;
END;
$$;

-- 2. Fetch Pending Jobs (For Edge Function)
CREATE OR REPLACE FUNCTION claim_message_forward_jobs(p_batch_size INT)
RETURNS SETOF public.message_forward_jobs
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    RETURN QUERY
    UPDATE public.message_forward_jobs
    SET status = 'copying', attempt_count = attempt_count + 1, updated_at = NOW()
    WHERE id IN (
        SELECT id FROM public.message_forward_jobs
        WHERE status IN ('pending', 'failed') AND attempt_count < 3
        ORDER BY created_at ASC
        FOR UPDATE SKIP LOCKED
        LIMIT p_batch_size
    )
    RETURNING *;
END;
$$;

-- 3. Finalize Media Forward (Called by Edge Function)
CREATE OR REPLACE FUNCTION finalize_media_forward(
    p_job_id UUID,
    p_new_storage_paths JSONB, -- JSON Object: {"<old_attachment_id>_path": "...", "<old_attachment_id>_thumb": "..."}
    p_error_code TEXT DEFAULT NULL
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_job public.message_forward_jobs;
    v_source_msg public.messages;
    v_new_msg public.messages;
    v_att RECORD;
    v_new_path TEXT;
    v_new_thumb TEXT;
BEGIN
    SELECT * INTO v_job FROM public.message_forward_jobs WHERE id = p_job_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Job not found'; END IF;

    IF p_error_code IS NOT NULL THEN
        UPDATE public.message_forward_jobs SET status = 'failed', failure_code = p_error_code, updated_at = NOW() WHERE id = p_job_id;
        RETURN;
    END IF;

    SELECT * INTO v_source_msg FROM public.messages WHERE id = v_job.source_message_id;

    -- Insert Message
    INSERT INTO public.messages (conversation_id, sender_id, client_message_id, message_type, text_content, metadata)
    VALUES (v_job.destination_conversation_id, v_job.requested_by, v_job.client_message_id, v_source_msg.message_type, v_source_msg.text_content, v_source_msg.metadata)
    RETURNING * INTO v_new_msg;

    -- Insert Attachments
    FOR v_att IN SELECT * FROM public.message_attachments WHERE message_id = v_job.source_message_id AND deleted_at IS NULL LOOP
        v_new_path := p_new_storage_paths->>(v_att.id::text || '_path');
        v_new_thumb := p_new_storage_paths->>(v_att.id::text || '_thumb');

        IF v_new_path IS NOT NULL THEN
            INSERT INTO public.message_attachments (
                message_id, uploader_id, attachment_kind, storage_bucket, storage_path, thumbnail_path,
                mime_type, original_filename, file_size, width, height, duration_ms, sort_order, checksum
            ) VALUES (
                v_new_msg.id, v_job.requested_by, v_att.attachment_kind, v_att.storage_bucket, v_new_path, COALESCE(v_new_thumb, v_att.thumbnail_path),
                v_att.mime_type, v_att.original_filename, v_att.file_size, v_att.width, v_att.height, v_att.duration_ms, v_att.sort_order, v_att.checksum
            );
        END IF;
    END LOOP;

    UPDATE public.conversations SET last_activity_at = NOW(), last_message_id = v_new_msg.id, updated_at = NOW() WHERE id = v_job.destination_conversation_id;
    UPDATE public.message_forward_jobs SET status = 'completed', completed_at = NOW(), updated_at = NOW() WHERE id = p_job_id;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.prepare_media_forward(UUID, UUID, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.prepare_media_forward(UUID, UUID, TEXT) TO authenticated;

-- claim_message_forward_jobs and finalize_media_forward should only be executable by the service role
REVOKE EXECUTE ON FUNCTION public.claim_message_forward_jobs(INT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.finalize_media_forward(UUID, JSONB, TEXT) FROM PUBLIC, anon, authenticated;
