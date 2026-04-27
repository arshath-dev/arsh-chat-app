import { v } from "convex/values";
import { mutation, query, internalMutation } from "./_generated/server";
import { MutationCtx, QueryCtx } from "./_generated/server";

// ─── Handle helpers ────────────────────────────────────────────────────────────
const HANDLE_REGEX = /^[a-z0-9._]{3,20}$/;

function isValidHandle(h: string) {
  return HANDLE_REGEX.test(h);
}

function generateSuggestions(base: string): string[] {
  const clean = base.toLowerCase().replace(/[^a-z0-9]/g, '');
  return [
    `${clean}07`,
    `${clean}.dev`,
    `${clean}_x`,
    `${clean}2025`,
    `x.${clean}`,
  ].filter(s => isValidHandle(s));
}

export const store = mutation({
  args: { email: v.string() },
  handler: async (ctx: MutationCtx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const user = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (user !== null) {
      await ctx.db.patch(user._id, { isOnline: true, lastSeen: Date.now() });
      return user._id;
    }

    return await ctx.db.insert("users", {
      tokenIdentifier: identity.tokenIdentifier,
      email: args.email,
      isOnline: true,
      lastSeen: Date.now(),
      about: "Available",
    });
  },
});

// Called internally after successful MSG91 OTP verification
export const storePhoneUser = internalMutation({
  args: { phone: v.string() },
  handler: async (ctx: MutationCtx, args) => {
    const tokenIdentifier = `phone:${args.phone}`;
    const existing = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", tokenIdentifier))
      .unique();

    if (existing) {
      await ctx.db.patch(existing._id, { isOnline: true, lastSeen: Date.now() });
      return existing._id;
    }

    return await ctx.db.insert("users", {
      tokenIdentifier,
      phone: args.phone,
      isOnline: true,
      lastSeen: Date.now(),
      about: "Available",
    });
  },
});

export const updateProfile = mutation({
  args: { 
    name: v.string(), 
    about: v.string(), 
    phone: v.optional(v.string()),
    avatarUrl: v.optional(v.string()),
    avatarStorageId: v.optional(v.id("_storage"))
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const user = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!user) throw new Error("User not found");

    let finalAvatarUrl = args.avatarUrl;
    if (args.avatarStorageId) {
      finalAvatarUrl = (await ctx.storage.getUrl(args.avatarStorageId)) ?? undefined;
    }

    const patchData: any = { name: args.name, about: args.about };
    if (args.phone !== undefined) {
      patchData.phone = args.phone;
    }
    if (finalAvatarUrl !== undefined) {
      patchData.avatarUrl = finalAvatarUrl;
    }

    await ctx.db.patch(user._id, patchData);
  },
});

export const generateUploadUrl = mutation(async (ctx) => {
  const identity = await ctx.auth.getUserIdentity();
  if (!identity) throw new Error("Unauthenticated");
  return await ctx.storage.generateUploadUrl();
});

export const me = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;

    const user = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    return user;
  },
});

export const getUser = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    return await ctx.db.get(args.userId);
  },
});

export const getAll = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const users = await ctx.db.query("users").take(200);
    return users.filter(u => u.tokenIdentifier !== identity.tokenIdentifier);
  },
});

export const checkHandle = query({
  args: { handle: v.string() },
  handler: async (ctx, args) => {
    const h = args.handle.toLowerCase().trim();
    if (!isValidHandle(h)) {
      return { available: false, valid: false, suggestions: [] };
    }
    const existing = await ctx.db
      .query("users")
      .withIndex("by_handle", (q) => q.eq("handle", h))
      .unique();
    if (!existing) {
      return { available: true, valid: true, suggestions: [] };
    }
    return { available: false, valid: true, suggestions: generateSuggestions(h) };
  },
});

export const setHandle = mutation({
  args: { handle: v.string() },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Unauthenticated");

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) throw new Error("User not found");
    if (me.handle) throw new Error("Handle already set and cannot be changed");

    const h = args.handle.toLowerCase().trim();
    if (!isValidHandle(h)) throw new Error("Invalid handle format");

    const existing = await ctx.db
      .query("users")
      .withIndex("by_handle", (q) => q.eq("handle", h))
      .unique();

    if (existing) throw new Error("Handle already taken");

    await ctx.db.patch(me._id, { handle: h });
    return h;
  },
});

export const getByHandle = query({
  args: { handle: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("users")
      .withIndex("by_handle", (q) => q.eq("handle", args.handle.toLowerCase().trim()))
      .unique();
  },
});

export const search = query({
  args: { searchQuery: v.string() },
  handler: async (ctx: QueryCtx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const q = args.searchQuery.toLowerCase().trim();
    if (!q) return [];

    const users = await ctx.db.query("users").take(200);

    const results = users.filter(u =>
      u.tokenIdentifier !== identity.tokenIdentifier &&
      (
        u.handle?.toLowerCase().includes(q) ||
        u.name?.toLowerCase().includes(q) ||
        u.email?.toLowerCase().includes(q) ||
        u.phone?.includes(q)
      )
    );

    // Boost exact handle match to top
    return results.sort((a, b) => {
      const aExact = a.handle === q ? -1 : 0;
      const bExact = b.handle === q ? -1 : 0;
      return aExact - bExact;
    });
  },
});

