-- Phase 10: Groups and Advanced Messaging

-- 1. Alter Conversations Table
ALTER TABLE conversations 
ADD COLUMN realtime_epoch INT DEFAULT 1,
ADD COLUMN deleted_at TIMESTAMPTZ,
ADD COLUMN deleted_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
ADD COLUMN purge_after TIMESTAMPTZ,
ADD COLUMN deletion_reason TEXT,
ADD COLUMN restored_at TIMESTAMPTZ,
ADD COLUMN restored_by UUID REFERENCES profiles(id) ON DELETE SET NULL;

-- 2. Modify Group Permissions (Recreate to match exact spec)
DROP TABLE IF EXISTS group_permissions CASCADE;

CREATE TABLE group_permissions (
    conversation_id UUID PRIMARY KEY REFERENCES conversations(id) ON DELETE CASCADE,
    members_can_send_messages BOOLEAN DEFAULT TRUE,
    members_can_send_media BOOLEAN DEFAULT TRUE,
    members_can_add_members BOOLEAN DEFAULT FALSE,
    members_can_edit_group_info BOOLEAN DEFAULT FALSE,
    members_can_create_invites BOOLEAN DEFAULT FALSE,
    join_approval_required BOOLEAN DEFAULT FALSE,
    moderators_can_remove_messages BOOLEAN DEFAULT TRUE,
    moderators_can_pin_messages BOOLEAN DEFAULT TRUE,
    moderators_can_approve_requests BOOLEAN DEFAULT TRUE,
    updated_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    version INT DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Modify Group Invite Links
ALTER TABLE group_invite_links
ADD COLUMN token_version INT DEFAULT 1,
ADD COLUMN revoked_at TIMESTAMPTZ;

-- 4. Message Mentions
CREATE TABLE message_mentions (
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    mentioned_user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (message_id, mentioned_user_id)
);
CREATE INDEX msg_mentions_user_idx ON message_mentions(mentioned_user_id);

-- 5. Conversation Pinned Messages
CREATE TABLE conversation_pinned_messages (
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    pinned_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    pinned_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (conversation_id, message_id)
);

-- 6. Message Edit History (Platform moderation only)
CREATE TABLE message_edit_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    editor_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    version INT NOT NULL,
    previous_text_content TEXT,
    previous_metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    purge_after TIMESTAMPTZ DEFAULT (NOW() + interval '7 days')
);
CREATE INDEX msg_edit_hist_msg_idx ON message_edit_history(message_id);

-- 7. Group Audit Events
CREATE TABLE group_audit_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    actor_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    target_user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    target_message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
    action_type TEXT NOT NULL,
    previous_state JSONB,
    new_state JSONB,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX grp_audit_conv_idx ON group_audit_events(conversation_id, created_at DESC);

-- 8. Message Forward Jobs
CREATE TYPE message_forward_status AS ENUM ('pending', 'copying', 'finalizing', 'completed', 'failed', 'cancelled');
CREATE TABLE message_forward_jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    requested_by UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    source_message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    destination_conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    client_message_id TEXT NOT NULL,
    status message_forward_status DEFAULT 'pending',
    attempt_count INT DEFAULT 0,
    failure_code TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    UNIQUE (requested_by, client_message_id)
);

-- 9. Add Full-Text Search to Messages
ALTER TABLE messages
ADD COLUMN text_search_vector tsvector GENERATED ALWAYS AS (to_tsvector('simple', coalesce(text_content, ''))) STORED;

CREATE INDEX messages_text_search_idx ON messages USING GIN (text_search_vector);
