import { v } from "convex/values";
import { mutation, query } from "./_generated/server";
import { internal } from "./_generated/api";

async function getMe(ctx: any) {
  const identity = await ctx.auth.getUserIdentity();
  if (!identity) throw new Error("Unauthenticated");
  const me = await ctx.db
    .query("users")
    .withIndex("by_token", (q: any) => q.eq("tokenIdentifier", identity.tokenIdentifier))
    .unique();
  if (!me) throw new Error("User not found");
  return me;
}

// ─── Status ────────────────────────────────────────────────────────────────────
// Returns: null | "pending_sent" | "pending_received" | "friends"
export const getStatus = query({
  args: { targetId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();
    if (!me) return null;

    // Check me → target
    const sent = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", args.targetId))
      .unique();
    if (sent) return sent.status === "accepted" ? "friends" : "pending_sent";

    // Check target → me
    const received = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", args.targetId).eq("toId", me._id))
      .unique();
    if (received) return received.status === "accepted" ? "friends" : "pending_received";

    return null;
  },
});

// ─── Send Request ──────────────────────────────────────────────────────────────
export const sendRequest = mutation({
  args: { toId: v.id("users") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (me._id === args.toId) throw new Error("Cannot connect with yourself");

    // Already exists?
    const exists = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", args.toId))
      .unique();
    if (exists) {
      if (exists.status === "accepted") return "already_friends";
      return "request_sent";
    }

    const reverse = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", args.toId).eq("toId", me._id))
      .unique();
    if (reverse?.status === "accepted") return "already_friends";

    // If they already sent us a request → auto-accept (mutual)
    if (reverse?.status === "pending") {
      await ctx.db.patch(reverse._id, { status: "accepted" });
      return "accepted";
    }

    await ctx.db.insert("connections", {
      fromId: me._id,
      toId: args.toId,
      status: "pending",
      createdAt: Date.now(),
    });

    // Push notification
    const target = await ctx.db.get(args.toId);
    if (target?.pushToken) {
      await ctx.scheduler.runAfter(0, internal.notifications.sendPush, {
        pushToken: target.pushToken,
        title: `${me.name || me.handle || "Someone"} sent you a friend request!`,
        body: "Tap to respond",
        data: { screen: "discover" },
      });
    }

    return "pending";
  },
});

// ─── Accept ───────────────────────────────────────────────────────────────────
export const acceptRequest = mutation({
  args: { fromId: v.id("users") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    const conn = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", args.fromId).eq("toId", me._id))
      .unique();
    if (!conn || conn.status !== "pending") throw new Error("Request not found");
    await ctx.db.patch(conn._id, { status: "accepted" });

    const sender = await ctx.db.get(args.fromId);
    if (sender?.pushToken) {
      await ctx.scheduler.runAfter(0, internal.notifications.sendPush, {
        pushToken: sender.pushToken,
        title: `${me.name || me.handle || "Someone"} accepted your friend request! 🎉`,
        body: "You are now friends. Start chatting!",
        data: { screen: "chats" },
      });
    }
  },
});

// ─── Decline ──────────────────────────────────────────────────────────────────
export const declineRequest = mutation({
  args: { fromId: v.id("users") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    const conn = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", args.fromId).eq("toId", me._id))
      .unique();
    if (conn) await ctx.db.delete(conn._id);
  },
});

// ─── Remove friend ────────────────────────────────────────────────────────────
export const removeConnection = mutation({
  args: { targetId: v.id("users") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    const a = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", args.targetId))
      .unique();
    if (a) { await ctx.db.delete(a._id); return; }
    const b = await ctx.db
      .query("connections")
      .withIndex("by_pair", (q) => q.eq("fromId", args.targetId).eq("toId", me._id))
      .unique();
    if (b) await ctx.db.delete(b._id);
  },
});

// ─── List incoming requests ───────────────────────────────────────────────────
export const listIncomingRequests = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();
    if (!me) return [];

    const pending = await ctx.db
      .query("connections")
      .withIndex("by_toId", (q) => q.eq("toId", me._id))
      .collect();

    const requests = pending.filter(c => c.status === "pending");
    return Promise.all(
      requests.map(async (c) => ({
        ...c,
        sender: await ctx.db.get(c.fromId),
      }))
    );
  },
});

// ─── List friends ─────────────────────────────────────────────────────────────
export const listFriends = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];
    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();
    if (!me) return [];

    const sent = await ctx.db
      .query("connections")
      .withIndex("by_fromId", (q) => q.eq("fromId", me._id))
      .collect();
    const received = await ctx.db
      .query("connections")
      .withIndex("by_toId", (q) => q.eq("toId", me._id))
      .collect();

    const accepted = [
      ...sent.filter(c => c.status === "accepted").map(c => c.toId),
      ...received.filter(c => c.status === "accepted").map(c => c.fromId),
    ];

    return Promise.all(accepted.map(id => ctx.db.get(id)));
  },
});

export const getUserFriends = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const sent = await ctx.db
      .query("connections")
      .withIndex("by_fromId", (q) => q.eq("fromId", args.userId))
      .collect();
    const received = await ctx.db
      .query("connections")
      .withIndex("by_toId", (q) => q.eq("toId", args.userId))
      .collect();

    const accepted = [
      ...sent.filter(c => c.status === "accepted").map(c => c.toId),
      ...received.filter(c => c.status === "accepted").map(c => c.fromId),
    ];

    return Promise.all(accepted.map(id => ctx.db.get(id)));
  },
});
