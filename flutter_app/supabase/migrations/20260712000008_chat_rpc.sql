-- RPC to fetch the conversation list for the authenticated user
CREATE OR REPLACE FUNCTION get_conversation_list()
RETURNS TABLE (
    id UUID,
    conversation_type conversation_type,
    display_name TEXT,
    avatar_path TEXT,
    last_message_id UUID,
    last_message_preview TEXT,
    last_activity_at TIMESTAMPTZ,
    unread_count BIGINT,
    is_muted BOOLEAN,
    is_archived BOOLEAN,
    is_pinned BOOLEAN,
    membership_status membership_status,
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
        -- Compute display_name
        CASE 
            WHEN c.conversation_type = 'group' THEN c.title
            ELSE (
                SELECT p.display_name 
                FROM public.conversation_members other_cm
                JOIN public.profiles p ON p.id = other_cm.user_id
                WHERE other_cm.conversation_id = c.id AND other_cm.user_id != v_uid
                LIMIT 1
            )
        END AS display_name,
        -- Compute avatar_path
        CASE 
            WHEN c.conversation_type = 'group' THEN c.avatar_path
            ELSE (
                SELECT p.avatar_path 
                FROM public.conversation_members other_cm
                JOIN public.profiles p ON p.id = other_cm.user_id
                WHERE other_cm.conversation_id = c.id AND other_cm.user_id != v_uid
                LIMIT 1
            )
        END AS avatar_path,
        c.last_message_id,
        -- Compute last_message_preview
        (
            SELECT 
                CASE 
                    WHEN m.deleted_for_everyone_at IS NOT NULL THEN 'This message was deleted'
                    WHEN m.message_type != 'text' THEN 'Sent an attachment'
                    ELSE m.text_content 
                END
            FROM public.messages m 
            WHERE m.id = c.last_message_id
        ) AS last_message_preview,
        c.last_activity_at,
        -- Compute unread_count (messages in conversation created after last_read_at, excluding own messages and hidden messages)
        (
            SELECT COUNT(*)
            FROM public.messages m
            WHERE m.conversation_id = c.id
              AND (cm.last_read_at IS NULL OR m.created_at > cm.last_read_at)
              AND m.sender_id != v_uid
              AND NOT EXISTS (
                  SELECT 1 FROM public.hidden_messages hm 
                  WHERE hm.message_id = m.id AND hm.user_id = v_uid
              )
        ) AS unread_count,
        cm.is_muted,
        cm.is_archived,
        cm.is_pinned,
        cm.membership_status,
        c.updated_at AS server_updated_at
    FROM public.conversations c
    JOIN public.conversation_members cm ON cm.conversation_id = c.id
    WHERE cm.user_id = v_uid 
      AND cm.membership_status IN ('active', 'pending')
      AND c.is_deleted = FALSE
    ORDER BY cm.is_pinned DESC, c.last_activity_at DESC;
END;
$$;

-- RPC to fetch paginated messages for a specific conversation using keyset pagination
CREATE OR REPLACE FUNCTION get_messages(
    p_conversation_id UUID,
    p_cursor TIMESTAMPTZ DEFAULT NULL,
    p_limit INT DEFAULT 50
)
RETURNS SETOF public.messages
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_is_member BOOLEAN;
BEGIN
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    -- Verify membership
    SELECT EXISTS (
        SELECT 1 FROM public.conversation_members
        WHERE conversation_id = p_conversation_id AND user_id = v_uid AND membership_status = 'active'
    ) INTO v_is_member;

    IF NOT v_is_member THEN
        RAISE EXCEPTION 'Not authorized to view these messages';
    END IF;

    RETURN QUERY
    SELECT m.*
    FROM public.messages m
    WHERE m.conversation_id = p_conversation_id
      AND (p_cursor IS NULL OR m.created_at < p_cursor)
      AND NOT EXISTS (
          SELECT 1 FROM public.hidden_messages hm 
          WHERE hm.message_id = m.id AND hm.user_id = v_uid
      )
    ORDER BY m.created_at DESC, m.id DESC
    LIMIT p_limit;
END;
$$;
