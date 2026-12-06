-- =============================================================================
-- Groups + Stories
--
-- GROUPS
--   The phase-10 group RPCs compared the caller's role with `!=` / `NOT IN`.
--   For a caller who is not a member the role is NULL, the comparison is NULL,
--   and the IF never fires, so any signed-in user could delete any group,
--   transfer its ownership, remove members, ban, change roles, revoke invites
--   or approve join requests. The RPCs the app uses are recreated here with
--   explicit checks; the ones it does not use yet are revoked.
--   Also:
--     * members can only add people they are connected to (no group spam),
--       never someone blocked either way;
--     * system messages ("X added Y") carry readable text and move the chat
--       to the top of the list;
--     * users can no longer send fake 'system' messages through send_message.
--
-- STORIES
--   * Any signed-in user could download any story file (the storage policy
--     only checked the bucket). Files are now readable only by people allowed
--     to see the story.
--   * Expired and deleted stories were still visible; blocked users were not
--     filtered.
--   * Direct writes are replaced by RPCs: create_story, get_story_feed,
--     mark_story_viewed, toggle_story_like, get_story_viewers, delete_story.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- 0. Shared helpers
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public._user_label(p_user_id UUID)
RETURNS TEXT
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
    SELECT COALESCE(
        (SELECT COALESCE(NULLIF(p.display_name, ''), p.username) FROM public.profiles p WHERE p.id = p_user_id),
        'Someone');
$$;

CREATE OR REPLACE FUNCTION public._is_blocked_pair(a UUID, b UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.blocked_users
        WHERE (blocker_id = a AND blocked_user_id = b) OR (blocker_id = b AND blocked_user_id = a));
$$;

CREATE OR REPLACE FUNCTION public._are_connected(a UUID, b UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.connections
        WHERE status = 'accepted'
          AND ((requester_id = a AND recipient_id = b) OR (requester_id = b AND recipient_id = a)));
$$;

CREATE OR REPLACE FUNCTION public._caller_is_active()
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
    SELECT EXISTS (SELECT 1 FROM public.profiles
                   WHERE id = auth.uid() AND is_suspended = FALSE AND is_deleted = FALSE);
$$;

-- The caller's role in a live group, or NULL (not a member / not a group / deleted).
CREATE OR REPLACE FUNCTION public._group_role(p_conversation_id UUID)
RETURNS public.conversation_role
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
    SELECT cm.role
    FROM public.conversation_members cm
    JOIN public.conversations c ON c.id = cm.conversation_id
    WHERE cm.conversation_id = p_conversation_id
      AND cm.user_id = auth.uid()
      AND cm.membership_status = 'active'
      AND c.conversation_type = 'group'
      AND c.is_deleted = FALSE;
$$;

-- Insert a readable system message and bump the conversation.
CREATE OR REPLACE FUNCTION public._post_group_event(
    p_conversation_id UUID,
    p_action TEXT,
    p_target_user_id UUID DEFAULT NULL,
    p_extra JSONB DEFAULT '{}'::jsonb
)
RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_actor UUID := auth.uid();
    v_a TEXT := public._user_label(v_actor);
    v_t TEXT := CASE WHEN p_target_user_id IS NULL THEN NULL ELSE public._user_label(p_target_user_id) END;
    v_text TEXT;
    v_msg_id UUID;
BEGIN
    v_text := CASE p_action
        WHEN 'group_created'          THEN v_a || ' created the group'
        WHEN 'group_details_changed'  THEN v_a || ' changed the group info'
        WHEN 'group_deleted'          THEN v_a || ' deleted the group'
        WHEN 'member_added'           THEN v_a || ' added ' || v_t
        WHEN 'member_removed'         THEN v_a || ' removed ' || v_t
        WHEN 'member_left'            THEN v_a || ' left'
        WHEN 'member_joined'          THEN v_a || ' joined using an invite link'
        WHEN 'role_changed'           THEN v_a || ' made ' || v_t || ' ' || COALESCE(p_extra->>'newRole', 'member')
        WHEN 'ownership_transferred'  THEN v_a || ' made ' || v_t || ' the owner'
        WHEN 'invite_link_created'    THEN v_a || ' created an invite link'
        WHEN 'invite_link_revoked'    THEN v_a || ' reset the invite link'
        ELSE v_a || ' updated the group'
    END;

    INSERT INTO public.messages (conversation_id, sender_id, client_message_id, message_type, text_content, metadata)
    VALUES (p_conversation_id, v_actor, gen_random_uuid()::text, 'system', v_text,
            jsonb_build_object('eventVersion', 1, 'action', p_action, 'actorId', v_actor, 'targetUserId', p_target_user_id) || COALESCE(p_extra, '{}'::jsonb))
    RETURNING id INTO v_msg_id;

    UPDATE public.conversations
    SET last_message_id = v_msg_id, last_activity_at = NOW(), updated_at = NOW()
    WHERE id = p_conversation_id;
END;
$$;

REVOKE ALL ON FUNCTION public._user_label(UUID) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public._is_blocked_pair(UUID, UUID) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public._are_connected(UUID, UUID) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public._caller_is_active() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public._group_role(UUID) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public._post_group_event(UUID, TEXT, UUID, JSONB) FROM PUBLIC, anon, authenticated;

