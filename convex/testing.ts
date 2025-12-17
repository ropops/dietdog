import { mutation } from "./_generated/server";

export const populateFlowers = mutation({
    args: {},
    handler: async (ctx) => {
        const flowers = [
            "Rose",
            "Tulip",
            "Sunflower",
            "Daisy",
            "Lily",
        ];

        for (const flow_name of flowers) {
            await ctx.db.insert("testing_flowers", { flow_name });
        }
        return "Populated 5 flowers!";
    },
});
