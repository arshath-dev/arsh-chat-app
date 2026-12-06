-- Seed data for development
-- Requires some users to exist in auth.users first, but since auth.users is managed by Supabase Auth,
-- we'll just insert directly into profiles for local development UI testing.
-- Note: In a real environment, these need corresponding auth.users entries if logging in is required.
-- For local UI tests where we might mock auth, these profiles will suffice.

INSERT INTO public.profiles (id, username, display_name, is_profile_complete)
VALUES
    ('00000000-0000-0000-0000-000000000001', 'arshath', 'Arshath Dev', true),
    ('00000000-0000-0000-0000-000000000002', 'testuser1', 'Test User 1', true),
    ('00000000-0000-0000-0000-000000000003', 'testuser2', 'Test User 2', true)
ON CONFLICT (id) DO NOTHING;

-- Establish some connections
INSERT INTO public.connections (requester_id, recipient_id, status)
VALUES
    ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000002', 'accepted'),
    ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000003', 'pending')
ON CONFLICT DO NOTHING;
