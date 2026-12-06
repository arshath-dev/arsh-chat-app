-- Phase 10: RLS Policies for New Tables

-- 1. Enable RLS
ALTER TABLE public.group_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_mentions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversation_pinned_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_edit_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_audit_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_forward_jobs ENABLE ROW LEVEL SECURITY;

-- 2. Read Policies
-- Group Permissions: Read if user is a member
CREATE POLICY "Users can view group permissions of their conversations" ON public.group_permissions
FOR SELECT USING (
    EXISTS (
        SELECT 1 FROM public.conversation_members cm
        WHERE cm.conversation_id = group_permissions.conversation_id
          AND cm.user_id = auth.uid()
          AND cm.membership_status IN ('active', 'pending')
    )
);

-- Message Mentions: Read if user can read the message (member of conversation)
CREATE POLICY "Users can view mentions in their conversations" ON public.message_mentions
FOR SELECT USING (
    EXISTS (
        SELECT 1 FROM public.messages m
        JOIN public.conversation_members cm ON cm.conversation_id = m.conversation_id
        WHERE m.id = message_mentions.message_id
          AND cm.user_id = auth.uid()
          AND cm.membership_status = 'active'
    )
);

-- Conversation Pinned Messages: Read if user is a member
CREATE POLICY "Users can view pinned messages in their conversations" ON public.conversation_pinned_messages
FOR SELECT USING (
    EXISTS (
        SELECT 1 FROM public.conversation_members cm
        WHERE cm.conversation_id = conversation_pinned_messages.conversation_id
          AND cm.user_id = auth.uid()
          AND cm.membership_status = 'active'
    )
);

-- Message Forward Jobs: Read own jobs
CREATE POLICY "Users can view their own forward jobs" ON public.message_forward_jobs
FOR SELECT USING (requested_by = auth.uid());

-- Note: No SELECT policies are created for message_edit_history and group_audit_events.
-- This ensures they remain strictly inaccessible to standard clients and only accessible via service_role.

-- Note: No INSERT/UPDATE/DELETE policies are needed for these tables, 
-- because all mutations are handled via SECURITY DEFINER RPCs which bypass RLS.
