import { mutation, action } from "./_generated/server";
import { api } from "./_generated/api";
import { v } from "convex/values";

/**
 * Mutation to store or update user after successful auth.
 */
export const storeUser = mutation({
    args: {
        tokenIdentifier: v.string(),
        name: v.optional(v.string()),
        email: v.optional(v.string()),
    },
    handler: async (ctx, args) => {
        const existing = await ctx.db
            .query("users")
            .withIndex("by_token", (q) => q.eq("tokenIdentifier", args.tokenIdentifier))
            .first();

        if (existing) {
            return existing._id;
        }

        return await ctx.db.insert("users", {
            tokenIdentifier: args.tokenIdentifier,
            name: args.name,
            email: args.email,
        });
    },
});

/**
 * Action to verify Apple Token.
 * In a real app, you would use a library to verify the JWT signature against Apple's keys.
 * For this 'Simple Job' initial setup, we will trust the client passed identifier 
 * (WARNING: Use proper verification for production).
 */
export const signInWithApple = action({
    args: {
        token: v.string(), // The identityToken from Apple
        // We might also pass the user identifier directly for this simple version
        userIdentifier: v.optional(v.string()),
        name: v.optional(v.string()),
        email: v.optional(v.string()),
    },
    handler: async (ctx, args) => {
        // TODO: Verify `args.token` with Apple's public keys.
        // For now, we simulate success and store the user.

        // In a real flow, you extract the 'sub' (subject) from the decoded token.
        // Here we assume the client might pass it, or we use the token as ID for demo.
        const effectiveId = args.userIdentifier || "simulation_id_" + args.token.slice(0, 10);

        // Call mutation to store user
        await ctx.runMutation(api.auth.storeUser, {
            tokenIdentifier: effectiveId,
            name: args.name,
            email: args.email
        });

        return effectiveId;
    },
});

export const signInWithGoogle = action({
    args: {
        token: v.string(), // The ID Token from Google
        userIdentifier: v.optional(v.string()),
        name: v.optional(v.string()),
        email: v.optional(v.string()),
    },
    handler: async (ctx, args) => {
        // TODO: Verify `args.token` using a library or Google API if strict security is needed.
        // For now, we simulate success and store the user.

        const effectiveId = args.userIdentifier || "google_" + args.token.slice(0, 10);

        await ctx.runMutation(api.auth.storeUser, {
            tokenIdentifier: effectiveId,
            name: args.name,
            email: args.email
        });

        return effectiveId;
    },
});
