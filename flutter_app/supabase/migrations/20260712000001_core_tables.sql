-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enum Types
CREATE TYPE connection_status AS ENUM ('pending', 'accepted', 'rejected', 'cancelled');
CREATE TYPE conversation_type AS ENUM ('direct', 'group');
CREATE TYPE conversation_role AS ENUM ('owner', 'admin', 'moderator', 'member');
CREATE TYPE membership_status AS ENUM ('active', 'pending', 'removed', 'left', 'banned');

-- 7.1 Profiles
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username TEXT UNIQUE,
    display_name TEXT,
    bio TEXT,
    avatar_path TEXT,
    phone_discovery_hash TEXT,
    email_visibility TEXT DEFAULT 'private',
    phone_visibility TEXT DEFAULT 'private',
    is_profile_complete BOOLEAN DEFAULT FALSE,
    is_suspended BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    suspension_reason TEXT,
    last_seen_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7.2 User Devices
CREATE TABLE user_devices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    device_identifier TEXT NOT NULL,
    platform TEXT,
    device_name TEXT,
    push_token TEXT,
    push_provider TEXT,
    app_version TEXT,
    encryption_public_key TEXT,
    last_active_at TIMESTAMPTZ DEFAULT NOW(),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (user_id, device_identifier)
);
CREATE INDEX user_devices_user_active_idx ON user_devices(user_id, is_active);

-- 7.3 Connections
CREATE TABLE connections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    requester_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    status connection_status DEFAULT 'pending',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    responded_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CHECK (requester_id != recipient_id),
    UNIQUE (requester_id, recipient_id)
);
CREATE INDEX connections_requester_idx ON connections(requester_id, status);
CREATE INDEX connections_recipient_idx ON connections(recipient_id, status);

-- 7.4 Blocks
CREATE TABLE blocked_users (
    blocker_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    blocked_user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (blocker_id, blocked_user_id),
    CHECK (blocker_id != blocked_user_id)
);

-- 7.5 Hypes
CREATE TABLE hypes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sender_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    seen_at TIMESTAMPTZ
);
