-- Phase 10: Group Fetching RPCs

-- 1. Get Group Snapshot
CREATE OR REPLACE FUNCTION get_group_snapshot(p_conversation_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_member BOOLEAN;
    v_conv RECORD;
    v_perms RECORD;
BEGIN
    SELECT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active') INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not authorized'; END IF;

    SELECT * INTO v_conv FROM public.conversations WHERE id = p_conversation_id AND is_deleted = FALSE;
    IF v_conv IS NULL THEN RAISE EXCEPTION 'Conversation deleted or not found'; END IF;

    SELECT * INTO v_perms FROM public.group_permissions WHERE conversation_id = p_conversation_id;

    RETURN jsonb_build_object(
        'id', v_conv.id,
        'title', v_conv.title,
        'description', v_conv.description,
        'avatar_path', v_conv.avatar_path,
        'created_by', v_conv.created_by,
        'created_at', v_conv.created_at,
        'updated_at', v_conv.updated_at,
        'realtime_epoch', v_conv.realtime_epoch,
        'permissions', COALESCE(to_jsonb(v_perms), '{}'::jsonb)
    );
END;
$$;

-- 2. Get Group Members
CREATE OR REPLACE FUNCTION get_group_members(p_conversation_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_member BOOLEAN;
    v_members JSONB;
BEGIN
    SELECT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active') INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not authorized'; END IF;

    SELECT jsonb_agg(
        jsonb_build_object(
            'user_id', cm.user_id,
            'role', cm.role,
            'membership_status', cm.membership_status,
            'joined_at', cm.joined_at,
            'profile', jsonb_build_object(
                'id', p.id,
                'username', p.username,
                'display_name', p.display_name,
                'avatar_path', p.avatar_path
            )
        )
    ) INTO v_members
    FROM public.conversation_members cm
    JOIN public.profiles p ON p.id = cm.user_id
    WHERE cm.conversation_id = p_conversation_id AND cm.membership_status IN ('active', 'banned', 'pending');

    RETURN COALESCE(v_members, '[]'::jsonb);
END;
$$;

-- 3. Get Group Permissions
CREATE OR REPLACE FUNCTION get_group_permissions(p_conversation_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_member BOOLEAN;
    v_perms RECORD;
BEGIN
    SELECT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active') INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not authorized'; END IF;

    SELECT * INTO v_perms FROM public.group_permissions WHERE conversation_id = p_conversation_id;
    RETURN COALESCE(to_jsonb(v_perms), '{}'::jsonb);
END;
$$;

-- 4. Get Pinned Messages
CREATE OR REPLACE FUNCTION get_pinned_messages(p_conversation_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_member BOOLEAN;
    v_pins JSONB;
BEGIN
    SELECT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active') INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not authorized'; END IF;

    SELECT jsonb_agg(
        jsonb_build_object(
            'message_id', cpm.message_id,
            'pinned_by', cpm.pinned_by,
            'pinned_at', cpm.pinned_at,
            'message', to_jsonb(m.*)
        )
    ) INTO v_pins
    FROM public.conversation_pinned_messages cpm
    JOIN public.messages m ON m.id = cpm.message_id
    WHERE cpm.conversation_id = p_conversation_id
      AND m.deleted_for_everyone_at IS NULL
      AND NOT EXISTS (SELECT 1 FROM public.hidden_messages hm WHERE hm.message_id = m.id AND hm.user_id = v_uid);

    RETURN COALESCE(v_pins, '[]'::jsonb);
END;
$$;

-- 5. Get Message Context
CREATE OR REPLACE FUNCTION get_message_context(p_message_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_msg public.messages;
    v_is_member BOOLEAN;
    v_context_messages JSONB;
BEGIN
    SELECT * INTO v_msg FROM public.messages WHERE id = p_message_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Message not found'; END IF;

    SELECT EXISTS (SELECT 1 FROM public.conversation_members WHERE conversation_id = v_msg.conversation_id AND user_id = v_uid AND membership_status = 'active') INTO v_is_member;
    IF NOT v_is_member THEN RAISE EXCEPTION 'Not authorized'; END IF;

    WITH context AS (
        (SELECT * FROM public.messages 
         WHERE conversation_id = v_msg.conversation_id AND created_at < v_msg.created_at
           AND deleted_for_everyone_at IS NULL
           AND NOT EXISTS (SELECT 1 FROM public.hidden_messages hm WHERE hm.message_id = id AND hm.user_id = v_uid)
         ORDER BY created_at DESC LIMIT 10)
        UNION ALL
        (SELECT * FROM public.messages WHERE id = p_message_id)
        UNION ALL
        (SELECT * FROM public.messages 
         WHERE conversation_id = v_msg.conversation_id AND created_at > v_msg.created_at
           AND deleted_for_everyone_at IS NULL
           AND NOT EXISTS (SELECT 1 FROM public.hidden_messages hm WHERE hm.message_id = id AND hm.user_id = v_uid)
         ORDER BY created_at ASC LIMIT 10)
    )
    SELECT jsonb_agg(to_jsonb(c.*)) INTO v_context_messages FROM context c;

    RETURN COALESCE(v_context_messages, '[]'::jsonb);
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_group_snapshot(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_group_snapshot(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.get_group_members(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_group_members(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.get_group_permissions(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_group_permissions(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.get_pinned_messages(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_pinned_messages(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.get_message_context(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_message_context(UUID) TO authenticated;
