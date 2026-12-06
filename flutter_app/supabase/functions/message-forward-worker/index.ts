import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-forward-worker-secret",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const workerSecret = req.headers.get("x-forward-worker-secret");
    if (workerSecret !== Deno.env.get("WORKER_SECRET")) {
      return new Response("Unauthorized", { status: 401, headers: corsHeaders });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // 1. Claim jobs
    const { data: jobs, error: claimError } = await supabase.rpc("claim_message_forward_jobs", {
      p_batch_size: 10,
    });

    if (claimError) {
      console.error("Error claiming jobs:", claimError);
      return new Response(JSON.stringify({ error: claimError.message }), { status: 500, headers: corsHeaders });
    }

    if (!jobs || jobs.length === 0) {
      return new Response(JSON.stringify({ message: "No jobs to process" }), { headers: corsHeaders });
    }

    // 2. Process each job
    for (const job of jobs) {
      try {
        // Fetch source attachments
        const { data: attachments, error: attError } = await supabase
          .from("message_attachments")
          .select("*")
          .eq("message_id", job.source_message_id)
          .is("deleted_at", null);

        if (attError) throw attError;

        const newStoragePaths: Record<string, string> = {};

        if (attachments && attachments.length > 0) {
          for (const att of attachments) {
            const bucket = att.storage_bucket;
            const sourcePath = att.storage_path;
            
            // Generate new destination path
            // e.g. path: <dest_conv_id>/<user_id>/<uuid>-<original_name>
            const fileExt = att.original_filename?.split('.').pop() || '';
            const newFilename = `${crypto.randomUUID()}.${fileExt}`;
            const destPath = `${job.destination_conversation_id}/${job.requested_by}/${newFilename}`;

            // Copy object
            const { error: copyError } = await supabase.storage.from(bucket).copy(sourcePath, destPath);
            if (copyError) throw copyError;

            let destThumbPath = undefined;
            if (att.thumbnail_path) {
              const thumbExt = att.thumbnail_path.split('.').pop() || 'jpg';
              destThumbPath = `${job.destination_conversation_id}/${job.requested_by}/thumb_${crypto.randomUUID()}.${thumbExt}`;
              const { error: copyThumbError } = await supabase.storage.from(bucket).copy(att.thumbnail_path, destThumbPath);
              if (copyThumbError) throw copyThumbError;
            }

            newStoragePaths[`${att.id}_path`] = destPath;
            if (destThumbPath) {
              newStoragePaths[`${att.id}_thumb`] = destThumbPath;
            }
          }
        }

        // Finalize success
        await supabase.rpc("finalize_media_forward", {
          p_job_id: job.id,
          p_new_storage_paths: newStoragePaths,
          p_error_code: null,
        });

      } catch (err: any) {
        console.error(`Job ${job.id} failed:`, err);
        // Finalize failure
        await supabase.rpc("finalize_media_forward", {
          p_job_id: job.id,
          p_new_storage_paths: {},
          p_error_code: err.message || "Unknown error",
        });
      }
    }

    return new Response(JSON.stringify({ processed: jobs.length }), { headers: corsHeaders });
  } catch (error: any) {
    console.error("Worker error:", error);
    return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: corsHeaders });
  }
});
