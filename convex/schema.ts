import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  users: defineTable({
    tokenIdentifier: v.string(),
    email: v.optional(v.string()),
    phone: v.optional(v.string()),
    pushToken: v.optional(v.string()),
    name: v.optional(v.string()),
    handle: v.optional(v.string()),          // unique @handle chosen by user
    avatarUrl: v.optional(v.string()),
    about: v.optional(v.string()),
    isOnline: v.boolean(),
    lastSeen: v.number(),
    settings: v.optional(v.object({
      readReceipts: v.boolean(),
      lastSeen: v.boolean(),
    })),
    favoriteUsers: v.optional(v.array(v.id("users"))),
    blockedUsers: v.optional(v.array(v.id("users"))),
    mutedUsers: v.optional(v.array(v.id("users"))),
    archivedConversations: v.optional(v.array(v.id("conversations"))),
    mutedConversations: v.optional(v.array(v.id("conversations"))),
  })
    .index("by_token", ["tokenIdentifier"])
    .index("by_handle", ["handle"]),

  conversations: defineTable({
    memberIds: v.array(v.id("users")),
    lastMessageId: v.optional(v.id("messages")),
    updatedAt: v.number(),
    typingUsers: v.optional(v.array(v.id("users"))),
    isGroup: v.optional(v.boolean()),
    groupName: v.optional(v.string()),
    groupDescription: v.optional(v.string()),
    groupAvatar: v.optional(v.string()),
    adminIds: v.optional(v.array(v.id("users"))),
  }).index("by_updatedAt", ["updatedAt"]),

  messages: defineTable({
    conversationId: v.id("conversations"),
    senderId: v.id("users"),
    body: v.optional(v.string()),
    mediaId: v.optional(v.id("_storage")),
    type: v.string(), // "text" or "image"
    isRead: v.boolean(),
    isDeleted: v.optional(v.boolean()),
    deletedFor: v.optional(v.array(v.id("users"))),
    replyToId: v.optional(v.id("messages")),
    isEdited: v.optional(v.boolean()),
    editedAt: v.optional(v.number()),
  }).index("by_conversationId", ["conversationId"]),

  reports: defineTable({
    reportedUser: v.id("users"),
    reportedBy: v.id("users"),
    reason: v.optional(v.string()),
    createdAt: v.number(),
  }),

  connections: defineTable({
    fromId: v.id("users"),
    toId: v.id("users"),
    status: v.string(),   // "pending" | "accepted"
    createdAt: v.number(),
  })
    .index("by_fromId", ["fromId"])
    .index("by_toId", ["toId"])
    .index("by_pair", ["fromId", "toId"]),

  hypes: defineTable({
    fromId: v.id("users"),
    toId: v.id("users"),
    createdAt: v.number(),
  })
    .index("by_fromId", ["fromId"])
    .index("by_toId", ["toId"])
    .index("by_pair", ["fromId", "toId"]),

  stories: defineTable({
    authorId: v.id("users"),
    type: v.union(v.literal("text"), v.literal("image"), v.literal("video")),
    mediaUrl: v.optional(v.string()),
    storageId: v.optional(v.id("_storage")),
    body: v.optional(v.string()),
    backgroundColor: v.optional(v.string()),
    expiresAt: v.number(),
    viewerIds: v.array(v.id("users")),
  })
    .index("by_authorId", ["authorId"])
    .index("by_expiresAt", ["expiresAt"]),

  storyLikes: defineTable({
    storyId: v.id("stories"),
    userId: v.id("users"),
    createdAt: v.number(),
  })
    .index("by_storyId", ["storyId"])
    .index("by_story_and_user", ["storyId", "userId"]),
});
