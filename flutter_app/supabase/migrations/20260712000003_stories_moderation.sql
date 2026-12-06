-- 7.17 Stories
CREATE TYPE story_type AS ENUM ('text', 'image', 'video');
CREATE TYPE privacy_type AS ENUM ('connections', 'selected_connections', 'excluded_connections', 'close_friends');
CREATE TABLE stories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    owner_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    story_type story_type NOT NULL,
    text_content TEXT,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    media_path TEXT,
    thumbnail_path TEXT,
    background_config TEXT,
    privacy_type privacy_type DEFAULT 'connections',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL,
    deleted_at TIMESTAMPTZ,
    archived_at TIMESTAMPTZ
);
CREATE INDEX stories_owner_expires_idx ON stories(owner_id, expires_at);

-- 7.18 Story Audience
CREATE TABLE story_allowed_users (
    story_id UUID NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    PRIMARY KEY (story_id, user_id)
);
CREATE TABLE story_excluded_users (
    story_id UUID NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    PRIMARY KEY (story_id, user_id)
);
CREATE TABLE close_friends (
    owner_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    friend_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (owner_id, friend_id)
);

-- 7.19 Story Views
CREATE TABLE story_views (
    story_id UUID NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
    viewer_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    viewed_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (story_id, viewer_id)
);
CREATE INDEX story_views_story_viewer_idx ON story_views(story_id, viewer_id);

-- 7.20 Story Likes
CREATE TABLE story_likes (
    story_id UUID NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (story_id, user_id)
);

-- 7.21 Story Mutes
CREATE TABLE muted_stories (
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    muted_user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (user_id, muted_user_id)
);

-- 7.22 Reports
CREATE TYPE report_status AS ENUM ('submitted', 'under_review', 'action_taken', 'dismissed', 'resolved');
CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reporter_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    reported_user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES conversations(id) ON DELETE SET NULL,
    message_id UUID REFERENCES messages(id) ON DELETE SET NULL,
    story_id UUID REFERENCES stories(id) ON DELETE SET NULL,
    report_type TEXT NOT NULL,
    description TEXT,
    status report_status DEFAULT 'submitted',
    priority INT DEFAULT 0,
    assigned_admin_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    reviewed_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ
);
CREATE INDEX reports_status_priority_created_idx ON reports(status, priority, created_at);

-- 7.23 Report Evidence
CREATE TABLE report_evidence (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_id UUID NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
    evidence_type TEXT NOT NULL,
    text_content TEXT,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    storage_path TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.24 Moderation Actions
CREATE TABLE moderation_actions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    admin_id UUID NOT NULL REFERENCES profiles(id) ON DELETE SET NULL,
    target_user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    report_id UUID REFERENCES reports(id) ON DELETE SET NULL,
    action_type TEXT NOT NULL,
    reason TEXT,
    expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.25 Audit Logs
CREATE TABLE admin_audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    admin_id UUID NOT NULL REFERENCES profiles(id) ON DELETE SET NULL,
    action TEXT NOT NULL,
    target_type TEXT,
    target_id UUID,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.26 Notification Preferences
CREATE TABLE notification_preferences (
    user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    direct_messages BOOLEAN DEFAULT TRUE,
    group_messages BOOLEAN DEFAULT TRUE,
    mentions BOOLEAN DEFAULT TRUE,
    reactions BOOLEAN DEFAULT TRUE,
    connection_requests BOOLEAN DEFAULT TRUE,
    connection_acceptances BOOLEAN DEFAULT TRUE,
    hypes BOOLEAN DEFAULT TRUE,
    story_likes BOOLEAN DEFAULT TRUE,
    story_replies BOOLEAN DEFAULT TRUE,
    group_invites BOOLEAN DEFAULT TRUE,
    security_alerts BOOLEAN DEFAULT TRUE,
    marketing BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.27 Notification Jobs
CREATE TABLE notification_jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recipient_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    notification_type TEXT NOT NULL,
    entity_type TEXT,
    entity_id UUID,
    payload JSONB,
    status TEXT DEFAULT 'pending',
    attempt_count INT DEFAULT 0,
    next_attempt_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    processed_at TIMESTAMPTZ
);
CREATE INDEX notif_jobs_status_next_idx ON notification_jobs(status, next_attempt_at);