-- ---------------------------------------------------------------------------
-- 1. Group lifecycle
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_group(
    p_title TEXT,
    p_description TEXT,
    p_selected_user_ids UUID[]
) RETURNS UUID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_title TEXT := btrim(COALESCE(p_title, ''));
    v_conversation_id UUID;
    v_target UUID;
    v_targets UUID[];
BEGIN
    IF v_uid IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Account inactive'; END IF;
    IF char_length(v_title) < 1 OR char_length(v_title) > 60 THEN RAISE EXCEPTION 'Group name must be 1-60 characters'; END IF;
    IF char_length(COALESCE(p_description, '')) > 300 THEN RAISE EXCEPTION 'Description is too long'; END IF;

    SELECT COALESCE(array_agg(DISTINCT u), '{}') INTO v_targets
    FROM unnest(COALESCE(p_selected_user_ids, '{}')) AS u WHERE u IS NOT NULL AND u <> v_uid;

    IF array_length(v_targets, 1) IS NULL THEN RAISE EXCEPTION 'Pick at least one person'; END IF;
    IF array_length(v_targets, 1) > 255 THEN RAISE EXCEPTION 'Too many members'; END IF;

    FOREACH v_target IN ARRAY v_targets LOOP
        IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = v_target AND is_suspended = FALSE AND is_deleted = FALSE) THEN
            RAISE EXCEPTION 'A selected person is not available';
        END IF;
        IF public._is_blocked_pair(v_uid, v_target) OR NOT public._are_connected(v_uid, v_target) THEN
            RAISE EXCEPTION 'You can only add your connections';
        END IF;
    END LOOP;

    INSERT INTO public.conversations (conversation_type, title, description, created_by)
    VALUES ('group', v_title, NULLIF(btrim(COALESCE(p_description, '')), ''), v_uid)
    RETURNING id INTO v_conversation_id;

    INSERT INTO public.conversation_members (conversation_id, user_id, role, membership_status, joined_at)
    VALUES (v_conversation_id, v_uid, 'owner', 'active', NOW());

    INSERT INTO public.conversation_members (conversation_id, user_id, role, membership_status, joined_at)
    SELECT v_conversation_id, t, 'member', 'active', NOW() FROM unnest(v_targets) AS t;

    INSERT INTO public.group_permissions (conversation_id) VALUES (v_conversation_id);

    PERFORM public._post_group_event(v_conversation_id, 'group_created');
    RETURN v_conversation_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.update_group_details(
    p_conversation_id UUID,
    p_title TEXT,
    p_description TEXT
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_role public.conversation_role := public._group_role(p_conversation_id);
    v_title TEXT := btrim(COALESCE(p_title, ''));
BEGIN
    IF v_role IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Not a member of this group'; END IF;
    IF v_role NOT IN ('owner', 'admin') AND NOT COALESCE(
        (SELECT members_can_edit_group_info FROM public.group_permissions WHERE conversation_id = p_conversation_id), FALSE) THEN
        RAISE EXCEPTION 'Only admins can edit the group info';
    END IF;
    IF char_length(v_title) < 1 OR char_length(v_title) > 60 THEN RAISE EXCEPTION 'Group name must be 1-60 characters'; END IF;
    IF char_length(COALESCE(p_description, '')) > 300 THEN RAISE EXCEPTION 'Description is too long'; END IF;

    UPDATE public.conversations
    SET title = v_title, description = NULLIF(btrim(COALESCE(p_description, '')), ''), updated_at = NOW()
    WHERE id = p_conversation_id;

    PERFORM public._post_group_event(p_conversation_id, 'group_details_changed');
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_group(
    p_conversation_id UUID,
    p_reason TEXT
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    IF public._group_role(p_conversation_id) IS DISTINCT FROM 'owner' THEN
        RAISE EXCEPTION 'Only the owner can delete the group';
    END IF;

    PERFORM public._post_group_event(p_conversation_id, 'group_deleted');

    UPDATE public.conversations
    SET is_deleted = TRUE, deleted_at = NOW(), deleted_by = auth.uid(), purge_after = NOW() + INTERVAL '30 days',
        deletion_reason = p_reason, realtime_epoch = realtime_epoch + 1, updated_at = NOW()
    WHERE id = p_conversation_id;

    UPDATE public.group_invite_links SET is_revoked = TRUE, revoked_at = NOW()
    WHERE conversation_id = p_conversation_id AND is_revoked = FALSE;
    UPDATE public.group_join_requests SET status = 'cancelled'
    WHERE conversation_id = p_conversation_id AND status = 'pending';
END;
$$;

CREATE OR REPLACE FUNCTION public.transfer_group_ownership(
    p_conversation_id UUID,
    p_new_owner_id UUID
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    IF public._group_role(p_conversation_id) IS DISTINCT FROM 'owner' THEN
        RAISE EXCEPTION 'Only the owner can transfer ownership';
    END IF;
    IF p_new_owner_id IS NULL OR p_new_owner_id = v_uid OR NOT EXISTS (
        SELECT 1 FROM public.conversation_members
        WHERE conversation_id = p_conversation_id AND user_id = p_new_owner_id AND membership_status = 'active') THEN
        RAISE EXCEPTION 'New owner must be an active member';
    END IF;

    UPDATE public.conversation_members SET role = 'admin', updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = v_uid;
    UPDATE public.conversation_members SET role = 'owner', updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = p_new_owner_id;

    INSERT INTO public.group_audit_events (conversation_id, actor_id, target_user_id, action_type)
    VALUES (p_conversation_id, v_uid, p_new_owner_id, 'ownership_transferred');

    PERFORM public._post_group_event(p_conversation_id, 'ownership_transferred', p_new_owner_id);
END;
$$;

-- ---------------------------------------------------------------------------
-- 2. Membership
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.add_group_member(
    p_conversation_id UUID,
    p_target_user_id UUID
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_role public.conversation_role := public._group_role(p_conversation_id);
    v_status public.membership_status;
BEGIN
    IF v_role IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Not a member of this group'; END IF;
    IF v_role NOT IN ('owner', 'admin') AND NOT COALESCE(
        (SELECT members_can_add_members FROM public.group_permissions WHERE conversation_id = p_conversation_id), FALSE) THEN
        RAISE EXCEPTION 'Only admins can add people';
    END IF;
    IF p_target_user_id IS NULL OR p_target_user_id = v_uid THEN RAISE EXCEPTION 'Invalid person'; END IF;
    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = p_target_user_id AND is_suspended = FALSE AND is_deleted = FALSE) THEN
        RAISE EXCEPTION 'This person is not available';
    END IF;
    IF public._is_blocked_pair(v_uid, p_target_user_id) OR NOT public._are_connected(v_uid, p_target_user_id) THEN
        RAISE EXCEPTION 'You can only add your connections';
    END IF;

    SELECT membership_status INTO v_status FROM public.conversation_members
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    IF v_status = 'banned' THEN RAISE EXCEPTION 'This person is banned from the group'; END IF;
    IF v_status = 'active' THEN RAISE EXCEPTION 'Already in the group'; END IF;

    INSERT INTO public.conversation_members (conversation_id, user_id, role, membership_status, joined_at)
    VALUES (p_conversation_id, p_target_user_id, 'member', 'active', NOW())
    ON CONFLICT (conversation_id, user_id) DO UPDATE
        SET membership_status = 'active', role = 'member', joined_at = NOW(), left_at = NULL,
            last_read_at = NULL, updated_at = NOW();

    PERFORM public._post_group_event(p_conversation_id, 'member_added', p_target_user_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.remove_group_member(
    p_conversation_id UUID,
    p_target_user_id UUID
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_role public.conversation_role := public._group_role(p_conversation_id);
    v_target_role public.conversation_role;
BEGIN
    IF v_role IS NULL OR v_role NOT IN ('owner', 'admin') THEN RAISE EXCEPTION 'Only admins can remove people'; END IF;
    IF p_target_user_id = auth.uid() THEN RAISE EXCEPTION 'Use leave group instead'; END IF;

    SELECT role INTO v_target_role FROM public.conversation_members
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id AND membership_status = 'active';

    IF v_target_role IS NULL THEN RAISE EXCEPTION 'This person is not in the group'; END IF;
    IF v_target_role = 'owner' THEN RAISE EXCEPTION 'The owner cannot be removed'; END IF;
    IF v_role = 'admin' AND v_target_role = 'admin' THEN RAISE EXCEPTION 'Admins cannot remove other admins'; END IF;

    PERFORM public._post_group_event(p_conversation_id, 'member_removed', p_target_user_id);

    UPDATE public.conversation_members SET membership_status = 'removed', role = 'member', left_at = NOW(), updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    UPDATE public.conversations SET realtime_epoch = realtime_epoch + 1, updated_at = NOW() WHERE id = p_conversation_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.leave_group(
    p_conversation_id UUID
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_role public.conversation_role := public._group_role(p_conversation_id);
BEGIN
    IF v_role IS NULL THEN RAISE EXCEPTION 'You are not in this group'; END IF;
    IF v_role = 'owner' THEN RAISE EXCEPTION 'Make someone else the owner, or delete the group, before leaving'; END IF;

    PERFORM public._post_group_event(p_conversation_id, 'member_left');

    UPDATE public.conversation_members SET membership_status = 'left', role = 'member', left_at = NOW(), updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = auth.uid();

    UPDATE public.conversations SET realtime_epoch = realtime_epoch + 1, updated_at = NOW() WHERE id = p_conversation_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.change_group_member_role(
    p_conversation_id UUID,
    p_target_user_id UUID,
    p_new_role public.conversation_role
) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_role public.conversation_role := public._group_role(p_conversation_id);
    v_target_role public.conversation_role;
BEGIN
    -- Only the owner manages roles in this version.
    IF v_role IS DISTINCT FROM 'owner' THEN RAISE EXCEPTION 'Only the owner can change roles'; END IF;
    IF p_new_role IS NULL OR p_new_role NOT IN ('admin', 'member') THEN RAISE EXCEPTION 'Role must be admin or member'; END IF;

    SELECT role INTO v_target_role FROM public.conversation_members
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id AND membership_status = 'active';

    IF v_target_role IS NULL THEN RAISE EXCEPTION 'This person is not in the group'; END IF;
    IF v_target_role = 'owner' THEN RAISE EXCEPTION 'Use transfer ownership instead'; END IF;
    IF v_target_role = p_new_role THEN RETURN; END IF;

    UPDATE public.conversation_members SET role = p_new_role, updated_at = NOW()
    WHERE conversation_id = p_conversation_id AND user_id = p_target_user_id;

    PERFORM public._post_group_event(p_conversation_id, 'role_changed', p_target_user_id,
        jsonb_build_object('newRole', CASE WHEN p_new_role = 'admin' THEN 'an admin' ELSE 'a member' END));
END;
$$;

-- ---------------------------------------------------------------------------
-- 3. Invite links (link-safe hex tokens; only one active link per group)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_group_invite_link(
    p_conversation_id UUID,
    p_expires_in_hours INT,
    p_maximum_uses INT,
    p_requires_approval BOOLEAN
) RETURNS TEXT
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_role public.conversation_role := public._group_role(p_conversation_id);
    v_raw TEXT;
BEGIN
    IF v_role IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Not a member of this group'; END IF;
    IF v_role NOT IN ('owner', 'admin') AND NOT COALESCE(
        (SELECT members_can_create_invites FROM public.group_permissions WHERE conversation_id = p_conversation_id), FALSE) THEN
        RAISE EXCEPTION 'Only admins can create invite links';
    END IF;
    IF COALESCE(p_requires_approval, FALSE) THEN RAISE EXCEPTION 'Approval links are not supported yet'; END IF;
    IF p_expires_in_hours IS NOT NULL AND (p_expires_in_hours < 1 OR p_expires_in_hours > 24 * 30) THEN
        RAISE EXCEPTION 'Expiry must be between 1 hour and 30 days';
    END IF;
    IF p_maximum_uses IS NOT NULL AND (p_maximum_uses < 1 OR p_maximum_uses > 1000) THEN
        RAISE EXCEPTION 'Maximum uses must be between 1 and 1000';
    END IF;

    -- A new link replaces the old one.
    UPDATE public.group_invite_links SET is_revoked = TRUE, revoked_at = NOW()
    WHERE conversation_id = p_conversation_id AND is_revoked = FALSE;

    v_raw := encode(extensions.gen_random_bytes(18), 'hex');

    INSERT INTO public.group_invite_links (conversation_id, created_by, token_hash, expires_at, maximum_uses, requires_approval)
    VALUES (p_conversation_id, v_uid, encode(extensions.digest(v_raw, 'sha256'), 'hex'),
            CASE WHEN p_expires_in_hours IS NULL THEN NULL ELSE NOW() + make_interval(hours => p_expires_in_hours) END,
            p_maximum_uses, FALSE);

    PERFORM public._post_group_event(p_conversation_id, 'invite_link_created');
    RETURN v_raw;
END;
$$;

-- Revoke every active link of a group (the app has no per-link UI).
CREATE OR REPLACE FUNCTION public.revoke_group_invite_links(p_conversation_id UUID)
RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_role public.conversation_role := public._group_role(p_conversation_id);
BEGIN
    IF v_role IS NULL OR v_role NOT IN ('owner', 'admin') THEN RAISE EXCEPTION 'Only admins can reset invite links'; END IF;
    UPDATE public.group_invite_links SET is_revoked = TRUE, revoked_at = NOW()
    WHERE conversation_id = p_conversation_id AND is_revoked = FALSE;
    IF FOUND THEN PERFORM public._post_group_event(p_conversation_id, 'invite_link_revoked'); END IF;
END;
$$;

-- What a link points to, so the app can show "Join <group>?" first.
CREATE OR REPLACE FUNCTION public.preview_group_invite(p_raw_token TEXT)
RETURNS TABLE (conversation_id UUID, title TEXT, avatar_path TEXT, member_count BIGINT, already_member BOOLEAN)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_link public.group_invite_links;
BEGIN
    IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Not authenticated'; END IF;
    SELECT * INTO v_link FROM public.group_invite_links
    WHERE token_hash = encode(extensions.digest(COALESCE(p_raw_token, ''), 'sha256'), 'hex');

    IF NOT FOUND OR v_link.is_revoked
       OR (v_link.expires_at IS NOT NULL AND v_link.expires_at < NOW())
       OR (v_link.maximum_uses IS NOT NULL AND v_link.current_uses >= v_link.maximum_uses) THEN
        RAISE EXCEPTION 'This invite link is not valid any more';
    END IF;

    RETURN QUERY
    SELECT c.id, c.title, c.avatar_path,
           (SELECT COUNT(*) FROM public.conversation_members m WHERE m.conversation_id = c.id AND m.membership_status = 'active'),
           EXISTS (SELECT 1 FROM public.conversation_members m WHERE m.conversation_id = c.id AND m.user_id = auth.uid() AND m.membership_status = 'active')
    FROM public.conversations c
    WHERE c.id = v_link.conversation_id AND c.is_deleted = FALSE AND c.conversation_type = 'group';

    IF NOT FOUND THEN RAISE EXCEPTION 'This invite link is not valid any more'; END IF;
END;
$$;

-- Returns the conversation id so the app can open the chat.
DROP FUNCTION IF EXISTS public.join_group_with_invite(TEXT);
CREATE FUNCTION public.join_group_with_invite(p_raw_token TEXT)
RETURNS UUID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_link public.group_invite_links;
    v_status public.membership_status;
BEGIN
    IF v_uid IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Account inactive'; END IF;

    SELECT * INTO v_link FROM public.group_invite_links
    WHERE token_hash = encode(extensions.digest(COALESCE(p_raw_token, ''), 'sha256'), 'hex')
    FOR UPDATE;

    IF NOT FOUND OR v_link.is_revoked
       OR (v_link.expires_at IS NOT NULL AND v_link.expires_at < NOW())
       OR (v_link.maximum_uses IS NOT NULL AND v_link.current_uses >= v_link.maximum_uses) THEN
        RAISE EXCEPTION 'This invite link is not valid any more';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.conversations
                   WHERE id = v_link.conversation_id AND is_deleted = FALSE AND conversation_type = 'group') THEN
        RAISE EXCEPTION 'This invite link is not valid any more';
    END IF;

    SELECT membership_status INTO v_status FROM public.conversation_members
    WHERE conversation_id = v_link.conversation_id AND user_id = v_uid;

    IF v_status = 'banned' THEN RAISE EXCEPTION 'You cannot join this group'; END IF;
    IF v_status = 'active' THEN RETURN v_link.conversation_id; END IF;

    UPDATE public.group_invite_links SET current_uses = current_uses + 1 WHERE id = v_link.id;

    INSERT INTO public.conversation_members (conversation_id, user_id, role, membership_status, joined_at)
    VALUES (v_link.conversation_id, v_uid, 'member', 'active', NOW())
    ON CONFLICT (conversation_id, user_id) DO UPDATE
        SET membership_status = 'active', role = 'member', joined_at = NOW(), left_at = NULL,
            last_read_at = NULL, updated_at = NOW();

    PERFORM public._post_group_event(v_link.conversation_id, 'member_joined');
    RETURN v_link.conversation_id;
END;
$$;

-- Group info for the info screen: details, my role, members, active link status.
CREATE OR REPLACE FUNCTION public.get_group_info(p_conversation_id UUID)
RETURNS JSONB
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_role public.conversation_role := public._group_role(p_conversation_id);
    v_result JSONB;
BEGIN
    IF v_role IS NULL THEN RAISE EXCEPTION 'Not a member of this group'; END IF;

    SELECT jsonb_build_object(
        'id', c.id,
        'title', c.title,
        'description', c.description,
        'avatar_path', c.avatar_path,
        'created_at', c.created_at,
        'my_role', v_role,
        'has_invite_link', EXISTS (
            SELECT 1 FROM public.group_invite_links l
            WHERE l.conversation_id = c.id AND l.is_revoked = FALSE
              AND (l.expires_at IS NULL OR l.expires_at > NOW())),
        'members', COALESCE((
            SELECT jsonb_agg(jsonb_build_object(
                'user_id', p.id,
                'username', p.username,
                'display_name', p.display_name,
                'avatar_path', p.avatar_path,
                'role', cm.role,
                'joined_at', cm.joined_at)
                ORDER BY CASE cm.role WHEN 'owner' THEN 0 WHEN 'admin' THEN 1 ELSE 2 END,
                         lower(COALESCE(NULLIF(p.display_name, ''), p.username)))
            FROM public.conversation_members cm
            JOIN public.profiles p ON p.id = cm.user_id
            WHERE cm.conversation_id = c.id AND cm.membership_status = 'active'), '[]'::jsonb)
    ) INTO v_result
    FROM public.conversations c
    WHERE c.id = p_conversation_id;

    RETURN v_result;
END;
$$;

-- Unused-by-the-app group RPCs with the same NULL-role flaw: switched off
-- until join requests / bans get a real implementation.
REVOKE EXECUTE ON FUNCTION public.ban_group_member(UUID, UUID) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.unban_group_member(UUID, UUID) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.resolve_group_join_request(UUID, BOOLEAN) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.submit_group_join_request(UUID) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.revoke_group_invite_link(UUID) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.restore_group(UUID) FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.create_group(TEXT, TEXT, UUID[]) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.update_group_details(UUID, TEXT, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.delete_group(UUID, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.transfer_group_ownership(UUID, UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.add_group_member(UUID, UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.remove_group_member(UUID, UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.leave_group(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.change_group_member_role(UUID, UUID, public.conversation_role) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.create_group_invite_link(UUID, INT, INT, BOOLEAN) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.revoke_group_invite_links(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.preview_group_invite(TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.join_group_with_invite(TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_group_info(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_group(TEXT, TEXT, UUID[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_group_details(UUID, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.delete_group(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.transfer_group_ownership(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.add_group_member(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.remove_group_member(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.leave_group(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.change_group_member_role(UUID, UUID, public.conversation_role) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_group_invite_link(UUID, INT, INT, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.revoke_group_invite_links(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.preview_group_invite(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.join_group_with_invite(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_group_info(UUID) TO authenticated;

-- ---------------------------------------------------------------------------
-- 4. No fake system messages from clients
-- ---------------------------------------------------------------------------
-- send_message is patched in place (its body is long) to refuse 'system'.
DO $$
DECLARE
    v_src TEXT;
BEGIN
    SELECT pg_get_functiondef('public.send_message(uuid, text, public.message_type, text, jsonb, uuid, uuid[], uuid[])'::regprocedure)
    INTO v_src;
    IF position('System messages cannot be sent' IN v_src) = 0 THEN
        v_src := replace(v_src,
            'IF v_uid IS NULL THEN RAISE EXCEPTION ''Not authenticated''; END IF;',
            'IF v_uid IS NULL THEN RAISE EXCEPTION ''Not authenticated''; END IF;
    IF p_message_type = ''system'' THEN RAISE EXCEPTION ''System messages cannot be sent''; END IF;');
        IF position('System messages cannot be sent' IN v_src) = 0 THEN
            RAISE EXCEPTION 'send_message patch point not found';
        END IF;
        EXECUTE v_src;
    END IF;
END;
$$;

-- ---------------------------------------------------------------------------
-- 5. Conversation list: group previews show who sent the last message.
--    Same signature as 000020.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_conversation_list()
RETURNS TABLE (
    id UUID,
    conversation_type public.conversation_type,
    display_name TEXT,
    avatar_path TEXT,
    last_message_id UUID,
    last_message_preview TEXT,
    last_activity_at TIMESTAMPTZ,
    unread_count BIGINT,
    is_muted BOOLEAN,
    is_archived BOOLEAN,
    is_pinned BOOLEAN,
    membership_status public.membership_status,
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
        CASE
            WHEN c.conversation_type = 'group' THEN c.title
            ELSE (
                SELECT COALESCE(NULLIF(p.display_name, ''), p.username)
                FROM public.conversation_members other_cm
                JOIN public.profiles p ON p.id = other_cm.user_id
                WHERE other_cm.conversation_id = c.id AND other_cm.user_id <> v_uid
                LIMIT 1
            )
        END,
        CASE
            WHEN c.conversation_type = 'group' THEN c.avatar_path
            ELSE (
                SELECT p.avatar_path
                FROM public.conversation_members other_cm
                JOIN public.profiles p ON p.id = other_cm.user_id
                WHERE other_cm.conversation_id = c.id AND other_cm.user_id <> v_uid
                LIMIT 1
            )
        END,
        c.last_message_id,
        (
            SELECT
                CASE
                    WHEN c.conversation_type = 'group' AND m.message_type <> 'system' AND m.deleted_for_everyone_at IS NULL
                        THEN (CASE WHEN m.sender_id = v_uid THEN 'You' ELSE public._user_label(m.sender_id) END) || ': '
                    ELSE ''
                END ||
                CASE
                    WHEN m.deleted_for_everyone_at IS NOT NULL THEN 'This message was deleted'
                    WHEN m.message_type = 'image' THEN COALESCE(NULLIF(m.text_content, ''), 'Photo')
                    WHEN m.message_type = 'video' THEN COALESCE(NULLIF(m.text_content, ''), 'Video')
                    WHEN m.message_type IN ('audio', 'voice_note') THEN 'Audio'
                    WHEN m.message_type = 'document' THEN COALESCE(NULLIF(m.text_content, ''), 'Document')
                    ELSE COALESCE(m.text_content, '')
                END
            FROM public.messages m
            WHERE m.id = c.last_message_id
        ),
        c.last_activity_at,
        (
            SELECT COUNT(*)
            FROM public.messages m
            WHERE m.conversation_id = c.id
              AND (cm.last_read_at IS NULL OR m.created_at > cm.last_read_at)
              AND m.sender_id <> v_uid
              AND m.message_type <> 'system'
              AND m.deleted_for_everyone_at IS NULL
              AND NOT EXISTS (
                  SELECT 1 FROM public.hidden_messages hm
                  WHERE hm.message_id = m.id AND hm.user_id = v_uid
              )
        ),
        cm.is_muted,
        cm.is_archived,
        cm.is_pinned,
        cm.membership_status,
        c.updated_at
    FROM public.conversations c
    JOIN public.conversation_members cm ON cm.conversation_id = c.id
    WHERE cm.user_id = v_uid
      AND cm.membership_status IN ('active', 'pending')
      AND c.is_deleted = FALSE
    ORDER BY cm.is_pinned DESC, c.last_activity_at DESC;
END;
$$;

-- Profiles of everyone in my conversations (sender names in group chats).
CREATE OR REPLACE FUNCTION public.get_conversation_members(p_conversation_id UUID)
RETURNS TABLE (user_id UUID, username TEXT, display_name TEXT, avatar_path TEXT, role public.conversation_role, membership_status public.membership_status)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.conversation_members me
                   WHERE me.conversation_id = p_conversation_id AND me.user_id = auth.uid() AND me.membership_status = 'active') THEN
        RAISE EXCEPTION 'Not a member of this conversation';
    END IF;
    RETURN QUERY
    SELECT p.id, p.username, p.display_name, p.avatar_path, cm.role, cm.membership_status
    FROM public.conversation_members cm
    JOIN public.profiles p ON p.id = cm.user_id
    WHERE cm.conversation_id = p_conversation_id;
END;
$$;
REVOKE ALL ON FUNCTION public.get_conversation_members(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_conversation_members(UUID) TO authenticated;

-- ---------------------------------------------------------------------------
-- 6. Stories: visibility
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.can_view_story(p_story_id UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.stories s
        JOIN public.profiles o ON o.id = s.owner_id
        WHERE s.id = p_story_id
          AND public._caller_is_active()
          AND (
                s.owner_id = auth.uid()
             OR (    s.deleted_at IS NULL
                 AND s.expires_at > NOW()
                 AND o.is_suspended = FALSE AND o.is_deleted = FALSE
                 AND NOT public._is_blocked_pair(s.owner_id, auth.uid())
                 AND public._are_connected(s.owner_id, auth.uid())
                 AND CASE s.privacy_type
                        WHEN 'connections' THEN TRUE
                        WHEN 'selected_connections' THEN EXISTS (
                            SELECT 1 FROM public.story_allowed_users a WHERE a.story_id = s.id AND a.user_id = auth.uid())
                        WHEN 'excluded_connections' THEN NOT EXISTS (
                            SELECT 1 FROM public.story_excluded_users e WHERE e.story_id = s.id AND e.user_id = auth.uid())
                        WHEN 'close_friends' THEN EXISTS (
                            SELECT 1 FROM public.close_friends f WHERE f.owner_id = s.owner_id AND f.friend_id = auth.uid())
                        ELSE FALSE
                     END)
          )
    );
$$;
REVOKE ALL ON FUNCTION public.can_view_story(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.can_view_story(UUID) TO authenticated;

DROP POLICY IF EXISTS "Users can view stories based on privacy settings" ON public.stories;
DROP POLICY IF EXISTS "Users can insert own stories" ON public.stories;
DROP POLICY IF EXISTS "Users can delete own stories" ON public.stories;
CREATE POLICY "Stories visible to their audience" ON public.stories
    FOR SELECT TO authenticated USING (public.can_view_story(id));

DROP POLICY IF EXISTS "Users can insert view for a story" ON public.story_views;
DROP POLICY IF EXISTS "Users can insert like for a story" ON public.story_likes;

-- All writes go through the RPCs below.
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.stories, public.story_views, public.story_likes,
    public.story_allowed_users, public.story_excluded_users, public.close_friends, public.muted_stories
    FROM authenticated;
REVOKE ALL ON public.stories, public.story_views, public.story_likes, public.story_allowed_users,
    public.story_excluded_users, public.close_friends, public.muted_stories FROM anon;

-- Story files: owner folder for upload; read only if the story is visible.
DROP POLICY IF EXISTS "Users can select stories" ON storage.objects;
DROP POLICY IF EXISTS "Story files readable by story audience" ON storage.objects;
CREATE POLICY "Story files readable by story audience" ON storage.objects
    FOR SELECT TO authenticated USING (
        bucket_id = 'stories' AND (
            (storage.foldername(name))[1] = auth.uid()::text
            OR EXISTS (SELECT 1 FROM public.stories s
                       WHERE s.media_path = storage.objects.name AND public.can_view_story(s.id))
        )
    );

UPDATE storage.buckets
SET file_size_limit = 10485760, allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/heic']
WHERE id = 'stories';

-- ---------------------------------------------------------------------------
-- 7. Stories: RPCs
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_story(
    p_story_type public.story_type,
    p_text_content TEXT,
    p_media_path TEXT,
    p_background_config TEXT
) RETURNS UUID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_text TEXT := NULLIF(btrim(COALESCE(p_text_content, '')), '');
    v_id UUID;
BEGIN
    IF v_uid IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Account inactive'; END IF;
    IF char_length(COALESCE(v_text, '')) > 500 THEN RAISE EXCEPTION 'Story text is too long'; END IF;
    IF p_background_config IS NOT NULL AND p_background_config !~ '^#[0-9A-Fa-f]{6}$' THEN
        RAISE EXCEPTION 'Invalid background';
    END IF;
    IF (SELECT COUNT(*) FROM public.stories
        WHERE owner_id = v_uid AND deleted_at IS NULL AND expires_at > NOW()) >= 30 THEN
        RAISE EXCEPTION 'You can have at most 30 active stories';
    END IF;

    IF p_story_type = 'text' THEN
        IF v_text IS NULL THEN RAISE EXCEPTION 'Write something for your story'; END IF;
        IF p_media_path IS NOT NULL THEN RAISE EXCEPTION 'Text stories have no media'; END IF;
    ELSIF p_story_type = 'image' THEN
        IF p_media_path IS NULL OR split_part(p_media_path, '/', 1) <> v_uid::text OR p_media_path LIKE '%..%' THEN
            RAISE EXCEPTION 'Invalid media path';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM storage.objects WHERE bucket_id = 'stories' AND name = p_media_path) THEN
            RAISE EXCEPTION 'Upload the photo first';
        END IF;
        IF EXISTS (SELECT 1 FROM public.stories WHERE media_path = p_media_path) THEN
            RAISE EXCEPTION 'This photo is already used by a story';
        END IF;
    ELSE
        RAISE EXCEPTION 'Video stories are not supported yet';
    END IF;

    INSERT INTO public.stories (owner_id, story_type, text_content, media_path, background_config, privacy_type, expires_at)
    VALUES (v_uid, p_story_type, v_text, p_media_path, p_background_config, 'connections', NOW() + INTERVAL '24 hours')
    RETURNING id INTO v_id;
    RETURN v_id;
END;
$$;

-- Active stories I can see (mine first), oldest first within each person.
CREATE OR REPLACE FUNCTION public.get_story_feed()
RETURNS TABLE (
    id UUID,
    owner_id UUID,
    owner_username TEXT,
    owner_display_name TEXT,
    owner_avatar_path TEXT,
    story_type public.story_type,
    text_content TEXT,
    media_path TEXT,
    background_config TEXT,
    created_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ,
    viewed_by_me BOOLEAN,
    liked_by_me BOOLEAN,
    view_count BIGINT,
    like_count BIGINT
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID := auth.uid();
BEGIN
    IF v_uid IS NULL OR NOT public._caller_is_active() THEN RAISE EXCEPTION 'Account inactive'; END IF;

    RETURN QUERY
    SELECT s.id, s.owner_id, o.username, o.display_name, o.avatar_path,
           s.story_type, s.text_content, s.media_path, s.background_config, s.created_at, s.expires_at,
           EXISTS (SELECT 1 FROM public.story_views v WHERE v.story_id = s.id AND v.viewer_id = v_uid),
           EXISTS (SELECT 1 FROM public.story_likes l WHERE l.story_id = s.id AND l.user_id = v_uid),
           CASE WHEN s.owner_id = v_uid THEN (SELECT COUNT(*) FROM public.story_views v WHERE v.story_id = s.id) ELSE NULL END,
           CASE WHEN s.owner_id = v_uid THEN (SELECT COUNT(*) FROM public.story_likes l WHERE l.story_id = s.id) ELSE NULL END
    FROM public.stories s
    JOIN public.profiles o ON o.id = s.owner_id
    WHERE s.deleted_at IS NULL
      AND s.expires_at > NOW()
      AND (s.owner_id = v_uid OR (
              public.can_view_story(s.id)
          AND NOT EXISTS (SELECT 1 FROM public.muted_stories ms WHERE ms.user_id = v_uid AND ms.muted_user_id = s.owner_id)))
    ORDER BY (s.owner_id = v_uid) DESC, s.owner_id, s.created_at;
END;
$$;

CREATE OR REPLACE FUNCTION public.mark_story_viewed(p_story_id UUID)
RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    IF NOT public.can_view_story(p_story_id) THEN RAISE EXCEPTION 'Story not available'; END IF;
    IF EXISTS (SELECT 1 FROM public.stories WHERE id = p_story_id AND owner_id = auth.uid()) THEN RETURN; END IF;
    INSERT INTO public.story_views (story_id, viewer_id) VALUES (p_story_id, auth.uid())
    ON CONFLICT DO NOTHING;
END;
$$;

-- Returns the new liked state.
CREATE OR REPLACE FUNCTION public.toggle_story_like(p_story_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    IF NOT public.can_view_story(p_story_id) THEN RAISE EXCEPTION 'Story not available'; END IF;
    IF EXISTS (SELECT 1 FROM public.stories WHERE id = p_story_id AND owner_id = auth.uid()) THEN
        RAISE EXCEPTION 'You cannot like your own story';
    END IF;
    DELETE FROM public.story_likes WHERE story_id = p_story_id AND user_id = auth.uid();
    IF FOUND THEN RETURN FALSE; END IF;
    INSERT INTO public.story_likes (story_id, user_id) VALUES (p_story_id, auth.uid());
    -- Liking implies having seen it.
    INSERT INTO public.story_views (story_id, viewer_id) VALUES (p_story_id, auth.uid()) ON CONFLICT DO NOTHING;
    RETURN TRUE;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_story_viewers(p_story_id UUID)
RETURNS TABLE (user_id UUID, username TEXT, display_name TEXT, avatar_path TEXT, viewed_at TIMESTAMPTZ, liked BOOLEAN)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.stories WHERE id = p_story_id AND owner_id = auth.uid()) THEN
        RAISE EXCEPTION 'Only the owner can see viewers';
    END IF;
    RETURN QUERY
    SELECT p.id, p.username, p.display_name, p.avatar_path, v.viewed_at,
           EXISTS (SELECT 1 FROM public.story_likes l WHERE l.story_id = v.story_id AND l.user_id = v.viewer_id)
    FROM public.story_views v
    JOIN public.profiles p ON p.id = v.viewer_id
    WHERE v.story_id = p_story_id
    ORDER BY v.viewed_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_story(p_story_id UUID)
RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
    UPDATE public.stories SET deleted_at = NOW()
    WHERE id = p_story_id AND owner_id = auth.uid() AND deleted_at IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'Story not found'; END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.create_story(public.story_type, TEXT, TEXT, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_story_feed() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.mark_story_viewed(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.toggle_story_like(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_story_viewers(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.delete_story(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_story(public.story_type, TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_story_feed() TO authenticated;
GRANT EXECUTE ON FUNCTION public.mark_story_viewed(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.toggle_story_like(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_story_viewers(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.delete_story(UUID) TO authenticated;

-- Live updates for the Stories tab (RLS filters per subscriber).
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                   WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'stories') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.stories;
    END IF;
END;
$$;
