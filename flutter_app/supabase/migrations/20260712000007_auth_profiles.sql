-- 1. Profile Schema Updates
ALTER TABLE profiles 
ADD COLUMN profile_completed_at TIMESTAMPTZ,
ADD COLUMN phone_number TEXT;

-- We can drop is_profile_complete, but to be safe and avoid breaking existing views right away, 
-- we will just ignore it in our application logic and rely on profile_completed_at.
-- Actually, the user explicitly asked to replace or protect it. Let's just drop it.
ALTER TABLE profiles DROP COLUMN is_profile_complete;

-- 2. Username Uniqueness and Constraints
-- Drop the existing UNIQUE constraint on username if it exists (it was created implicitly via UNIQUE keyword)
ALTER TABLE profiles DROP CONSTRAINT IF EXISTS profiles_username_key;

-- Create case-insensitive unique index
CREATE UNIQUE INDEX profiles_username_lower_unique ON public.profiles (lower(username));

-- Add regex check for valid usernames (3-20 chars, lowercase, numbers, underscores, starts with letter/number, no spaces)
ALTER TABLE public.profiles
ADD CONSTRAINT username_format_check
CHECK (username ~ '^[a-z0-9][a-z0-9_]{2,19}$');

-- 3. Auth Trigger for New Users
-- This trigger automatically creates a minimal profile row when a user signs up via Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (id, phone_number, created_at, updated_at)
  VALUES (
    new.id, 
    new.phone, -- Supabase auth.users stores phone in new.phone for Phone Auth
    now(), 
    now()
  );
  RETURN new;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 4. Complete Profile RPC
-- Atomic update for profile completion
CREATE OR REPLACE FUNCTION public.complete_profile(
    p_username TEXT,
    p_display_name TEXT,
    p_avatar_path TEXT DEFAULT NULL
)
RETURNS public.profiles
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
    v_uid UUID;
    v_profile public.profiles;
BEGIN
    v_uid := auth.uid();
    
    IF v_uid IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    -- The profiles table has RLS and triggers, but since this is SECURITY DEFINER,
    -- we explicitly ensure we only update the caller's profile.
    -- The unique index and CHECK constraint will automatically validate the username and raise an error if invalid/taken.
    
    UPDATE public.profiles
    SET 
        username = p_username,
        display_name = p_display_name,
        avatar_path = p_avatar_path,
        profile_completed_at = now(),
        updated_at = now()
    WHERE id = v_uid
    RETURNING * INTO v_profile;

    IF v_profile.id IS NULL THEN
        RAISE EXCEPTION 'Profile not found for user';
    END IF;

    RETURN v_profile;
END;
$$;

-- 5. Storage RLS for Avatars
-- Ensure avatars bucket exists (from previous migrations, but just to be sure)
INSERT INTO storage.buckets (id, name, public) 
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- Policies for avatars
CREATE POLICY "Avatars are publicly accessible" 
ON storage.objects FOR SELECT 
USING (bucket_id = 'avatars');

CREATE POLICY "Users can upload their own avatar" 
ON storage.objects FOR INSERT 
WITH CHECK (
    bucket_id = 'avatars' 
    AND auth.uid() = owner 
    AND (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "Users can update their own avatar" 
ON storage.objects FOR UPDATE 
USING (
    bucket_id = 'avatars' 
    AND auth.uid() = owner 
    AND (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "Users can delete their own avatar" 
ON storage.objects FOR DELETE 
USING (
    bucket_id = 'avatars' 
    AND auth.uid() = owner 
    AND (storage.foldername(name))[1] = auth.uid()::text
);
