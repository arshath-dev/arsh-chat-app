-- Phase 10: Group Invites and Requests RPCs

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Create Invite Link
CREATE OR REPLACE FUNCTION create_group_invite_link(
    p_conversation_id UUID,
    p_expires_in_hours INT,
    p_maximum_uses INT,
    p_requires_approval BOOLEAN
) RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_role conversation_role;
    v_can_create BOOLEAN;
    v_raw_token TEXT;
    v_token_hash TEXT;
BEGIN
    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    IF v_role IS NULL THEN RAISE EXCEPTION 'Caller is not an active member'; END IF;

    SELECT members_can_create_invites INTO v_can_create FROM group_permissions WHERE conversation_id = p_conversation_id;

    IF v_role NOT IN ('owner', 'admin') AND NOT v_can_create THEN
        RAISE EXCEPTION 'Caller does not have permission to create invites';
    END IF;

    v_raw_token := encode(extensions.gen_random_bytes(24), 'base64');
    v_token_hash := encode(extensions.digest(v_raw_token, 'sha256'), 'hex');

    INSERT INTO group_invite_links (
        conversation_id, created_by, token_hash, expires_at, maximum_uses, requires_approval
    ) VALUES (
        p_conversation_id, v_caller_id, v_token_hash, 
        CASE WHEN p_expires_in_hours IS NOT NULL THEN NOW() + (p_expires_in_hours || ' hours')::interval ELSE NULL END,
        p_maximum_uses, p_requires_approval
    );

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'invite_link_created', 'actorId', v_caller_id)
    );

    RETURN v_raw_token;
END;
$$;

-- 2. Revoke Invite Link
CREATE OR REPLACE FUNCTION revoke_group_invite_link(
    p_invite_link_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_conversation_id UUID;
    v_role conversation_role;
    v_can_create BOOLEAN;
BEGIN
    SELECT conversation_id INTO v_conversation_id FROM group_invite_links WHERE id = p_invite_link_id;
    IF v_conversation_id IS NULL THEN RAISE EXCEPTION 'Invite link not found'; END IF;

    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = v_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    SELECT members_can_create_invites INTO v_can_create FROM group_permissions WHERE conversation_id = v_conversation_id;

    IF v_role NOT IN ('owner', 'admin') AND NOT v_can_create THEN
        RAISE EXCEPTION 'Caller does not have permission to revoke invites';
    END IF;

    UPDATE group_invite_links SET is_revoked = TRUE, revoked_at = NOW() WHERE id = p_invite_link_id AND is_revoked = FALSE;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        v_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'invite_link_revoked', 'actorId', v_caller_id)
    );
END;
$$;

