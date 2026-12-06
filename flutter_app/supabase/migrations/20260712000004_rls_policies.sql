-- Enable RLS for all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_devices ENABLE ROW LEVEL SECURITY;
ALTER TABLE connections ENABLE ROW LEVEL SECURITY;
ALTER TABLE blocked_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE hypes ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversation_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_invite_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_join_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE hidden_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE starred_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE stories ENABLE ROW LEVEL SECURITY;
ALTER TABLE story_allowed_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE story_excluded_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE close_friends ENABLE ROW LEVEL SECURITY;
ALTER TABLE story_views ENABLE ROW LEVEL SECURITY;
ALTER TABLE story_likes ENABLE ROW LEVEL SECURITY;
ALTER TABLE muted_stories ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE report_evidence ENABLE ROW LEVEL SECURITY;
ALTER TABLE moderation_actions ENABLE ROW LEVEL SECURITY;
ALTER TABLE admin_audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_jobs ENABLE ROW LEVEL SECURITY;

-- Helper functions for RLS (Security Definer to prevent recursion and improve performance)
CREATE OR REPLACE FUNCTION public.is_active_account()
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1 FROM profiles
        WHERE id = auth.uid()
          AND is_suspended = false
          AND is_deleted = false
    );
$$;

CREATE OR REPLACE FUNCTION public.is_member_of(conv_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1 FROM conversation_members
        WHERE conversation_id = conv_id
        AND user_id = auth.uid()
        AND membership_status = 'active'
    );
$$;

CREATE OR REPLACE FUNCTION public.is_connected_to(target_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1 FROM connections
        WHERE (requester_id = auth.uid() AND recipient_id = target_id AND status = 'accepted')
           OR (requester_id = target_id AND recipient_id = auth.uid() AND status = 'accepted')
    );
$$;

CREATE OR REPLACE FUNCTION public.is_not_blocked(target_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT NOT EXISTS (
        SELECT 1 FROM blocked_users
        WHERE (blocker_id = auth.uid() AND blocked_user_id = target_id)
           OR (blocker_id = target_id AND blocked_user_id = auth.uid())
    );
$$;

-- RLS Policies

-- Profiles
CREATE POLICY "Public profiles are viewable by everyone" ON profiles
    FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile" ON profiles
    FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id AND is_active_account());

-- User Devices
CREATE POLICY "Users can view own devices" ON user_devices
    FOR SELECT USING (auth.uid() = user_id AND is_active_account());
CREATE POLICY "Users can insert own devices" ON user_devices
    FOR INSERT WITH CHECK (auth.uid() = user_id AND is_active_account());
CREATE POLICY "Users can update own devices" ON user_devices
    FOR UPDATE USING (auth.uid() = user_id AND is_active_account());
CREATE POLICY "Users can delete own devices" ON user_devices
    FOR DELETE USING (auth.uid() = user_id AND is_active_account());

-- Connections
CREATE POLICY "Users can view own connections" ON connections
    FOR SELECT USING ((auth.uid() = requester_id OR auth.uid() = recipient_id) AND is_active_account());
CREATE POLICY "Users can insert connections as requester" ON connections
    FOR INSERT WITH CHECK (auth.uid() = requester_id AND is_not_blocked(recipient_id) AND is_active_account());
CREATE POLICY "Users can update own connections" ON connections
    FOR UPDATE USING ((auth.uid() = requester_id OR auth.uid() = recipient_id) AND is_active_account());

-- Blocked Users
CREATE POLICY "Users can view blocks involving them" ON blocked_users
    FOR SELECT USING ((auth.uid() = blocker_id OR auth.uid() = blocked_user_id) AND is_active_account());
CREATE POLICY "Users can block others" ON blocked_users
    FOR INSERT WITH CHECK (auth.uid() = blocker_id AND is_active_account());
CREATE POLICY "Users can unblock others" ON blocked_users
    FOR DELETE USING (auth.uid() = blocker_id AND is_active_account());

-- Hypes
CREATE POLICY "Users can view received and sent hypes" ON hypes
    FOR SELECT USING ((auth.uid() = sender_id OR auth.uid() = recipient_id) AND is_active_account());
CREATE POLICY "Users can send hypes" ON hypes
    FOR INSERT WITH CHECK (auth.uid() = sender_id AND is_not_blocked(recipient_id) AND is_active_account());
CREATE POLICY "Users can update received hypes (mark seen)" ON hypes
    FOR UPDATE USING (auth.uid() = recipient_id AND is_active_account());

-- Conversations
CREATE POLICY "Users can view conversations they are part of" ON conversations
    FOR SELECT USING (is_member_of(id) AND is_active_account());
