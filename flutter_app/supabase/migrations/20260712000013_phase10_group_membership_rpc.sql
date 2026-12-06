-- Phase 10: Group Membership RPCs

-- 1. Add Member
CREATE OR REPLACE FUNCTION add_group_member(
    p_conversation_id UUID,
    p_target_user_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_role conversation_role;
    v_can_add BOOLEAN;
    v_target_status membership_status;
BEGIN
    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    IF v_role IS NULL THEN RAISE EXCEPTION 'Caller is not an active member'; END IF;

    SELECT members_can_add_members INTO v_can_add FROM group_permissions WHERE conversation_id = p_conversation_id;

    IF v_role NOT IN ('owner', 'admin') AND NOT v_can_add THEN
        RAISE EXCEPTION 'Caller does not have permission to add members';
    END IF;

    -- Check target user
    SELECT membership_status INTO v_target_status FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    IF v_target_status = 'banned' THEN RAISE EXCEPTION 'Cannot add a banned member'; END IF;
    IF v_target_status = 'active' THEN RAISE EXCEPTION 'User is already a member'; END IF;

    IF v_target_status IS NOT NULL THEN
        UPDATE conversation_members SET membership_status = 'active', joined_at = NOW(), role = 'member', updated_at = NOW()
        WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;
    ELSE
        INSERT INTO conversation_members (conversation_id, user_id, role, membership_status, joined_at)
        VALUES (p_conversation_id, p_target_user_id, 'member', 'active', NOW());
    END IF;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'member_added', 'actorId', v_caller_id, 'targetUserId', p_target_user_id)
    );
END;
$$;

-- 2. Remove Member
CREATE OR REPLACE FUNCTION remove_group_member(
    p_conversation_id UUID,
    p_target_user_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_caller_role conversation_role;
    v_target_role conversation_role;
BEGIN
    SELECT role INTO v_caller_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    SELECT role INTO v_target_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id AND membership_status = 'active';

    IF v_caller_role NOT IN ('owner', 'admin') THEN RAISE EXCEPTION 'Permission denied'; END IF;
    IF v_target_role IS NULL THEN RAISE EXCEPTION 'Target is not an active member'; END IF;

    IF v_caller_role = 'admin' AND v_target_role IN ('owner', 'admin') THEN
        RAISE EXCEPTION 'Admin cannot remove an owner or another admin';
    END IF;

    UPDATE conversation_members SET membership_status = 'removed', left_at = NOW(), updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    UPDATE conversations SET realtime_epoch = realtime_epoch + 1, updated_at = NOW() WHERE id = p_conversation_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'member_removed', 'actorId', v_caller_id, 'targetUserId', p_target_user_id)
    );
END;
$$;

-- 3. Leave Group
CREATE OR REPLACE FUNCTION leave_group(
    p_conversation_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_role conversation_role;
BEGIN
    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    IF v_role IS NULL THEN RAISE EXCEPTION 'You are not an active member'; END IF;
    IF v_role = 'owner' THEN RAISE EXCEPTION 'Owner must transfer ownership or delete group before leaving'; END IF;

    UPDATE conversation_members SET membership_status = 'left', left_at = NOW(), updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id;

    UPDATE conversations SET realtime_epoch = realtime_epoch + 1, updated_at = NOW() WHERE id = p_conversation_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'member_left', 'actorId', v_caller_id)
    );
END;
$$;

-- 4. Ban Member
CREATE OR REPLACE FUNCTION ban_group_member(
    p_conversation_id UUID,
    p_target_user_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_caller_role conversation_role;
    v_target_role conversation_role;
BEGIN
    SELECT role INTO v_caller_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    SELECT role INTO v_target_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id AND membership_status = 'active';

    IF v_caller_role NOT IN ('owner', 'admin') THEN RAISE EXCEPTION 'Permission denied'; END IF;
    IF v_caller_role = 'admin' AND v_target_role IN ('owner', 'admin') THEN
        RAISE EXCEPTION 'Admin cannot ban an owner or another admin';
    END IF;

    -- Upsert logic in case they are not active
    IF EXISTS (SELECT 1 FROM conversation_members WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id) THEN
        UPDATE conversation_members SET membership_status = 'banned', left_at = NOW(), updated_at = NOW()
        WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;
    ELSE
        INSERT INTO conversation_members (conversation_id, user_id, membership_status)
        VALUES (p_conversation_id, p_target_user_id, 'banned');
    END IF;

    UPDATE conversations SET realtime_epoch = realtime_epoch + 1, updated_at = NOW() WHERE id = p_conversation_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'member_banned', 'actorId', v_caller_id, 'targetUserId', p_target_user_id)
    );
END;
$$;

-- 5. Change Role
CREATE OR REPLACE FUNCTION change_group_member_role(
    p_conversation_id UUID,
    p_target_user_id UUID,
    p_new_role conversation_role
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_caller_role conversation_role;
    v_target_role conversation_role;
BEGIN
    SELECT role INTO v_caller_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    SELECT role INTO v_target_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id AND membership_status = 'active';

    IF v_target_role IS NULL THEN RAISE EXCEPTION 'Target is not an active member'; END IF;
    IF p_new_role = 'owner' THEN RAISE EXCEPTION 'Use transfer_group_ownership instead'; END IF;
    IF v_target_role = 'owner' THEN RAISE EXCEPTION 'Cannot demote the owner directly'; END IF;

    IF v_caller_role = 'admin' THEN
        -- Admin can only promote/demote moderators
        IF v_target_role = 'admin' OR p_new_role = 'admin' THEN
            RAISE EXCEPTION 'Admin cannot manage other admins';
        END IF;
    ELSIF v_caller_role != 'owner' THEN
        RAISE EXCEPTION 'Permission denied';
    END IF;

    UPDATE conversation_members SET role = p_new_role, updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'role_changed', 'actorId', v_caller_id, 'targetUserId', p_target_user_id, 'newRole', p_new_role)
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION add_group_member(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION add_group_member(UUID, UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION remove_group_member(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION remove_group_member(UUID, UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION leave_group(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION leave_group(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION ban_group_member(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION ban_group_member(UUID, UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION change_group_member_role(UUID, UUID, conversation_role) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION change_group_member_role(UUID, UUID, conversation_role) TO authenticated;

-- 6. Unban Member
CREATE OR REPLACE FUNCTION unban_group_member(
    p_conversation_id UUID,
    p_target_user_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_caller_role conversation_role;
    v_target_status membership_status;
BEGIN
    SELECT role INTO v_caller_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    IF v_caller_role NOT IN ('owner', 'admin') THEN RAISE EXCEPTION 'Permission denied'; END IF;

    SELECT membership_status INTO v_target_status FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    IF v_target_status != 'banned' THEN RAISE EXCEPTION 'User is not banned'; END IF;

    UPDATE conversation_members SET membership_status = 'removed', updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'member_unbanned', 'actorId', v_caller_id, 'targetUserId', p_target_user_id)
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION unban_group_member(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION unban_group_member(UUID, UUID) TO authenticated;
