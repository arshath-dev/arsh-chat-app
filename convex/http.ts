import { httpRouter } from "convex/server";
import { httpAction } from "./_generated/server";
import { internal } from "./_generated/api";

const http = httpRouter();

// ─────────────────────────────────────────────
// POST /otp/send
// Body: { phone: "919876543210" }
// ─────────────────────────────────────────────
http.route({
  path: "/otp/send",
  method: "POST",
  handler: httpAction(async (_ctx, req) => {
    const { phone } = await req.json();
    if (!phone) {
      return new Response(JSON.stringify({ error: "phone required" }), { status: 400 });
    }

    const widgetId = process.env.MSG91_WIDGET_ID!;
    const authToken = process.env.MSG91_AUTH_TOKEN!;

    const response = await fetch("https://api.msg91.com/api/v5/widget/sendOtp", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        authkey: authToken,
      },
      body: JSON.stringify({ identifier: phone, widgetId }),
    });

    const data = await response.json() as any;

    if (!response.ok || data.type === "error") {
      return new Response(
        JSON.stringify({ error: data.message || "Failed to send OTP" }),
        { status: 400 }
      );
    }

    const reqId = data.request_id ?? data.data?.request_id ?? null;

    return new Response(
      JSON.stringify({ success: true, reqId }),
      { status: 200 }
    );
  }),
});

// ─────────────────────────────────────────────
// POST /otp/verify
// Body: { reqId: string, otp: string, phone: string }
// ─────────────────────────────────────────────
http.route({
  path: "/otp/verify",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const { reqId, otp, phone } = await req.json();
    if (!reqId || !otp || !phone) {
      return new Response(JSON.stringify({ error: "reqId, otp and phone required" }), { status: 400 });
    }

    const authToken = process.env.MSG91_AUTH_TOKEN!;

    const response = await fetch("https://api.msg91.com/api/v5/widget/verifyOtp", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        authkey: authToken,
      },
      body: JSON.stringify({ reqId, otp }),
    });

    const data = await response.json() as any;

    if (!response.ok || data.type === "error") {
      return new Response(
        JSON.stringify({ error: data.message || "Invalid OTP" }),
        { status: 400 }
      );
    }

    // Sign JWT in a Node.js action (jose requires Node.js runtime)
    const token: string = await ctx.runAction(internal.phoneAuth.signPhoneJwt, { phone });

    // Upsert user record in Convex DB
    await ctx.runMutation(internal.users.storePhoneUser, { phone });

    return new Response(JSON.stringify({ success: true, token }), { status: 200 });
  }),
});

// ─────────────────────────────────────────────
// GET /.well-known/openid-configuration
// Required by Convex custom JWT provider discovery
// ─────────────────────────────────────────────
http.route({
  path: "/.well-known/openid-configuration",
  method: "GET",
  handler: httpAction(async (_ctx, _req) => {
    const issuer = process.env.CONVEX_SITE_URL!;
    return new Response(
      JSON.stringify({
        issuer,
        jwks_uri: `${issuer}/.well-known/jwks.json`,
      }),
      { headers: { "Content-Type": "application/json" } }
    );
  }),
});

// ─────────────────────────────────────────────
// GET /.well-known/jwks.json
// Exposes the symmetric secret as a JWK for Convex to verify our JWTs
// ─────────────────────────────────────────────
http.route({
  path: "/.well-known/jwks.json",
  method: "GET",
  handler: httpAction(async (_ctx, _req) => {
    const secret = process.env.PHONE_JWT_SECRET!;
    const keyBytes = new TextEncoder().encode(secret);
    // Base64url-encode the raw bytes
    const b64 = btoa(String.fromCharCode(...keyBytes))
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=/g, "");

    const jwks = {
      keys: [{ kty: "oct", use: "sig", alg: "HS256", k: b64 }],
    };

    return new Response(JSON.stringify(jwks), {
      headers: { "Content-Type": "application/json" },
    });
  }),
});

export default http;
