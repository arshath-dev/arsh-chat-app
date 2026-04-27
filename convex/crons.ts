import { cronJobs } from "convex/server";
import { internal } from "./_generated/api";

const crons = cronJobs();

// Purge expired stories every hour
crons.interval(
  "purge expired stories",
  { hours: 1 },
  internal.stories.purgeExpired,
  {}
);

export default crons;
