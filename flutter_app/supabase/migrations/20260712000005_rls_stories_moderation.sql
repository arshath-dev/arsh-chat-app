-- Stories RLS
CREATE POLICY "Users can view stories based on privacy settings" ON stories
    FOR SELECT USING (
        (auth.uid() = owner_id OR
        (privacy_type = 'connections' AND is_connected_to(owner_id)) OR
        (privacy_type = 'selected_connections' AND EXISTS (SELECT 1 FROM story_allowed_users WHERE story_id = id AND user_id = auth.uid())) OR
        (privacy_type = 'excluded_connections' AND is_connected_to(owner_id) AND NOT EXISTS (SELECT 1 FROM story_excluded_users WHERE story_id = id AND user_id = auth.uid())) OR
        (privacy_type = 'close_friends' AND EXISTS (SELECT 1 FROM close_friends WHERE owner_id = stories.owner_id AND friend_id = auth.uid())))
        AND is_active_account()
    );

CREATE POLICY "Users can insert own stories" ON stories
    FOR INSERT WITH CHECK (auth.uid() = owner_id AND is_active_account());

CREATE POLICY "Users can delete own stories" ON stories
    FOR DELETE USING (auth.uid() = owner_id AND is_active_account());

-- Story Views
CREATE POLICY "Users can view views on their own stories" ON story_views
    FOR SELECT USING (
        (EXISTS (SELECT 1 FROM stories s WHERE s.id = story_id AND s.owner_id = auth.uid())
        OR viewer_id = auth.uid())
        AND is_active_account()
    );
CREATE POLICY "Users can insert view for a story" ON story_views
    FOR INSERT WITH CHECK (auth.uid() = viewer_id AND is_active_account());

-- Story Likes
CREATE POLICY "Users can view likes on their own stories" ON story_likes
    FOR SELECT USING (
        (EXISTS (SELECT 1 FROM stories s WHERE s.id = story_id AND s.owner_id = auth.uid())
        OR user_id = auth.uid())
        AND is_active_account()
    );
CREATE POLICY "Users can insert like for a story" ON story_likes
    FOR INSERT WITH CHECK (auth.uid() = user_id AND is_active_account());

-- Moderation / Reports RLS
CREATE POLICY "Users can view their own reports" ON reports
    FOR SELECT USING (auth.uid() = reporter_id AND is_active_account());
CREATE POLICY "Users can create reports" ON reports
    FOR INSERT WITH CHECK (auth.uid() = reporter_id AND is_active_account());

CREATE POLICY "Users can view evidence for their reports" ON report_evidence
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM reports r WHERE r.id = report_id AND r.reporter_id = auth.uid())
        AND is_active_account()
    );
CREATE POLICY "Users can add evidence to their reports" ON report_evidence
    FOR INSERT WITH CHECK (
        EXISTS (SELECT 1 FROM reports r WHERE r.id = report_id AND r.reporter_id = auth.uid())
        AND is_active_account()
    );

-- Admin Audit Logs (Admins only)
-- Note: Assuming admin role is checked via a claim or a separate admins table. 
-- For now, they are readable/insertable only by the admin themselves.
CREATE POLICY "Admins can view their own audit logs" ON admin_audit_logs
    FOR SELECT USING (auth.uid() = admin_id AND is_active_account());
CREATE POLICY "Admins can insert audit logs" ON admin_audit_logs
    FOR INSERT WITH CHECK (auth.uid() = admin_id AND is_active_account());
