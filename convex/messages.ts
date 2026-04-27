import { v } from "convex/values";
import { mutation, query } from "./_generated/server";
import { internal } from "./_generated/api";

export const generateUploadUrl = mutation(async (ctx) => {
  return await ctx.storage.generateUploadUrl();
});

export const send = mutation({
  args: { 
    conversationId: v.id("conversations"), 
    body: v.optional(v.string()), 
    mediaId: v.optional(v.id("_storage")),
    type: v.string(),
    replyToId: v.optional(v.id("messages")),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const conversation = await ctx.db.get(args.conversationId);
    if (!conversation || !conversation.memberIds.includes(me._id)) {
      throw new Error("Unauthorized access to this conversation");
    }

    if (args.body && args.body.length > 5000) {
      throw new Error("Payload too large: message body exceeds maximum length");
    }

    const targetUserIds = conversation.memberIds.filter((id) => id !== me._id);
    
    // Block check for 1-on-1 chats
    if (!conversation.isGroup && targetUserIds.length === 1) {
      const otherId = targetUserIds[0];
      const otherUser = await ctx.db.get(otherId);
      if (otherUser) {
        if ((me.blockedUsers || []).includes(otherUser._id) || (otherUser.blockedUsers || []).includes(me._id)) {
          throw new Error("Message blocked");
        }
      }

      // ─── Connection gate ─────────────────────────────────────────────
      // Allow if: friends, OR mutual hype
      const sentConn = await ctx.db
        .query("connections")
        .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", otherId))
        .unique();
      const receivedConn = await ctx.db
        .query("connections")
        .withIndex("by_pair", (q) => q.eq("fromId", otherId).eq("toId", me._id))
        .unique();
      const areFriends =
        sentConn?.status === "accepted" || receivedConn?.status === "accepted";

      if (!areFriends) {
        const iHyped = await ctx.db
          .query("hypes")
          .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", otherId))
          .unique();
        const theyHyped = await ctx.db
          .query("hypes")
          .withIndex("by_pair", (q) => q.eq("fromId", otherId).eq("toId", me._id))
          .unique();
        const mutualHype = !!iHyped && !!theyHyped;
        if (!mutualHype) {
          throw new Error("Not connected: become friends or mutually hype each other to chat");
        }
      }
    }

    const msgId = await ctx.db.insert("messages", {
      conversationId: args.conversationId,
      senderId: me._id,
      body: args.body,
      mediaId: args.mediaId,
      type: args.type,
      isRead: false,
      replyToId: args.replyToId,
    });

    await ctx.db.patch(args.conversationId, {
      lastMessageId: msgId,
      updatedAt: Date.now(),
    });

    let notificationBody = args.body;
    if (args.type === "image") {
      notificationBody = "📷 Sent an image";
    } else if (args.type === "audio") {
      notificationBody = "🎵 Sent an audio message";
    } else if (args.type === "video") {
      notificationBody = "🎥 Sent a video";
    } else if (args.type === "document") {
      notificationBody = "📄 Sent a document";
    }

    const title = conversation.isGroup ? `${conversation.groupName} (${me.name || me.phone})` : (me.name || me.phone || "New Message");

    // Send push to all targets
    for (const targetId of targetUserIds) {
      const targetUser = await ctx.db.get(targetId);
      if (targetUser && targetUser.pushToken && !(targetUser.mutedUsers || []).includes(me._id)) {
        await ctx.scheduler.runAfter(0, internal.notifications.sendPush, {
          pushToken: targetUser.pushToken,
          title: title,
          body: notificationBody || "Sent an attachment",
          data: { conversationId: args.conversationId },
        });
      }
    }

    return msgId;
  },
});

export const editMessage = mutation({
  args: {
    messageId: v.id("messages"),
    body: v.string(),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");

    const message = await ctx.db.get(args.messageId);
    if (!message) throw new Error("Message not found");

    if (message.senderId !== me._id) {
      throw new Error("You can only edit your own messages");
    }

    if (message.type !== "text" && message.type !== "code") {
      throw new Error("You can only edit text or code messages");
    }

    // 30 minute edit window (30 * 60 * 1000 ms)
    const THIRTY_MINUTES = 30 * 60 * 1000;
    if (Date.now() - message._creationTime > THIRTY_MINUTES) {
      throw new Error("Edit window has expired");
    }

    await ctx.db.patch(message._id, {
      body: args.body,
      isEdited: true,
      editedAt: Date.now(),
    });
  },
});

