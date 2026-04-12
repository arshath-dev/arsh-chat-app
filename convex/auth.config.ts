export default {
  providers: [
    // Primary: Clerk (email OTP)
    {
      domain: process.env.CLERK_FRONTEND_API_URL,
      applicationID: "convex",
    },
    // Secondary: Custom phone JWT (issued after MSG91 OTP verification)
    {
      domain: process.env.CONVEX_SITE_URL,
      applicationID: "chatapp-phone",
    },
  ],
};
