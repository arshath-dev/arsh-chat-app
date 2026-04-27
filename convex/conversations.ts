import { v } from "convex/values";
import { mutation, query } from "./_generated/server";

export const getOrCreate = mutation({
  args: { otherUserId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const convos = await ctx.db.query("conversations").collect();
    for (const c of convos) {
      if (c.memberIds.includes(me._id) && c.memberIds.includes(args.otherUserId)) {
        return c._id;
      }
    }

    return await ctx.db.insert("conversations", {
      memberIds: [me._id, args.otherUserId],
      updatedAt: Date.now(),
      typingUsers: [],
    });
  },
});

export const list = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return [];

    const convos = await ctx.db.query("conversations")
      .withIndex("by_updatedAt")
      .order("desc")
      .take(1000); // 🚨 Memory protection constraint to avoid un-paginated OOM server crashes

    const myConvos = convos.filter(c =>
      c.memberIds.includes(me._id) &&
      !(me.archivedConversations || []).includes(c._id)
    );

    const myBlocked = me.blockedUsers || [];

    return (await Promise.all(
      myConvos.map(async (c) => {
        let otherUser = null;
        if (!c.isGroup) {
          const otherUserId = c.memberIds.find(id => id !== me._id);
          if (otherUserId) {
            otherUser = await ctx.db.get(otherUserId);
            // ── Filter blocked users ────────────────────────────────────────
            if (
              myBlocked.includes(otherUserId) ||
              (otherUser?.blockedUsers || []).includes(me._id)
            ) {
              return null; // skip — will be filtered below
            }
          }
        }

        const lastMessage = c.lastMessageId ? await ctx.db.get(c.lastMessageId) : null;

        let unreadCount = 0;
        if (c.lastMessageId) {
          const messages = await ctx.db
            .query("messages")
            .withIndex("by_conversationId", (q) => q.eq("conversationId", c._id))
            .collect();
          unreadCount = messages.filter(m => !m.isRead && m.senderId !== me._id).length;
        }

        let lastMessageStatus = null;
        if (lastMessage && lastMessage.senderId === me._id) {
          lastMessageStatus = lastMessage.isRead ? "read" : "delivered";
        }

        return {
          id: c._id,
          otherUser,
          isGroup: c.isGroup,
          groupName: c.groupName,
          groupAvatar: c.groupAvatar,
          adminIds: c.adminIds,
          lastMessage,
          lastMessageStatus,
          updatedAt: c.updatedAt,
          typingUsers: c.typingUsers || [],
          unreadCount,
        };
      })
    )).filter(Boolean);
  },
});

export const listArchived = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me || !me.archivedConversations || me.archivedConversations.length === 0) return [];

    const convos = await ctx.db.query("conversations")
      .withIndex("by_updatedAt")
      .order("desc")
      .take(1000);

    const myArchived = convos.filter(c => 
      c.memberIds.includes(me._id) && 
      me.archivedConversations!.includes(c._id)
    );

    return await Promise.all(
      myArchived.map(async (c) => {
        let otherUser = null;
        if (!c.isGroup) {
          const otherUserId = c.memberIds.find(id => id !== me._id);
          if (otherUserId) otherUser = await ctx.db.get(otherUserId);
        }
        
        const lastMessage = c.lastMessageId ? await ctx.db.get(c.lastMessageId) : null;
        
        let unreadCount = 0;
        if (c.lastMessageId) {
          const messages = await ctx.db
            .query("messages")
            .withIndex("by_conversationId", (q) => q.eq("conversationId", c._id))
            .collect();
          
          unreadCount = messages.filter(m => !m.isRead && m.senderId !== me._id).length;
        }

        let lastMessageStatus = null;
        if (lastMessage && lastMessage.senderId === me._id) {
          lastMessageStatus = lastMessage.isRead ? "read" : "delivered";
        }

        return {
          id: c._id,
          otherUser,
          isGroup: c.isGroup,
          groupName: c.groupName,
          groupAvatar: c.groupAvatar,
          adminIds: c.adminIds,
          lastMessage,
          lastMessageStatus,
          updatedAt: c.updatedAt,
          typingUsers: c.typingUsers || [],
          unreadCount,
        };
      })
    );
  },
});

export const setTyping = mutation({
  args: { conversationId: v.id("conversations"), isTyping: v.boolean() },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    const convo = await ctx.db.get(args.conversationId);
    if (!convo || !convo.memberIds.includes(me._id)) {
      return; // Stop unauthorized typing manipulation
    }

    let typingUsers = convo.typingUsers || [];
    if (args.isTyping) {
      if (!typingUsers.includes(me._id)) typingUsers.push(me._id);
    } else {
      typingUsers = typingUsers.filter(id => id !== me._id);
    }

    await ctx.db.patch(convo._id, { typingUsers });
  },
});

export const get = query({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return null;

    const c = await ctx.db.get(args.conversationId);
    if (!c || !c.memberIds.includes(me._id)) return null;

    let otherUser = null;
    let isTyping = false;
    
    if (!c.isGroup) {
      const otherUserId = c.memberIds.find(id => id !== me._id);
      if (otherUserId) {
        otherUser = await ctx.db.get(otherUserId);
        isTyping = (c.typingUsers || []).includes(otherUserId);
      }
    } else {
      isTyping = (c.typingUsers || []).some(id => id !== me._id);
    }

    // Map all members for group info
    const members = await Promise.all(
      c.memberIds.map(async (id) => await ctx.db.get(id))
    );

    return {
      otherUser,
      isTyping,
      isGroup: c.isGroup,
      groupName: c.groupName,
      groupDescription: c.groupDescription,
      groupAvatar: c.groupAvatar,
      adminIds: c.adminIds,
      members,
    };
  }
});

