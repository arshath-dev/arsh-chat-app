-- 1. Profile Additions for QR Sharing
ALTER TABLE public.profiles
ADD COLUMN profile_share_token TEXT UNIQUE DEFAULT replace(uuid_generate_v4()::text, '-', ''),
ADD COLUMN profile_share_enabled BOOLEAN DEFAULT TRUE,
ADD COLUMN profile_share_token_created_at TIMESTAMPTZ DEFAULT NOW();

-- 2. Connection RPCs
-- Send Connection Request
CREATE OR REPLACE FUNCTION send_connection_request(p_target_user_id UUID)
RETURNS public.connections
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_conn public.connections;
    v_is_blocked BOOLEAN;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
    IF v_uid = p_target_user_id THEN RAISE EXCEPTION 'Cannot connect to self'; END IF;

    -- Check block status
    SELECT EXISTS (
        SELECT 1 FROM public.blocked_users 
        WHERE (blocker_id = v_uid AND blocked_user_id = p_target_user_id)
           OR (blocker_id = p_target_user_id AND blocked_user_id = v_uid)
    ) INTO v_is_blocked;

    IF v_is_blocked THEN RAISE EXCEPTION 'Cannot send request to this user'; END IF;

    -- Check if an incoming request already exists
    IF EXISTS (
        SELECT 1 FROM public.connections 
        WHERE requester_id = p_target_user_id AND recipient_id = v_uid AND status = 'pending'
    ) THEN
        RAISE EXCEPTION 'incoming_request_exists';
    END IF;

    -- Upsert connection request
    INSERT INTO public.connections (requester_id, recipient_id, status, created_at, updated_at)
    VALUES (v_uid, p_target_user_id, 'pending', NOW(), NOW())
    ON CONFLICT (requester_id, recipient_id) DO UPDATE 
    SET status = 'pending', updated_at = NOW()
    RETURNING * INTO v_conn;

    RETURN v_conn;
END;
$$;

-- Accept Request
CREATE OR REPLACE FUNCTION accept_connection_request(p_request_id UUID)
RETURNS public.connections
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_conn public.connections;
BEGIN
    UPDATE public.connections
    SET status = 'accepted', responded_at = NOW(), updated_at = NOW()
    WHERE id = p_request_id AND recipient_id = v_uid AND status = 'pending'
    RETURNING * INTO v_conn;

    IF v_conn.id IS NULL THEN
        RAISE EXCEPTION 'Request not found or not pending';
    END IF;

    RETURN v_conn;
END;
$$;

