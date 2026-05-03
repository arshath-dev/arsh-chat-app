import { mutation, query, internalMutation } from "./_generated/server";
import { v } from "convex/values";
import { Id } from "./_generated/dataModel";

const STORY_DURATION_MS = 24 * 60 * 60 * 1000; // 24 hours

// ─── Generate upload URL ───────────────────────────────────────────────────────
export const generateUploadUrl = mutation(async (ctx) => {
  return await ctx.storage.generateUploadUrl();
});

// ─── Get public URL for a storage file ────────────────────────────────────────
export const getMediaUrl = query({
  args: { storageId: v.string() },
  handler: async (ctx, args) => {
    return await ctx.storage.getUrl(args.storageId as Id<"_storage">);
  },
});

// ─── Helper: get calling user ─────────────────────────────────────────────────
async function getMe(ctx: any) {
  const identity = await ctx.auth.getUserIdentity();
  if (!identity) return null;
  return ctx.db
    .query("users")
    .withIndex("by_token", (q: any) => q.eq("tokenIdentifier", identity.tokenIdentifier))
    .unique();
}

// ─── Helper: get accepted friend IDs ──────────────────────────────────────────
async function getFriendIds(ctx: any, userId: Id<"users">): Promise<Id<"users">[]> {
  const sent = await ctx.db
    .query("connections")
    .withIndex("by_fromId", (q: any) => q.eq("fromId", userId))
    .collect();
  const received = await ctx.db
    .query("connections")
    .withIndex("by_toId", (q: any) => q.eq("toId", userId))
    .collect();
  const ids: Id<"users">[] = [
    ...sent.filter((c: any) => c.status === "accepted").map((c: any) => c.toId),
    ...received.filter((c: any) => c.status === "accepted").map((c: any) => c.fromId),
  ];
  return ids;
}

// ─── Create a story ───────────────────────────────────────────────────────────
export const create = mutation({
  args: {
    type: v.union(v.literal("text"), v.literal("image"), v.literal("video")),
    storageId: v.optional(v.id("_storage")),
    body: v.optional(v.string()),
    backgroundColor: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (!me) throw new Error("Unauthenticated");

    // Resolve URL at creation time to store in the document
    let mediaUrl: string | undefined;
    if (args.storageId) {
      mediaUrl = (await ctx.storage.getUrl(args.storageId)) ?? undefined;
    }

    return ctx.db.insert("stories", {
      authorId: me._id,
      type: args.type,
      mediaUrl,
      storageId: args.storageId,
      body: args.body,
      backgroundColor: args.backgroundColor,
      expiresAt: Date.now() + STORY_DURATION_MS,
      viewerIds: [],
    });
  },
});

// ─── Delete a story ───────────────────────────────────────────────────────────
export const deleteStory = mutation({
  args: { storyId: v.id("stories") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (!me) throw new Error("Unauthenticated");

    const story = await ctx.db.get(args.storyId);
    if (!story || story.authorId !== me._id) throw new Error("Not your story");

    await ctx.db.delete(args.storyId);
    if (story.storageId) {
      await ctx.storage.delete(story.storageId);
    }

    // Also delete all likes for this story
    const likes = await ctx.db
      .query("storyLikes")
      .withIndex("by_storyId", (q) => q.eq("storyId", args.storyId))
      .take(100);
    for (const like of likes) {
      await ctx.db.delete(like._id);
    }
  },
});

// ─── Mark story as seen ───────────────────────────────────────────────────────
export const markSeen = mutation({
  args: { storyId: v.id("stories") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (!me) return;

    const story = await ctx.db.get(args.storyId);
    if (!story) return;
    if (story.viewerIds.includes(me._id)) return;

    await ctx.db.patch(args.storyId, {
      viewerIds: [...story.viewerIds, me._id],
    });
  },
});

// ─── Toggle like ──────────────────────────────────────────────────────────────
export const toggleLike = mutation({
  args: { storyId: v.id("stories") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (!me) throw new Error("Unauthenticated");

    const existing = await ctx.db
      .query("storyLikes")
      .withIndex("by_story_and_user", (q) =>
        q.eq("storyId", args.storyId).eq("userId", me._id)
      )
      .unique();

    if (existing) {
      await ctx.db.delete(existing._id);
      return false;
    } else {
      await ctx.db.insert("storyLikes", {
        storyId: args.storyId,
        userId: me._id,
        createdAt: Date.now(),
      });
      return true;
    }
  },
});

