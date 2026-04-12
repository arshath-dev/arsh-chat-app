"use node";
import { internalAction } from "./_generated/server";
import { v } from "convex/values";
import { SignJWT } from "jose";

/**
 * Signs a JWT for a verified phone user.
 * Must live in a separate file because "use node" cannot be in http.ts.
 */
export const signPhoneJwt = internalAction({
  args: { phone: v.string() },
  handler: async (_ctx, { phone }): Promise<string> => {
    const secret = new TextEncoder().encode(process.env.PHONE_JWT_SECRET!);
    const issuer = process.env.CONVEX_SITE_URL!;

    return new SignJWT({
      sub: `phone:${phone}`,
      phone,
      aud: "chatapp-phone",
    })
      .setProtectedHeader({ alg: "HS256" })
      .setIssuedAt()
      .setIssuer(issuer)
      .setExpirationTime("30d")
      .sign(secret);
  },
});