-- 3. Join Group With Invite
CREATE OR REPLACE FUNCTION join_group_with_invite(
    p_raw_token TEXT
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_token_hash TEXT := encode(extensions.digest(p_raw_token, 'sha256'), 'hex');
    v_invite RECORD;
    v_target_status membership_status;
    v_is_deleted BOOLEAN;
BEGIN
    SELECT * INTO v_invite FROM group_invite_links WHERE token_hash = v_token_hash FOR UPDATE;
    IF v_invite IS NULL THEN RAISE EXCEPTION 'Invalid invite link'; END IF;

    IF v_invite.is_revoked THEN RAISE EXCEPTION 'Invite link has been revoked'; END IF;
    IF v_invite.expires_at IS NOT NULL AND v_invite.expires_at < NOW() THEN RAISE EXCEPTION 'Invite link has expired'; END IF;
    IF v_invite.maximum_uses IS NOT NULL AND v_invite.current_uses >= v_invite.maximum_uses THEN RAISE EXCEPTION 'Invite link maximum uses reached'; END IF;

    SELECT is_deleted INTO v_is_deleted FROM conversations WHERE id = v_invite.conversation_id FOR SHARE;
    IF v_is_deleted THEN RAISE EXCEPTION 'Group has been deleted'; END IF;

    SELECT membership_status INTO v_target_status FROM conversation_members 
    WHERE conversation_id = v_invite.conversation_id AND user_id = v_caller_id;

    IF v_target_status = 'banned' THEN RAISE EXCEPTION 'You are banned from this group'; END IF;
    IF v_target_status = 'active' THEN RAISE EXCEPTION 'You are already a member'; END IF;
    
    -- Check if blocked by owner (optional, but a basic check is good, avoiding pairwise all)
    -- We skip pairwise all blocks per user spec.

    IF v_invite.requires_approval THEN
        INSERT INTO group_join_requests (conversation_id, user_id, invite_link_id, status)
        VALUES (v_invite.conversation_id, v_caller_id, v_invite.id, 'pending')
        ON CONFLICT (conversation_id, user_id) DO UPDATE SET status = 'pending', updated_at = NOW();
    ELSE
        UPDATE group_invite_links SET current_uses = current_uses + 1 WHERE id = v_invite.id;
        
        IF v_target_status IS NOT NULL THEN
            UPDATE conversation_members SET membership_status = 'active', joined_at = NOW(), role = 'member', updated_at = NOW()
            WHERE conversation_id = v_invite.conversation_id AND user_id = v_caller_id;
        ELSE
            INSERT INTO conversation_members (conversation_id, user_id, role, membership_status, joined_at)
            VALUES (v_invite.conversation_id, v_caller_id, 'member', 'active', NOW());
        END IF;

        INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
        VALUES (
            v_invite.conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
            jsonb_build_object('eventVersion', 1, 'action', 'member_joined', 'actorId', v_caller_id)
        );
    END IF;
END;
$$;

-- 4. Submit Join Request (Without Invite, e.g. public group search later)
CREATE OR REPLACE FUNCTION submit_group_join_request(
    p_conversation_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_is_deleted BOOLEAN;
    v_target_status membership_status;
BEGIN
    SELECT is_deleted INTO v_is_deleted FROM conversations WHERE id = p_conversation_id FOR SHARE;
    IF v_is_deleted THEN RAISE EXCEPTION 'Group has been deleted'; END IF;

    SELECT membership_status INTO v_target_status FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id;

    IF v_target_status = 'banned' THEN RAISE EXCEPTION 'You are banned from this group'; END IF;
    IF v_target_status = 'active' THEN RAISE EXCEPTION 'You are already a member'; END IF;

    INSERT INTO group_join_requests (conversation_id, user_id, status)
    VALUES (p_conversation_id, v_caller_id, 'pending')
    ON CONFLICT (conversation_id, user_id) DO UPDATE SET status = 'pending', updated_at = NOW();
END;
$$;

-- 5. Resolve Join Request
CREATE OR REPLACE FUNCTION resolve_group_join_request(
    p_request_id UUID,
    p_approve BOOLEAN
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_request RECORD;
    v_role conversation_role;
    v_can_approve BOOLEAN;
    v_target_status membership_status;
BEGIN
    SELECT * INTO v_request FROM group_join_requests WHERE id = p_request_id FOR UPDATE;
    IF v_request IS NULL OR v_request.status != 'pending' THEN RAISE EXCEPTION 'Invalid or already resolved request'; END IF;

    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = v_request.conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    SELECT moderators_can_approve_requests INTO v_can_approve FROM group_permissions WHERE conversation_id = v_request.conversation_id;

    IF v_role NOT IN ('owner', 'admin') AND NOT (v_role = 'moderator' AND v_can_approve) THEN
        RAISE EXCEPTION 'Permission denied';
    END IF;

    IF p_approve THEN
        SELECT membership_status INTO v_target_status FROM conversation_members 
        WHERE conversation_id = v_request.conversation_id AND user_id = v_request.user_id;

        IF v_target_status = 'banned' THEN RAISE EXCEPTION 'User is banned'; END IF;

        UPDATE group_join_requests SET status = 'approved', reviewed_by = v_caller_id, reviewed_at = NOW() WHERE id = p_request_id;
        
        IF v_request.invite_link_id IS NOT NULL THEN
            UPDATE group_invite_links SET current_uses = current_uses + 1 WHERE id = v_request.invite_link_id;
        END IF;

        IF v_target_status IS NOT NULL THEN
            UPDATE conversation_members SET membership_status = 'active', joined_at = NOW(), role = 'member', updated_at = NOW()
            WHERE conversation_id = v_request.conversation_id AND user_id = v_request.user_id;
        ELSE
            INSERT INTO conversation_members (conversation_id, user_id, role, membership_status, joined_at)
            VALUES (v_request.conversation_id, v_request.user_id, 'member', 'active', NOW());
        END IF;

        INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
        VALUES (
            v_request.conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
            jsonb_build_object('eventVersion', 1, 'action', 'join_request_approved', 'actorId', v_caller_id, 'targetUserId', v_request.user_id)
        );
    ELSE
        UPDATE group_join_requests SET status = 'rejected', reviewed_by = v_caller_id, reviewed_at = NOW() WHERE id = p_request_id;
    END IF;
END;
$$;

REVOKE EXECUTE ON FUNCTION create_group_invite_link(UUID, INT, INT, BOOLEAN) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION create_group_invite_link(UUID, INT, INT, BOOLEAN) TO authenticated;

REVOKE EXECUTE ON FUNCTION revoke_group_invite_link(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION revoke_group_invite_link(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION join_group_with_invite(TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION join_group_with_invite(TEXT) TO authenticated;

REVOKE EXECUTE ON FUNCTION submit_group_join_request(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION submit_group_join_request(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION resolve_group_join_request(UUID, BOOLEAN) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION resolve_group_join_request(UUID, BOOLEAN) TO authenticated;