export const toggleArchive = mutation({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    const convo = await ctx.db.get(args.conversationId);
    if (!convo || !convo.memberIds.includes(me._id)) return;

    let archivedConversations = me.archivedConversations || [];
    if (archivedConversations.includes(args.conversationId)) {
      archivedConversations = archivedConversations.filter(id => id !== args.conversationId);
    } else {
      archivedConversations.push(args.conversationId);
    }

    await ctx.db.patch(me._id, { archivedConversations });
  },
});

export const getByUserId = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return null;

    const convos = await ctx.db.query("conversations").collect();
    for (const c of convos) {
      if (c.memberIds.includes(me._id) && c.memberIds.includes(args.userId)) {
        return c._id;
      }
    }

    return null;
  }
});

export const createGroup = mutation({
  args: {
    name: v.string(),
    description: v.optional(v.string()),
    memberIds: v.array(v.id("users")),
    groupAvatarUrl: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    // Ensure creator is in the members array
    const allMembers = Array.from(new Set([me._id, ...args.memberIds]));

    const convoId = await ctx.db.insert("conversations", {
      memberIds: allMembers,
      updatedAt: Date.now(),
      typingUsers: [],
      isGroup: true,
      groupName: args.name,
      groupDescription: args.description,
      groupAvatar: args.groupAvatarUrl,
      adminIds: [me._id], // Creator is the first admin
    });

    return convoId;
  }
});

export const updateGroup = mutation({
  args: {
    conversationId: v.id("conversations"),
    action: v.string(), // "addMember", "removeMember", "makeAdmin", "updateDetails"
    targetUserId: v.optional(v.id("users")),
    name: v.optional(v.string()),
    description: v.optional(v.string()),
    groupAvatarUrl: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const c = await ctx.db.get(args.conversationId);
    if (!c || !c.isGroup) throw new Error("Group not found");

    const isAdmin = (c.adminIds || []).includes(me._id);
    if (!isAdmin) throw new Error("Only admins can perform this action");

    if (args.action === "addMember" && args.targetUserId) {
      if (!c.memberIds.includes(args.targetUserId)) {
        await ctx.db.patch(c._id, { memberIds: [...c.memberIds, args.targetUserId] });
      }
    } else if (args.action === "removeMember" && args.targetUserId) {
      const newMembers = c.memberIds.filter(id => id !== args.targetUserId);
      const newAdmins = (c.adminIds || []).filter(id => id !== args.targetUserId);
      await ctx.db.patch(c._id, { memberIds: newMembers, adminIds: newAdmins });
    } else if (args.action === "makeAdmin" && args.targetUserId) {
      if (!(c.adminIds || []).includes(args.targetUserId)) {
        await ctx.db.patch(c._id, { adminIds: [...(c.adminIds || []), args.targetUserId] });
      }
    } else if (args.action === "updateDetails") {
      const patch: any = {};
      if (args.name) patch.groupName = args.name;
      if (args.description !== undefined) patch.groupDescription = args.description;
      if (args.groupAvatarUrl) patch.groupAvatar = args.groupAvatarUrl;
      await ctx.db.patch(c._id, patch);
    }
  }
});

export const leaveGroup = mutation({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const c = await ctx.db.get(args.conversationId);
    if (!c || !c.isGroup || !c.memberIds.includes(me._id)) return;

    const newMembers = c.memberIds.filter(id => id !== me._id);
    const newAdmins = (c.adminIds || []).filter(id => id !== me._id);
    await ctx.db.patch(c._id, { memberIds: newMembers, adminIds: newAdmins });
  }
});

// ─── Delete conversation for me only ─────────────────────────────────────────
// For 1-on-1: removes caller from memberIds. If nobody left, deletes the row.
// For groups:  same as leaveGroup.
export const deleteForMe = mutation({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const c = await ctx.db.get(args.conversationId);
    if (!c || !c.memberIds.includes(me._id)) return;

    if (c.isGroup) {
      // For groups, just remove the member. If empty, delete the group.
      const remaining = c.memberIds.filter(id => id !== me._id);
      if (remaining.length === 0) {
        const msgs = await ctx.db
          .query("messages")
          .withIndex("by_conversationId", (q) => q.eq("conversationId", c._id))
          .collect();
        await Promise.all(msgs.map(m => ctx.db.delete(m._id)));
        await ctx.db.delete(c._id);
      } else {
        await ctx.db.patch(c._id, { memberIds: remaining });
        await ctx.db.insert("messages", {
          conversationId: c._id,
          senderId: me._id,
          type: "system",
          body: `${me.name || "A member"} left the group`,
          isRead: false,
        });
        await ctx.db.patch(c._id, { updatedAt: Date.now() });
      }
    } else {
      // For 1-on-1s, hard delete the conversation and all messages immediately from DB
      const msgs = await ctx.db
        .query("messages")
        .withIndex("by_conversationId", (q) => q.eq("conversationId", c._id))
        .collect();
      await Promise.all(msgs.map(m => ctx.db.delete(m._id)));
      await ctx.db.delete(c._id);
    } // Remove from archived list if present
    const archived = (me.archivedConversations || []).filter(id => id !== args.conversationId);
    await ctx.db.patch(me._id, { archivedConversations: archived });
  },
});

// ─── Mute / unmute a conversation (stored on user doc) ───────────────────────
export const toggleMuteConversation = mutation({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const muted: any[] = me.mutedConversations || [];
    const isMuted = muted.some((id: any) => id === args.conversationId);

    await ctx.db.patch(me._id, {
      mutedConversations: isMuted
        ? muted.filter((id: any) => id !== args.conversationId)
        : [...muted, args.conversationId],
    });
  },
});