-- Reject Request
CREATE OR REPLACE FUNCTION reject_connection_request(p_request_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    UPDATE public.connections
    SET status = 'rejected', responded_at = NOW(), updated_at = NOW()
    WHERE id = p_request_id AND recipient_id = v_uid AND status = 'pending';
END;
$$;

-- Cancel Request
CREATE OR REPLACE FUNCTION cancel_connection_request(p_request_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    -- We can either set to 'cancelled' or delete. Setting to cancelled keeps history but might violate UNIQUE constraint later if they try again. 
    -- The ON CONFLICT in send_connection_request handles updates, so it's fine.
    UPDATE public.connections
    SET status = 'cancelled', responded_at = NOW(), updated_at = NOW()
    WHERE id = p_request_id AND requester_id = v_uid AND status = 'pending';
END;
$$;

-- Remove Connection
CREATE OR REPLACE FUNCTION remove_connection(p_connection_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    DELETE FROM public.connections
    WHERE id = p_connection_id AND (requester_id = v_uid OR recipient_id = v_uid);
END;
$$;

-- Block User
CREATE OR REPLACE FUNCTION block_user(p_target_user_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    IF v_uid = p_target_user_id THEN RAISE EXCEPTION 'Cannot block self'; END IF;

    INSERT INTO public.blocked_users (blocker_id, blocked_user_id, created_at)
    VALUES (v_uid, p_target_user_id, NOW())
    ON CONFLICT DO NOTHING;

    -- Remove any connections or requests
    DELETE FROM public.connections
    WHERE (requester_id = v_uid AND recipient_id = p_target_user_id)
       OR (requester_id = p_target_user_id AND recipient_id = v_uid);
END;
$$;

-- Unblock User
CREATE OR REPLACE FUNCTION unblock_user(p_target_user_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    DELETE FROM public.blocked_users
    WHERE blocker_id = v_uid AND blocked_user_id = p_target_user_id;
END;
$$;

-- Get or Create Direct Conversation
CREATE OR REPLACE FUNCTION get_or_create_direct_conversation(p_target_user_id UUID)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_conversation_id UUID;
    v_is_connected BOOLEAN;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;

    -- Ensure they are connected
    SELECT EXISTS (
        SELECT 1 FROM public.connections 
        WHERE status = 'accepted' 
          AND ((requester_id = v_uid AND recipient_id = p_target_user_id) 
            OR (requester_id = p_target_user_id AND recipient_id = v_uid))
    ) INTO v_is_connected;

    IF NOT v_is_connected THEN RAISE EXCEPTION 'Must be connected to start a direct chat'; END IF;

    -- Look for existing direct conversation
    SELECT c.id INTO v_conversation_id
    FROM public.conversations c
    JOIN public.conversation_members cm1 ON cm1.conversation_id = c.id AND cm1.user_id = v_uid
    JOIN public.conversation_members cm2 ON cm2.conversation_id = c.id AND cm2.user_id = p_target_user_id
    WHERE c.conversation_type = 'direct'
    LIMIT 1;

    -- If found, return it
    IF v_conversation_id IS NOT NULL THEN
        RETURN v_conversation_id;
    END IF;

    -- Otherwise, create new conversation atomically
    INSERT INTO public.conversations (conversation_type, created_by, created_at, updated_at)
    VALUES ('direct', v_uid, NOW(), NOW())
    RETURNING id INTO v_conversation_id;

    -- Add members
    INSERT INTO public.conversation_members (conversation_id, user_id, membership_status, joined_at)
    VALUES 
        (v_conversation_id, v_uid, 'active', NOW()),
        (v_conversation_id, p_target_user_id, 'active', NOW());

    RETURN v_conversation_id;
END;
$$;

-- Search Users
CREATE OR REPLACE FUNCTION search_users(p_search_query TEXT, p_limit INT DEFAULT 20, p_cursor TIMESTAMPTZ DEFAULT NULL)
RETURNS TABLE (
    id UUID,
    username TEXT,
    display_name TEXT,
    avatar_path TEXT,
    bio TEXT,
    relationship_state TEXT
)
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_query TEXT := lower(trim(p_search_query));
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
    IF length(v_query) < 2 THEN RAISE EXCEPTION 'Search query too short'; END IF;

    RETURN QUERY
    SELECT 
        p.id, p.username, p.display_name, p.avatar_path, p.bio,
        CASE 
            WHEN b_me.blocker_id IS NOT NULL THEN 'none' -- Mask blocked_me
            WHEN c.status = 'accepted' THEN 'accepted'
            WHEN c.status = 'pending' AND c.requester_id = v_uid THEN 'pending_outgoing'
            WHEN c.status = 'pending' AND c.recipient_id = v_uid THEN 'pending_incoming'
            ELSE 'none'
        END AS relationship_state
    FROM public.profiles p
    LEFT JOIN public.blocked_users b_them ON b_them.blocker_id = v_uid AND b_them.blocked_user_id = p.id
    LEFT JOIN public.blocked_users b_me ON b_me.blocker_id = p.id AND b_me.blocked_user_id = v_uid
    LEFT JOIN public.connections c ON (c.requester_id = v_uid AND c.recipient_id = p.id) OR (c.requester_id = p.id AND c.recipient_id = v_uid)
    WHERE p.id != v_uid
      AND b_them.blocker_id IS NULL -- Exclude users I blocked
      AND (p.is_suspended = FALSE AND p.is_deleted = FALSE)
      AND (lower(p.username) LIKE v_query || '%' OR lower(p.display_name) LIKE '%' || v_query || '%')
      AND (p_cursor IS NULL OR p.created_at < p_cursor)
    ORDER BY p.created_at DESC
    LIMIT p_limit;
END;
$$;