// ─── Get friends' active stories ─────────────────────────────────────────────
export const getFriendsStories = query({
  args: {},
  handler: async (ctx) => {
    const me = await getMe(ctx);
    if (!me) return [];

    const friendIds = await getFriendIds(ctx, me._id);
    const now = Date.now();

    // Fetch active (non-expired) stories for each friend
    const result: any[] = [];

    for (const friendId of friendIds) {
      const stories = await ctx.db
        .query("stories")
        .withIndex("by_authorId", (q) => q.eq("authorId", friendId))
        .take(20);

      const active = stories.filter((s) => s.expiresAt > now);
      if (active.length === 0) continue;

      const author = await ctx.db.get(friendId);
      if (!author) continue;

      // Enrich each story with like count + isSeen + isLiked
      const enriched = await Promise.all(
        active.map(async (story) => {
          const likes = await ctx.db
            .query("storyLikes")
            .withIndex("by_storyId", (q) => q.eq("storyId", story._id))
            .take(500);

          const myLike = await ctx.db
            .query("storyLikes")
            .withIndex("by_story_and_user", (q) =>
              q.eq("storyId", story._id).eq("userId", me._id)
            )
            .unique();

          return {
            ...story,
            likeCount: likes.length,
            isLiked: !!myLike,
            isSeen: story.viewerIds.includes(me._id),
          };
        })
      );

      result.push({
        author,
        stories: enriched,
        hasUnseen: enriched.some((s) => !s.isSeen),
      });
    }

    return result;
  },
});

// ─── Get my own stories ───────────────────────────────────────────────────────
export const getMyStories = query({
  args: {},
  handler: async (ctx) => {
    const me = await getMe(ctx);
    if (!me) return { author: null, stories: [] };

    const now = Date.now();
    const stories = await ctx.db
      .query("stories")
      .withIndex("by_authorId", (q) => q.eq("authorId", me._id))
      .take(20);

    const active = stories.filter((s) => s.expiresAt > now);

    const enriched = await Promise.all(
      active.map(async (story) => {
        const likes = await ctx.db
          .query("storyLikes")
          .withIndex("by_storyId", (q) => q.eq("storyId", story._id))
          .take(500);
        return {
          ...story,
          likeCount: likes.length,
          isLiked: false,
          isSeen: true,
        };
      })
    );

    return { author: me, stories: enriched };
  },
});

// ─── Internal: purge expired stories (called by cron) ─────────────────────────
export const purgeExpired = internalMutation({
  args: {},
  handler: async (ctx) => {
    const now = Date.now();
    const expired = await ctx.db
      .query("stories")
      .withIndex("by_expiresAt", (q) => q.lt("expiresAt", now))
      .take(50);

    for (const story of expired) {
      // Delete likes
      const likes = await ctx.db
        .query("storyLikes")
        .withIndex("by_storyId", (q) => q.eq("storyId", story._id))
        .take(100);
      for (const like of likes) {
        await ctx.db.delete(like._id);
      }
      await ctx.db.delete(story._id);
      if (story.storageId) {
        await ctx.storage.delete(story.storageId);
      }
    }
  },
});

// ─── Get viewers of a specific story ──────────────────────────────────────────
export const getStoryViewers = query({
  args: { storyId: v.id("stories") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (!me) return [];

    const story = await ctx.db.get(args.storyId);
    if (!story || story.authorId !== me._id) return []; // only owner sees viewers

    return Promise.all(
      story.viewerIds.map(async (uid) => await ctx.db.get(uid))
    );
  },
});

// ─── Get likers of a specific story ───────────────────────────────────────────
export const getStoryLikers = query({
  args: { storyId: v.id("stories") },
  handler: async (ctx, args) => {
    const me = await getMe(ctx);
    if (!me) return [];

    const story = await ctx.db.get(args.storyId);
    if (!story || story.authorId !== me._id) return [];

    const likes = await ctx.db
      .query("storyLikes")
      .withIndex("by_storyId", (q) => q.eq("storyId", args.storyId))
      .take(500);

    return Promise.all(likes.map(async (l) => await ctx.db.get(l.userId)));
  },
});

// ─── Get a status map of {userId -> {hasStories, hasUnseen}} for all friends ──
// Used by the chat list to show story rings on avatars.
export const getFriendsStoriesStatus = query({
  args: {},
  handler: async (ctx) => {
    const me = await getMe(ctx);
    if (!me) return {};

    const friendIds = await getFriendIds(ctx, me._id);
    const now = Date.now();
    const result: Record<string, { hasStories: boolean; hasUnseen: boolean }> = {};

    for (const friendId of friendIds) {
      const stories = await ctx.db
        .query("stories")
        .withIndex("by_authorId", (q) => q.eq("authorId", friendId))
        .take(20);

      const active = stories.filter((s) => s.expiresAt > now);
      if (active.length === 0) {
        result[friendId] = { hasStories: false, hasUnseen: false };
        continue;
      }
      const hasUnseen = active.some((s) => !s.viewerIds.includes(me._id));
      result[friendId] = { hasStories: true, hasUnseen };
    }

    return result;
  },
});

