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

// ─── Send Hype ────────────────────────────────────────────────────────────────
export const sendHype = mutation({
  args: { toId: v.id("users") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (me._id === args.toId) throw new Error("Cannot hype yourself");

    const existing = await ctx.db
      .query("hypes")
      .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", args.toId))
      .unique();
    if (existing) throw new Error("Already hyped");

    await ctx.db.insert("hypes", {
      fromId: me._id,
      toId: args.toId,
      createdAt: Date.now(),
    });

    // Push notification
    const target = await ctx.db.get(args.toId);
    if (target?.pushToken) {
      await ctx.scheduler.runAfter(0, internal.notifications.sendPush, {
        pushToken: target.pushToken,
        title: `🔥 ${me.name || me.handle || "Someone"} hyped you!`,
        body: "Tap to see who",
        data: { screen: "discover" },
      });
    }
  },
});

// ─── Remove Hype ──────────────────────────────────────────────────────────────
export const removeHype = mutation({
  args: { toId: v.id("users") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    const existing = await ctx.db
      .query("hypes")
      .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", args.toId))
      .unique();
    if (existing) await ctx.db.delete(existing._id);
  },
});

// ─── Status (both directions) ─────────────────────────────────────────────────
export const getHypeStatus = query({
  args: { targetId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return { iHypedThem: false, theyHypedMe: false };

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();
    if (!me) return { iHypedThem: false, theyHypedMe: false };

    const iHyped = await ctx.db
      .query("hypes")
      .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", args.targetId))
      .unique();

    const theyHyped = await ctx.db
      .query("hypes")
      .withIndex("by_pair", (q) => q.eq("fromId", args.targetId).eq("toId", me._id))
      .unique();

    return {
      iHypedThem: !!iHyped,
      theyHypedMe: !!theyHyped,
      mutualHype: !!iHyped && !!theyHyped,
    };
  },
});

// ─── List received hypes ──────────────────────────────────────────────────────
export const listReceivedHypes = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();
    if (!me) return [];

    const hypes = await ctx.db
      .query("hypes")
      .withIndex("by_toId", (q) => q.eq("toId", me._id))
      .order("desc")
      .collect();

    return Promise.all(
      hypes.map(async (h) => ({
        ...h,
        sender: await ctx.db.get(h.fromId),
        // Check if I also hyped them back (mutual)
        iHypedBack: !!(await ctx.db
          .query("hypes")
          .withIndex("by_pair", (q) => q.eq("fromId", me._id).eq("toId", h.fromId))
          .unique()),
      }))
    );
  },
});

export const getUserHypes = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const hypes = await ctx.db
      .query("hypes")
      .withIndex("by_toId", (q) => q.eq("toId", args.userId))
      .order("desc")
      .collect();

    return Promise.all(
      hypes.map(async (h) => await ctx.db.get(h.fromId))
    );
  },
});