export const list = query({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return [];

    const conversation = await ctx.db.get(args.conversationId);
    if (!conversation || !conversation.memberIds.includes(me._id)) {
      return []; // Fast fail silently for scraped queries
    }

    const messages = await ctx.db
      .query("messages")
      .withIndex("by_conversationId", (q) => q.eq("conversationId", args.conversationId))
      .collect();

    const filteredMessages = messages.filter(m => !(m.deletedFor || []).includes(me._id));

    return await Promise.all(
      filteredMessages.map(async (m) => {
        let mediaUrl = null;
        if (m.mediaId) {
          mediaUrl = await ctx.storage.getUrl(m.mediaId);
        }
        let replyToMessage = undefined;
        if (m.replyToId) {
          const repliedMsg = await ctx.db.get(m.replyToId);
          if (repliedMsg && !repliedMsg.isDeleted) {
            const repliedSender = await ctx.db.get(repliedMsg.senderId);
            replyToMessage = {
              body: repliedMsg.body,
              type: repliedMsg.type,
              senderName: repliedSender?.name || repliedSender?.handle || 'Unknown',
            };
          }
        }
        
        const sender = await ctx.db.get(m.senderId);
        
        return {
          ...m,
          mediaUrl,
          isMe: m.senderId === me._id,
          senderName: sender?.name || sender?.handle || 'Unknown',
          senderAvatar: sender?.avatarUrl,
          replyToMessage,
        };
      })
    );
  },
});

export const markRead = mutation({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    const conversation = await ctx.db.get(args.conversationId);
    if (!conversation || !conversation.memberIds.includes(me._id)) return;

    const messages = await ctx.db
      .query("messages")
      .withIndex("by_conversationId", (q) => q.eq("conversationId", args.conversationId))
      .collect();

    for (const m of messages) {
      if (m.senderId !== me._id && !m.isRead) {
        await ctx.db.patch(m._id, { isRead: true });
      }
    }
  },
});

export const deleteMessage = mutation({
  args: { messageId: v.id("messages"), deleteType: v.string() }, // "me" or "everyone"
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    const m = await ctx.db.get(args.messageId);
    if (!m) return;

    // Verify user membership in the message's conversation
    const conversation = await ctx.db.get(m.conversationId);
    if (!conversation || !conversation.memberIds.includes(me._id)) {
      throw new Error("Unauthorized access to this message");
    }

    // Hard delete message from database
    await ctx.db.delete(m._id);
  }
});

export const forwardMessage = mutation({
  args: { 
    targetConversationId: v.id("conversations"), 
    originalMessageId: v.id("messages")
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;
    
    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();
      
    if (!me) return;

    // Verify ownership/reach of the NEW target conversations
    const targetConvo = await ctx.db.get(args.targetConversationId);
    if (!targetConvo || !targetConvo.memberIds.includes(me._id)) {
      throw new Error("Unauthorized target conversation");
    }

    const original = await ctx.db.get(args.originalMessageId);
    if (!original) throw new Error("Message not found");

    // Verify ownership/reach of the ORIGINAL message's conversation
    const originConvo = await ctx.db.get(original.conversationId);
    if (!originConvo || !originConvo.memberIds.includes(me._id)) {
      throw new Error("Unauthorized origin message access");
    }

    const msgId = await ctx.db.insert("messages", {
      conversationId: args.targetConversationId,
      senderId: me._id,
      body: original.body,
      mediaId: original.mediaId,
      type: original.type,
      isRead: false,
    });

    await ctx.db.patch(args.targetConversationId, {
      lastMessageId: msgId,
      updatedAt: Date.now(),
    });

    return msgId;
  }
});

export const clearChat = mutation({
  args: { conversationId: v.id("conversations") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    const messages = await ctx.db
      .query("messages")
      .withIndex("by_conversationId", (q) => q.eq("conversationId", args.conversationId))
      .collect();

    for (const m of messages) {
      await ctx.db.delete(m._id);
    }
  }
});

export const getSharedMedia = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return [];

    const convos = await ctx.db.query("conversations").collect();
    let conversationId = null;
    for (const c of convos) {
      if (c.memberIds.includes(me._id) && c.memberIds.includes(args.userId)) {
        conversationId = c._id;
        break;
      }
    }

    if (!conversationId) return [];

    const messages = await ctx.db
      .query("messages")
      .withIndex("by_conversationId", (q) => q.eq("conversationId", conversationId))
      .collect();

    const mediaMessages = messages.filter(m => 
      !(m.deletedFor || []).includes(me._id) && 
      (m.type === "image" || m.type === "video") && 
      m.mediaId !== undefined
    );

    mediaMessages.sort((a, b) => b._creationTime - a._creationTime);

    return await Promise.all(
      mediaMessages.map(async (m) => ({
        ...m,
        mediaUrl: m.mediaId ? await ctx.storage.getUrl(m.mediaId) : null,
      }))
    );
  }
});
