-- Storage Buckets Configuration
INSERT INTO storage.buckets (id, name, public) VALUES 
('avatars', 'avatars', true),
('message_attachments', 'message_attachments', false),
('stories', 'stories', false),
('report_evidence', 'report_evidence', false)
ON CONFLICT (id) DO NOTHING;

-- RLS for avatars bucket (Publicly readable, Users can upload their own)
CREATE POLICY "Avatar images are publicly accessible." ON storage.objects
    FOR SELECT USING (bucket_id = 'avatars');

CREATE POLICY "Users can upload their own avatar." ON storage.objects
    FOR INSERT WITH CHECK (
        bucket_id = 'avatars' AND
        auth.uid()::text = (storage.foldername(name))[1]
    );

CREATE POLICY "Users can update their own avatar." ON storage.objects
    FOR UPDATE USING (
        bucket_id = 'avatars' AND
        auth.uid()::text = (storage.foldername(name))[1]
    );

CREATE POLICY "Users can delete their own avatar." ON storage.objects
    FOR DELETE USING (
        bucket_id = 'avatars' AND
        auth.uid()::text = (storage.foldername(name))[1]
    );

-- RLS for message_attachments (Private, accessed through signed URLs)
-- Note: Further granular checks can be added using Security Definer functions to check conversation membership
CREATE POLICY "Users can insert message attachments" ON storage.objects
    FOR INSERT WITH CHECK (
        bucket_id = 'message_attachments' AND
        auth.uid()::text = (storage.foldername(name))[1]
    );

CREATE POLICY "Users can select message attachments" ON storage.objects
    FOR SELECT USING (
        bucket_id = 'message_attachments'
    );

-- RLS for stories
CREATE POLICY "Users can insert stories" ON storage.objects
    FOR INSERT WITH CHECK (
        bucket_id = 'stories' AND
        auth.uid()::text = (storage.foldername(name))[1]
    );

CREATE POLICY "Users can select stories" ON storage.objects
    FOR SELECT USING (
        bucket_id = 'stories'
    );
