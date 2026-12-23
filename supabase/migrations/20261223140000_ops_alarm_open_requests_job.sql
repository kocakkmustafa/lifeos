-- L2-148: the job that closes open AI requests (20261223120000) is watched too.
-- After that migration: before it the job does not exist and would count as late.
-- Way back: supabase/rollbacks/20261223140000_ops_alarm_open_requests_job.sql.
insert into ops_private.rules (kind, subject, limit_time) values
  ('job_late', 'ai-gateway-close-open-requests', '20 minutes'),
  ('job_stuck', 'ai-gateway-close-open-requests', '10 minutes')
on conflict (kind, subject) do update set active = true, watched_since = now();
