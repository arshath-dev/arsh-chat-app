import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  users: defineTable({
    tokenIdentifier: v.string(),
    email: v.optional(v.string()),
    phone: v.optional(v.string()),
    pushToken: v.optional(v.string()),
    name: v.optional(v.string()),
    avatarUrl: v.optional(v.string()),
    about: v.optional(v.string()),
    isOnline: v.boolean(),
    lastSeen: v.number(),
    settings: v.optional(v.object({
      readReceipts: v.boolean(),
      lastSeen: v.boolean(),
    })),
  }).index("by_token", ["tokenIdentifier"]),

  conversations: defineTable({
    memberIds: v.array(v.id("users")),
    lastMessageId: v.optional(v.id("messages")),
    updatedAt: v.number(),
    typingUsers: v.optional(v.array(v.id("users"))),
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
  }).index("by_conversationId", ["conversationId"]),
});
