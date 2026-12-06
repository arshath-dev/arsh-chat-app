-- Phase 10: Group Lifecycle RPCs

-- 1. Create Group
CREATE OR REPLACE FUNCTION create_group(
    p_title TEXT,
    p_description TEXT,
    p_selected_user_ids UUID[]
) RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_conversation_id UUID;
    v_target_id UUID;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM profiles WHERE id = v_caller_id AND is_suspended = FALSE AND is_deleted = FALSE) THEN
        RAISE EXCEPTION 'Caller account is not active';
    END IF;

    FOREACH v_target_id IN ARRAY p_selected_user_ids LOOP
        IF NOT EXISTS (SELECT 1 FROM profiles WHERE id = v_target_id AND is_suspended = FALSE AND is_deleted = FALSE) THEN
            RAISE EXCEPTION 'Selected user % is not active', v_target_id;
        END IF;

        IF EXISTS (SELECT 1 FROM blocked_users WHERE (blocker_id = v_caller_id AND blocked_user_id = v_target_id) OR (blocker_id = v_target_id AND blocked_user_id = v_caller_id)) THEN
            RAISE EXCEPTION 'Cannot add blocked or blocking user %', v_target_id;
        END IF;
    END LOOP;

    INSERT INTO conversations (conversation_type, title, description, created_by)
    VALUES ('group', p_title, p_description, v_caller_id)
    RETURNING id INTO v_conversation_id;

    INSERT INTO conversation_members (conversation_id, user_id, role, membership_status, joined_at)
    VALUES (v_conversation_id, v_caller_id, 'owner', 'active', NOW());

    FOREACH v_target_id IN ARRAY p_selected_user_ids LOOP
        INSERT INTO conversation_members (conversation_id, user_id, role, membership_status, joined_at)
        VALUES (v_conversation_id, v_target_id, 'member', 'active', NOW());
    END LOOP;

    INSERT INTO group_permissions (conversation_id)
    VALUES (v_conversation_id);

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        v_conversation_id, 
        v_caller_id, 
        gen_random_uuid()::text, 
        'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'group_created', 'actorId', v_caller_id)
    );

    RETURN v_conversation_id;
END;
$$;

-- 2. Update Group Details
CREATE OR REPLACE FUNCTION update_group_details(
    p_conversation_id UUID,
    p_title TEXT,
    p_description TEXT
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_role conversation_role;
    v_can_edit BOOLEAN;
BEGIN
    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    IF v_role IS NULL THEN RAISE EXCEPTION 'Caller is not an active member'; END IF;

    SELECT members_can_edit_group_info INTO v_can_edit FROM group_permissions WHERE conversation_id = p_conversation_id;

    IF v_role NOT IN ('owner', 'admin') AND NOT v_can_edit THEN
        RAISE EXCEPTION 'Caller does not have permission to edit group info';
    END IF;

    UPDATE conversations SET title = p_title, description = p_description, updated_at = NOW() WHERE id = p_conversation_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'group_details_changed', 'actorId', v_caller_id)
    );
END;
$$;

-- 3. Delete Group
CREATE OR REPLACE FUNCTION delete_group(
    p_conversation_id UUID,
    p_reason TEXT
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

    IF v_role != 'owner' THEN RAISE EXCEPTION 'Only owner can delete the group'; END IF;

    UPDATE conversations 
    SET is_deleted = TRUE, deleted_at = NOW(), deleted_by = v_caller_id, purge_after = NOW() + INTERVAL '30 days',
        deletion_reason = p_reason, realtime_epoch = realtime_epoch + 1, updated_at = NOW()
    WHERE id = p_conversation_id AND is_deleted = FALSE;

    UPDATE group_invite_links SET is_revoked = TRUE, revoked_at = NOW() WHERE conversation_id = p_conversation_id AND is_revoked = FALSE;
    UPDATE group_join_requests SET status = 'cancelled' WHERE conversation_id = p_conversation_id AND status = 'pending';

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'group_deleted', 'actorId', v_caller_id)
    );
END;
$$;

-- 4. Restore Group
CREATE OR REPLACE FUNCTION restore_group(
    p_conversation_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_owner_id UUID;
BEGIN
    SELECT deleted_by INTO v_owner_id FROM conversations 
    WHERE id = p_conversation_id AND is_deleted = TRUE AND purge_after > NOW();

    IF v_owner_id IS NULL THEN RAISE EXCEPTION 'Group not found or past purge date'; END IF;
    IF v_caller_id != v_owner_id THEN RAISE EXCEPTION 'Only the user who deleted the group can restore it'; END IF;

    UPDATE conversations 
    SET is_deleted = FALSE, deleted_at = NULL, deleted_by = NULL, purge_after = NULL,
        deletion_reason = NULL, restored_at = NOW(), restored_by = v_caller_id, realtime_epoch = realtime_epoch + 1, updated_at = NOW()
    WHERE id = p_conversation_id;

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'group_restored', 'actorId', v_caller_id)
    );
END;
$$;

-- 5. Transfer Ownership
CREATE OR REPLACE FUNCTION transfer_group_ownership(
    p_conversation_id UUID,
    p_new_owner_id UUID
) RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_caller_id UUID := auth.uid();
    v_role conversation_role;
    v_target_status membership_status;
BEGIN
    SELECT role INTO v_role FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = v_caller_id AND membership_status = 'active';

    IF v_role != 'owner' THEN RAISE EXCEPTION 'Only owner can transfer ownership'; END IF;

    SELECT membership_status INTO v_target_status FROM conversation_members 
    WHERE conversation_id = p_conversation_id AND user_id = p_new_owner_id;

    IF v_target_status != 'active' THEN RAISE EXCEPTION 'New owner must be an active member'; END IF;

    UPDATE conversation_members SET role = 'admin', updated_at = NOW() WHERE conversation_id = p_conversation_id AND user_id = v_caller_id;
    UPDATE conversation_members SET role = 'owner', updated_at = NOW() WHERE conversation_id = p_conversation_id AND user_id = p_new_owner_id;

    INSERT INTO group_audit_events (conversation_id, actor_id, target_user_id, action_type)
    VALUES (p_conversation_id, v_caller_id, p_new_owner_id, 'ownership_transferred');

    INSERT INTO messages (conversation_id, sender_id, client_message_id, message_type, metadata)
    VALUES (
        p_conversation_id, v_caller_id, gen_random_uuid()::text, 'system', 
        jsonb_build_object('eventVersion', 1, 'action', 'ownership_transferred', 'actorId', v_caller_id, 'targetUserId', p_new_owner_id)
    );
END;
$$;

-- Revoke and Grant
REVOKE EXECUTE ON FUNCTION create_group(TEXT, TEXT, UUID[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION create_group(TEXT, TEXT, UUID[]) TO authenticated;

REVOKE EXECUTE ON FUNCTION update_group_details(UUID, TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION update_group_details(UUID, TEXT, TEXT) TO authenticated;

REVOKE EXECUTE ON FUNCTION delete_group(UUID, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION delete_group(UUID, TEXT) TO authenticated;

REVOKE EXECUTE ON FUNCTION restore_group(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION restore_group(UUID) TO authenticated;

REVOKE EXECUTE ON FUNCTION transfer_group_ownership(UUID, UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION transfer_group_ownership(UUID, UUID) TO authenticated;
