-- RPC Functions for trusted operations (Security Definer)

-- Search Users by Username or Display Name (Returns limited info to prevent data scraping)
CREATE OR REPLACE FUNCTION search_users(search_query TEXT, limit_count INT DEFAULT 20)
RETURNS TABLE (
    id UUID,
    username TEXT,
    display_name TEXT,
    avatar_path TEXT
)
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT id, username, display_name, avatar_path
    FROM profiles
    WHERE is_suspended = FALSE
      AND is_deleted = FALSE
      AND (username ILIKE search_query || '%' OR display_name ILIKE search_query || '%')
      AND NOT is_not_blocked(id) -- Filter out blocked users (is_not_blocked handles both directions)
    LIMIT limit_count;
$$;

-- Accept a connection request
CREATE OR REPLACE FUNCTION accept_connection(request_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    UPDATE connections
    SET status = 'accepted', responded_at = NOW()
    WHERE id = request_id
      AND recipient_id = auth.uid()
      AND status = 'pending';
    
    RETURN FOUND;
END;
$$;

-- Mark messages as read in a conversation
CREATE OR REPLACE FUNCTION mark_messages_read(conv_id UUID, last_msg_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    -- Verify membership
    IF NOT is_member_of(conv_id) THEN
        RETURN FALSE;
    END IF;

    -- Update member's last read pointer
    UPDATE conversation_members
    SET last_read_message_id = last_msg_id, last_read_at = NOW()
    WHERE conversation_id = conv_id AND user_id = auth.uid();

    RETURN TRUE;
END;
$$;

-- Handle New User Signup (Triggered by Supabase Auth)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, username, display_name, avatar_path)
  VALUES (
    new.id,
    new.raw_user_meta_data->>'username',
    new.raw_user_meta_data->>'display_name',
    new.raw_user_meta_data->>'avatar_url'
  );
  
  -- Create default notification preferences
  INSERT INTO public.notification_preferences (user_id)
  VALUES (new.id);

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger for auth.users
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- Delete for everyone RPC
CREATE OR REPLACE FUNCTION public.delete_message_for_everyone(msg_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$$
DECLARE
    v_uid UUID := auth.uid();
    v_msg public.messages%ROWTYPE;
    v_is_active BOOLEAN;
    v_time_limit INTERVAL := '1 hour'::INTERVAL;
BEGIN
    -- 1, 2. Obtain caller and reject anonymous
    IF v_uid IS NULL THEN
        RETURN '{"error": "Unauthorized", "code": "UNAUTHORIZED"}'::jsonb;
    END IF;

    -- 4. Confirm account is active
    SELECT is_suspended = FALSE AND is_deleted = FALSE INTO v_is_active
    FROM public.profiles WHERE id = v_uid;
    
    IF NOT COALESCE(v_is_active, FALSE) THEN
        RETURN '{"error": "Account inactive or suspended", "code": "ACCOUNT_INACTIVE"}'::jsonb;
    END IF;

    -- Fetch message
    SELECT * INTO v_msg FROM public.messages WHERE id = msg_id;
    IF NOT FOUND THEN
        RETURN '{"error": "Message not found", "code": "NOT_FOUND"}'::jsonb;
    END IF;

    -- 13. Idempotent return if already deleted
    IF v_msg.deleted_for_everyone_at IS NOT NULL THEN
        RETURN '{"success": true, "already_deleted": true}'::jsonb;
    END IF;

    -- 3. Confirm caller is the original sender
    IF v_msg.sender_id != v_uid THEN
        RETURN '{"error": "Permission denied", "code": "PERMISSION_DENIED"}'::jsonb;
    END IF;

    -- 5. Reject system messages
    IF v_msg.message_type = 'system' THEN
        RETURN '{"error": "Cannot delete system messages", "code": "SYSTEM_MESSAGE"}'::jsonb;
    END IF;

    -- 6. Apply time limit (e.g. 1 hour)
    IF (now() - v_msg.created_at) > v_time_limit THEN
        RETURN '{"error": "Time limit exceeded", "code": "TIME_LIMIT_EXCEEDED"}'::jsonb;
    END IF;

    -- 7, 8, 9. Update the message
    UPDATE public.messages
    SET text_content = NULL,
        metadata = '{"deleted": true, "deletionVersion": 1}'::jsonb,
        deleted_for_everyone_at = now(),
        updated_at = now()
    WHERE id = msg_id;

    -- 10, 12. Mark attachments for deletion (Cleanup worker will handle storage based on deleted_at)
    UPDATE public.message_attachments
    SET deleted_at = now()
    WHERE message_id = msg_id AND deleted_at IS NULL;

    -- 11. Edits and reactions should be prevented via RLS or application logic by checking deleted_for_everyone_at
    -- (No specific DB changes needed here for preventing edits, since the client and update RPC/RLS can enforce it)

    RETURN '{"success": true}'::jsonb;
END;
$$$;

-- Revoke permissions and grant only to authenticated users
REVOKE EXECUTE ON FUNCTION public.delete_message_for_everyone(UUID) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.delete_message_for_everyone(UUID) FROM anon;
GRANT EXECUTE ON FUNCTION public.delete_message_for_everyone(UUID) TO authenticated;
