-- L2-168: the read-only copy and its keys go when the access ends.
-- Way back: supabase/rollbacks/20261224710000_mcp_copy_end.sql
--
-- Before this, an ended access left two things behind on the server:
-- the sealed copy for up to an hour (the hourly purge takes it one minute after
-- the end), and the wrapped key of a code nobody redeemed until the next
-- approval of the same account, else until the 90-day purge of the token row.
-- mcp_resolve already refuses an ended access; this removes what is left.
--
-- 1. mcp_private.end_ended_copies(): every access that ended (its time ran out,
--    or it was revoked) loses its copy and its wrapped key in one statement
--    pair. An unredeemed code whose time ran out is closed (revoked_at) with
--    it, as mcp_authorize already does for the account that approves. The
--    token row itself stays for its log (90 days, 20261223170000).
--    Only its owner runs it (the job); no client role, not the server key.
-- 2. A job every minute, so nothing outlives the end by more than a minute.
-- 3. Watched like the other jobs (late, stuck).

create function mcp_private.end_ended_copies(out keys integer, out copies integer)
language plpgsql set search_path = '' as $$
begin
  -- The same rows mcp_authorize closes for one account, now for all.
  -- A row another statement holds (a code exchange, an approval, a deletion)
  -- is passed over and taken at the next run: no lock order to cross.
  with due as (
    select token_id from mcp_private.tokens
     where wrapped_key is not null and (revoked_at is not null or expires_at <= now())
     for update skip locked)
  update mcp_private.tokens t set revoked_at = coalesce(t.revoked_at, now()), wrapped_key = null
    from due where t.token_id = due.token_id;
  get diagnostics keys = row_count;
  delete from mcp_private.snapshots s using mcp_private.tokens t
   -- An unredeemed code counts only once closed above: one held by an exchange
   -- was passed over and may get new time; it is taken at the next run.
   where s.token_id = t.token_id
     and (t.revoked_at is not null or (t.redeemed_at is not null and t.expires_at <= now()));
  get diagnostics copies = row_count;
end $$;
revoke all on function mcp_private.end_ended_copies()
  from public, anon, authenticated, service_role;

-- The same schedule pattern as 20261223120000: without pg_cron a notice only;
-- the copy is then still refused by mcp_resolve, and goes with a revocation or
-- the next approval of the account (the hourly purge needs pg_cron too).
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; mcp-end-ended-copies NOT scheduled.';
    return;
  end if;
  create extension if not exists pg_cron;
  if exists (select 1 from cron.job where jobname = 'mcp-end-ended-copies') then
    perform cron.unschedule('mcp-end-ended-copies');
  end if;
  perform cron.schedule('mcp-end-ended-copies', '* * * * *',
    $job$select mcp_private.end_ended_copies();$job$);
end
$$;

insert into ops_private.rules (kind, subject, limit_time) values
  ('job_late', 'mcp-end-ended-copies', '10 minutes'),
  ('job_stuck', 'mcp-end-ended-copies', '5 minutes')
on conflict (kind, subject) do update set active = true, watched_since = now();
