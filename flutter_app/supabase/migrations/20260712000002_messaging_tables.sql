-- 7.6 Conversations
CREATE TABLE conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_type conversation_type NOT NULL,
    title TEXT,
    description TEXT,
    avatar_path TEXT,
    created_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    last_message_id UUID, -- Reference added later via ALTER TABLE or kept as UUID without FK to avoid circular dependencies
    last_activity_at TIMESTAMPTZ DEFAULT NOW(),
    members_can_message BOOLEAN DEFAULT TRUE,
    join_approval_required BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.7 Conversation Members
CREATE TABLE conversation_members (
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    role conversation_role DEFAULT 'member',
    membership_status membership_status DEFAULT 'pending',
    joined_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ,
    last_delivered_message_id UUID,
    last_read_message_id UUID,
    last_read_at TIMESTAMPTZ,
    is_muted BOOLEAN DEFAULT FALSE,
    muted_until TIMESTAMPTZ,
    is_archived BOOLEAN DEFAULT FALSE,
    is_pinned BOOLEAN DEFAULT FALSE,
    notification_level TEXT DEFAULT 'all',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (conversation_id, user_id)
);
CREATE INDEX conv_members_user_status_idx ON conversation_members(user_id, membership_status);
CREATE INDEX conv_members_conv_status_idx ON conversation_members(conversation_id, membership_status);

-- 7.8 Group Permissions
CREATE TABLE group_permissions (
    conversation_id UUID PRIMARY KEY REFERENCES conversations(id) ON DELETE CASCADE,
    who_can_send_messages conversation_role DEFAULT 'member',
    who_can_add_members conversation_role DEFAULT 'admin',
    who_can_remove_members conversation_role DEFAULT 'admin',
    who_can_edit_info conversation_role DEFAULT 'admin',
    who_can_approve_join conversation_role DEFAULT 'admin',
    who_can_create_invite conversation_role DEFAULT 'admin',
    who_can_pin_messages conversation_role DEFAULT 'admin',
    who_can_send_media conversation_role DEFAULT 'member'
);

-- 7.9 Group Invite Links
CREATE TABLE group_invite_links (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    created_by UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ,
    maximum_uses INT,
    current_uses INT DEFAULT 0,
    requires_approval BOOLEAN DEFAULT FALSE,
    is_revoked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.10 Group Join Requests
CREATE TYPE join_request_status AS ENUM ('pending', 'approved', 'rejected', 'cancelled');
CREATE TABLE group_join_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    invite_link_id UUID REFERENCES group_invite_links(id) ON DELETE SET NULL,
    status join_request_status DEFAULT 'pending',
    reviewed_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    reviewed_at TIMESTAMPTZ,
    UNIQUE (conversation_id, user_id)
);
CREATE INDEX group_join_req_idx ON group_join_requests(conversation_id, status);

-- 7.11 Messages
CREATE TYPE message_type AS ENUM ('text', 'image', 'video', 'audio', 'voice_note', 'document', 'location', 'contact', 'system', 'story_reply');
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    client_message_id TEXT NOT NULL,
    message_type message_type NOT NULL,
    text_content TEXT,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    reply_to_message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
    forwarded_from_message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
    story_id UUID, -- References stories(id)
    created_at TIMESTAMPTZ DEFAULT NOW(),
    edited_at TIMESTAMPTZ,
    deleted_for_everyone_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (sender_id, client_message_id)
);
CREATE INDEX messages_conv_created_id_idx ON messages(conversation_id, created_at DESC, id DESC);

-- 7.12 Message Receipts
CREATE TYPE receipt_status AS ENUM ('pending', 'uploading', 'sent', 'delivered', 'read', 'failed');
CREATE TABLE message_receipts (
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    delivered_at TIMESTAMPTZ,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);
CREATE INDEX msg_receipts_user_read_idx ON message_receipts(user_id, read_at);

-- 7.13 Message Reactions
CREATE TABLE message_reactions (
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    reaction TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);
CREATE INDEX msg_reactions_msg_idx ON message_reactions(message_id);

-- 7.14 Hidden Messages
CREATE TABLE hidden_messages (
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    hidden_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);

-- 7.15 Starred Messages
CREATE TABLE starred_messages (
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);

-- 7.16 Attachments
CREATE TABLE message_attachments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id UUID NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    uploader_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    storage_path TEXT NOT NULL,
    mime_type TEXT,
    original_filename TEXT,
    file_size BIGINT,
    width INT,
    height INT,
    duration_ms INT,
    thumbnail_path TEXT,
    upload_status TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);
