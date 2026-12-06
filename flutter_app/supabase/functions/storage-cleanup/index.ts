import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const SUPABASE_URL = Deno.env.get('SUPABASE_URL') || '';
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || '';
const WORKER_SECRET = Deno.env.get('CLEANUP_WORKER_SECRET') || '';

serve(async (req) => {
  if (req.method !== 'POST') {
    return new Response('Method Not Allowed', { status: 405 });
  }

  const workerSecretHeader = req.headers.get('x-cleanup-worker-secret');
  if (workerSecretHeader !== WORKER_SECRET) {
    return new Response('Unauthorized', { status: 401 });
  }

  const supabaseAdmin = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { autoRefreshToken: false, persistSession: false }
  });

  try {
    // 1. Claim a batch of up to 20 jobs
    const { data: jobs, error: claimError } = await supabaseAdmin.rpc('claim_storage_cleanup_jobs', { p_batch_size: 20 });
    
    if (claimError) {
      console.error('Error claiming jobs:', claimError);
      return new Response(JSON.stringify({ error: claimError.message }), { status: 500, headers: { 'Content-Type': 'application/json' } });
    }

    if (!jobs || jobs.length === 0) {
      return new Response(JSON.stringify({ message: 'No pending jobs' }), { status: 200, headers: { 'Content-Type': 'application/json' } });
    }

    console.log(`Processing ${jobs.length} cleanup jobs`);

    for (const job of jobs) {
      try {
        // Validation check (double safety)
        if (job.bucket_name !== 'chat-media') {
            throw new Error(`Invalid bucket: ${job.bucket_name}`);
        }

        // Delete from Storage
        const pathsToDelete = [job.storage_path];
        if (job.thumbnail_path) pathsToDelete.push(job.thumbnail_path);

        const { error: storageError } = await supabaseAdmin.storage.from(job.bucket_name).remove(pathsToDelete);
        
        // We consider an object already missing as a success in this context
        if (storageError && !storageError.message.includes('not found')) {
            throw storageError;
        }

        // Mark completed
        await supabaseAdmin.from('storage_cleanup_jobs')
            .update({ status: 'completed' })
            .eq('id', job.id);
            
      } catch (err: any) {
        console.error(`Error processing job ${job.id}:`, err);
        
        const nextAttempt = new Date();
        const retryCount = job.attempt_count + 1;
        // Exponential backoff
        nextAttempt.setMinutes(nextAttempt.getMinutes() + Math.pow(2, retryCount));
        
        await supabaseAdmin.from('storage_cleanup_jobs')
            .update({ 
                status: retryCount >= 5 ? 'failed' : 'pending',
                next_attempt_at: nextAttempt.toISOString(),
                last_error_code: err.message || 'unknown_error'
            })
            .eq('id', job.id);
      }
    }

    return new Response(JSON.stringify({ processed: jobs.length }), { status: 200, headers: { 'Content-Type': 'application/json' } });

  } catch (err: any) {
    console.error('Unexpected error in worker:', err);
    return new Response(JSON.stringify({ error: err.message }), { status: 500, headers: { 'Content-Type': 'application/json' } });
  }
});
