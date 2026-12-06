-- Phase 10: Message Actions RPCs

-- Drop old delete_message_for_everyone
DROP FUNCTION IF EXISTS public.delete_message_for_everyone(UUID);

-- 1. Delete Message For Everyone
CREATE OR REPLACE FUNCTION delete_message_for_everyone(p_message_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_msg public.messages;
    v_caller_role public.conversation_role;
    v_sender_role public.conversation_role;
    v_conv_type public.conversation_type;
    v_can_delete BOOLEAN;
BEGIN
    IF v_uid IS NULL THEN RETURN '{"error": "Unauthorized", "code": "UNAUTHORIZED"}'::jsonb; END IF;
    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_uid AND is_suspended = FALSE AND is_deleted = FALSE) THEN
        RETURN '{"error": "Account inactive", "code": "ACCOUNT_INACTIVE"}'::jsonb;
    END IF;

    SELECT * INTO v_msg FROM public.messages WHERE id = p_message_id FOR UPDATE;
    IF NOT FOUND THEN RETURN '{"error": "Not found", "code": "NOT_FOUND"}'::jsonb; END IF;
    IF v_msg.deleted_for_everyone_at IS NOT NULL THEN RETURN '{"success": true, "already_deleted": true}'::jsonb; END IF;
    IF v_msg.message_type = 'system' THEN RETURN '{"error": "Cannot delete system messages", "code": "SYSTEM_MESSAGE"}'::jsonb; END IF;

    IF v_msg.sender_id != v_uid THEN
        -- Check moderation permissions
        SELECT conversation_type INTO v_conv_type FROM public.conversations WHERE id = v_msg.conversation_id;
        IF v_conv_type = 'group' THEN
            SELECT role INTO v_caller_role FROM public.conversation_members WHERE conversation_id = v_msg.conversation_id AND user_id = v_uid AND membership_status = 'active';
            IF v_caller_role IS NULL THEN RETURN '{"error": "Not an active member", "code": "NOT_MEMBER"}'::jsonb; END IF;

            SELECT moderators_can_remove_messages INTO v_can_delete FROM public.group_permissions WHERE conversation_id = v_msg.conversation_id;
            IF v_caller_role NOT IN ('owner', 'admin') AND NOT (v_caller_role = 'moderator' AND v_can_delete) THEN
                RETURN '{"error": "Permission denied", "code": "PERMISSION_DENIED"}'::jsonb;
            END IF;

            -- Don't allow moderators to delete admin/owner messages
            SELECT role INTO v_sender_role FROM public.conversation_members WHERE conversation_id = v_msg.conversation_id AND user_id = v_msg.sender_id;
            IF v_caller_role = 'moderator' AND v_sender_role IN ('owner', 'admin', 'moderator') THEN
                RETURN '{"error": "Cannot delete message of equal or higher role", "code": "PERMISSION_DENIED"}'::jsonb;
            END IF;
            IF v_caller_role = 'admin' AND v_sender_role = 'owner' THEN
                RETURN '{"error": "Cannot delete owner message", "code": "PERMISSION_DENIED"}'::jsonb;
            END IF;
        ELSE
            RETURN '{"error": "Permission denied", "code": "PERMISSION_DENIED"}'::jsonb;
        END IF;
    ELSE
        -- Original sender
        IF (now() - v_msg.created_at) > '24 hours'::INTERVAL THEN
            RETURN '{"error": "Time limit exceeded", "code": "TIME_LIMIT_EXCEEDED"}'::jsonb;
        END IF;
    END IF;

    UPDATE public.messages
    SET text_content = NULL,
        metadata = '{"deleted": true, "deletionVersion": 1}'::jsonb,
        deleted_for_everyone_at = now(),
        updated_at = now()
    WHERE id = p_message_id;

    UPDATE public.message_attachments
    SET deleted_at = now()
    WHERE message_id = p_message_id AND deleted_at IS NULL;

    RETURN '{"success": true}'::jsonb;
END;
$$;

-- 2. Hide Message For Me
CREATE OR REPLACE FUNCTION hide_message_for_me(p_message_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
    INSERT INTO public.hidden_messages (message_id, user_id) VALUES (p_message_id, v_uid) ON CONFLICT DO NOTHING;
END;
$$;

-- 3. Pin Message
CREATE OR REPLACE FUNCTION pin_message(p_conversation_id UUID, p_message_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_role public.conversation_role;
    v_can_pin BOOLEAN;
BEGIN
    SELECT role INTO v_role FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active';
    IF v_role IS NULL THEN RAISE EXCEPTION 'Not an active member'; END IF;

    SELECT moderators_can_pin_messages INTO v_can_pin FROM public.group_permissions WHERE conversation_id = p_conversation_id;
    IF v_role NOT IN ('owner', 'admin') AND NOT (v_role = 'moderator' AND v_can_pin) THEN
        RAISE EXCEPTION 'Permission denied';
    END IF;

    INSERT INTO public.conversation_pinned_messages (conversation_id, message_id, pinned_by)
    VALUES (p_conversation_id, p_message_id, v_uid)
    ON CONFLICT (conversation_id, message_id) DO NOTHING;
END;
$$;

-- 4. Unpin Message
CREATE OR REPLACE FUNCTION unpin_message(p_conversation_id UUID, p_message_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_role public.conversation_role;
    v_can_pin BOOLEAN;
BEGIN
    SELECT role INTO v_role FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active';
    IF v_role IS NULL THEN RAISE EXCEPTION 'Not an active member'; END IF;

    SELECT moderators_can_pin_messages INTO v_can_pin FROM public.group_permissions WHERE conversation_id = p_conversation_id;
    IF v_role NOT IN ('owner', 'admin') AND NOT (v_role = 'moderator' AND v_can_pin) THEN
        RAISE EXCEPTION 'Permission denied';
    END IF;

    DELETE FROM public.conversation_pinned_messages WHERE conversation_id = p_conversation_id AND message_id = p_message_id;
END;
$$;

-- 5. Set Message Reaction
CREATE OR REPLACE FUNCTION set_message_reaction(p_message_id UUID, p_reaction TEXT)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_conv_id UUID;
    v_is_member BOOLEAN;
BEGIN
    SELECT conversation_id INTO v_conv_id FROM public.messages WHERE id = p_message_id;
    SELECT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = v_conv_id AND user_id = v_uid AND membership_status = 'active') INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not an active member'; END IF;

    INSERT INTO public.message_reactions (message_id, user_id, reaction)
    VALUES (p_message_id, v_uid, p_reaction)
    ON CONFLICT (message_id, user_id) DO UPDATE SET reaction = p_reaction, updated_at = NOW();
END;
$$;

-- 6. Remove Message Reaction
CREATE OR REPLACE FUNCTION remove_message_reaction(p_message_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    DELETE FROM public.message_reactions WHERE message_id = p_message_id AND user_id = v_uid;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.delete_message_for_everyone(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_message_for_everyone(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.hide_message_for_me(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.hide_message_for_me(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.pin_message(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.pin_message(UUID, UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.unpin_message(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.unpin_message(UUID, UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.set_message_reaction(UUID, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_message_reaction(UUID, TEXT) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.remove_message_reaction(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.remove_message_reaction(UUID) TO authenticated;
