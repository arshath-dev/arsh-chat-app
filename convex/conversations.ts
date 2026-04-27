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

    return await Promise.all(
      myConvos.map(async (c) => {
        const otherUserId = c.memberIds.find(id => id !== me._id)!;
        const otherUser = await ctx.db.get(otherUserId);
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

    const otherUserId = c.memberIds.find(id => id !== me._id)!;
    const otherUser = await ctx.db.get(otherUserId);
    const isTyping = (c.typingUsers || []).includes(otherUserId);

    return {
      otherUser,
      isTyping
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