CREATE POLICY "Users can insert conversations" ON conversations
    FOR INSERT WITH CHECK (auth.uid() = created_by AND is_active_account());
CREATE POLICY "Users can update conversations they are part of" ON conversations
    FOR UPDATE USING (is_member_of(id) AND is_active_account());

-- Conversation Members
CREATE POLICY "Users can view members of their conversations" ON conversation_members
    FOR SELECT USING ((is_member_of(conversation_id) OR user_id = auth.uid()) AND is_active_account());
CREATE POLICY "Users can join conversations" ON conversation_members
    FOR INSERT WITH CHECK (user_id = auth.uid() AND is_active_account());
CREATE POLICY "Users can update own membership status" ON conversation_members
    FOR UPDATE USING ((user_id = auth.uid() OR is_member_of(conversation_id)) AND is_active_account());

-- Group Permissions
CREATE POLICY "Users can view permissions of their groups" ON group_permissions
    FOR SELECT USING (is_member_of(conversation_id) AND is_active_account());
CREATE POLICY "Group creators can insert permissions" ON group_permissions
    FOR INSERT WITH CHECK (is_member_of(conversation_id) AND is_active_account());
CREATE POLICY "Group admins can update permissions" ON group_permissions
    FOR UPDATE USING (is_member_of(conversation_id) AND is_active_account());

-- Group Invite Links
CREATE POLICY "Users can view invites of their groups" ON group_invite_links
    FOR SELECT USING (is_member_of(conversation_id) AND is_active_account());
CREATE POLICY "Admins can create invites" ON group_invite_links
    FOR INSERT WITH CHECK (is_member_of(conversation_id) AND auth.uid() = created_by AND is_active_account());

-- Group Join Requests
CREATE POLICY "Users can view join requests for their groups" ON group_join_requests
    FOR SELECT USING ((is_member_of(conversation_id) OR user_id = auth.uid()) AND is_active_account());
CREATE POLICY "Users can request to join" ON group_join_requests
    FOR INSERT WITH CHECK (user_id = auth.uid() AND is_active_account());
CREATE POLICY "Admins can update join requests" ON group_join_requests
    FOR UPDATE USING ((is_member_of(conversation_id) OR user_id = auth.uid()) AND is_active_account());

-- Messages
CREATE POLICY "Users can view messages in their conversations" ON messages
    FOR SELECT USING (is_member_of(conversation_id) AND is_active_account());
CREATE POLICY "Users can send messages to their conversations" ON messages
    FOR INSERT WITH CHECK (auth.uid() = sender_id AND is_member_of(conversation_id) AND is_active_account());
CREATE POLICY "Users can edit own messages" ON messages
    FOR UPDATE USING (auth.uid() = sender_id AND is_active_account() AND deleted_for_everyone_at IS NULL);

-- Message Receipts
CREATE POLICY "Users can view receipts for their conversations" ON message_receipts
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM messages m WHERE m.id = message_id AND is_member_of(m.conversation_id))
        AND is_active_account()
    );
CREATE POLICY "Users can insert own receipts" ON message_receipts
    FOR INSERT WITH CHECK (auth.uid() = user_id AND is_active_account());
CREATE POLICY "Users can update own receipts" ON message_receipts
    FOR UPDATE USING (auth.uid() = user_id AND is_active_account());

-- Message Reactions
CREATE POLICY "Users can view reactions in their conversations" ON message_reactions
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM messages m WHERE m.id = message_id AND is_member_of(m.conversation_id))
        AND is_active_account()
    );
CREATE POLICY "Users can add reactions" ON message_reactions
    FOR INSERT WITH CHECK (auth.uid() = user_id AND is_active_account() AND EXISTS (SELECT 1 FROM messages m WHERE m.id = message_id AND m.deleted_for_everyone_at IS NULL));
CREATE POLICY "Users can delete own reactions" ON message_reactions
    FOR DELETE USING (auth.uid() = user_id AND is_active_account());

-- Attachments
CREATE POLICY "Users can view attachments in their conversations" ON message_attachments
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM messages m WHERE m.id = message_id AND is_member_of(m.conversation_id))
        AND is_active_account()
    );
CREATE POLICY "Users can upload attachments" ON message_attachments
    FOR INSERT WITH CHECK (auth.uid() = uploader_id AND is_active_account());

-- Notification Preferences
CREATE POLICY "Users can view own notification prefs" ON notification_preferences
    FOR SELECT USING (auth.uid() = user_id AND is_active_account());
CREATE POLICY "Users can update own notification prefs" ON notification_preferences
    FOR UPDATE USING (auth.uid() = user_id AND is_active_account());
CREATE POLICY "Users can insert own notification prefs" ON notification_preferences
    FOR INSERT WITH CHECK (auth.uid() = user_id AND is_active_account());