export const syncContacts = query({
  args: { phoneNumbers: v.array(v.string()) },
  handler: async (ctx: QueryCtx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    // For better performance, we should really be iterating over indexed queries,
    // but without an explicit Array.in() or exact filtering, we'll fetch active users
    // or rely on a standard pass (ideal implementation would batch queries, but 
    // a basic filter is fine for a demo. To be perfectly efficient, we can query all
    // valid users mapped in the DB and filter natively, or since Convex limits list() 
    // we'll run multiple lookups if list is short, or just pull 1000).

    const chunkSize = 100;
    const matchedUsers: any[] = [];
    
    // Efficiently batch lookups by phone if indexed (which phone isn't currently exactly strictly indexed, we'd need a by_phone index. 
    // Let's rely on retrieving the users map).
    // A more scalable approach in Convex is a custom index on "phone".
    const users = await ctx.db.query("users").take(500); 

    const cleanInputPhones = new Set(args.phoneNumbers.map(p => {
      const clean = p.replace(/\D/g, '');
      return clean.length >= 10 ? clean.slice(-10) : clean;
    }));

    return users.filter(u => {
      if (u.tokenIdentifier === identity.tokenIdentifier) return false;
      if (!u.phone) return false;
      const cleanDBPhone = u.phone.replace(/\D/g, '');
      const last10 = cleanDBPhone.length >= 10 ? cleanDBPhone.slice(-10) : cleanDBPhone;
      return cleanInputPhones.has(last10);
    });
  },
});

export const updatePresence = mutation({
  args: { isOnline: v.boolean() },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const user = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (user) {
      const showLastSeen = user.settings?.lastSeen ?? true;
      const patchData = showLastSeen ? { isOnline: args.isOnline, lastSeen: Date.now() } : { isOnline: false };
      await ctx.db.patch(user._id, patchData);
    }
  },
});

export const updateSettings = mutation({
  args: { readReceipts: v.boolean(), lastSeen: v.boolean() },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const user = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (user) {
      await ctx.db.patch(user._id, {
        settings: { readReceipts: args.readReceipts, lastSeen: args.lastSeen }
      });
    }
  },
});

export const updatePushToken = mutation({
  args: { pushToken: v.string() },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const user = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (user) {
      await ctx.db.patch(user._id, { pushToken: args.pushToken });
    }
  },
});

export const toggleFavorite = mutation({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    let favoriteUsers = me.favoriteUsers || [];
    if (favoriteUsers.includes(args.userId)) {
      favoriteUsers = favoriteUsers.filter(id => id !== args.userId);
    } else {
      favoriteUsers.push(args.userId);
    }

    await ctx.db.patch(me._id, { favoriteUsers });
  },
});

export const toggleBlock = mutation({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    let blockedUsers = me.blockedUsers || [];
    if (blockedUsers.includes(args.userId)) {
      blockedUsers = blockedUsers.filter(id => id !== args.userId);
    } else {
      blockedUsers.push(args.userId);
    }

    await ctx.db.patch(me._id, { blockedUsers });
  },
});

export const toggleMute = mutation({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    let mutedUsers = me.mutedUsers || [];
    if (mutedUsers.includes(args.userId)) {
      mutedUsers = mutedUsers.filter(id => id !== args.userId);
    } else {
      mutedUsers.push(args.userId);
    }

    await ctx.db.patch(me._id, { mutedUsers });
  },
});

export const reportUser = mutation({
  args: { userId: v.id("users"), reason: v.optional(v.string()) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return;

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me) return;

    await ctx.db.insert("reports", {
      reportedBy: me._id,
      reportedUser: args.userId,
      reason: args.reason,
      createdAt: Date.now(),
    });
  },
});

export const getFavorites = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me || !me.favoriteUsers || me.favoriteUsers.length === 0) return [];

    const users = [];
    for (const id of me.favoriteUsers) {
      const u = await ctx.db.get(id);
      if (u) users.push(u);
    }
    return users;
  },
});

export const getBlocked = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const me = await ctx.db
      .query("users")
      .withIndex("by_token", (q) => q.eq("tokenIdentifier", identity.tokenIdentifier))
      .unique();

    if (!me || !me.blockedUsers || me.blockedUsers.length === 0) return [];

    const users = [];
    for (const id of me.blockedUsers) {
      const u = await ctx.db.get(id);
      if (u) users.push(u);
    }
    return users;
  },
});

export const getProfileStats = query({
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
    
    const friendsCount = 
      sent.filter(c => c.status === "accepted").length + 
      received.filter(c => c.status === "accepted").length;

    const hypes = await ctx.db
      .query("hypes")
      .withIndex("by_toId", (q) => q.eq("toId", args.userId))
      .collect();
    
    const hypesCount = hypes.length;

    return { friendsCount, hypesCount };
  }
});
