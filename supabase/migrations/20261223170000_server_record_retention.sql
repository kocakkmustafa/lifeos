-- L2-140: how long each kind of server record is kept, and the job that removes
-- it on its day. Additive; way back: supabase/rollbacks/20261223170000_server_record_retention.sql
-- The whole table with the records that are not kept here: docs/RECORD_RETENTION.md
--
-- One place for the periods: public.server_record_periods(). The job and the count
-- of overdue rows read them from there; the tests compare both sides of each limit.
--
--   ai_requests        12 months from created_at, once the request is no longer open:
--                      succeeded, released, and 'uncertain' that was closed, matched with
--                      a provider receipt or reviewed. Its receipt and review rows go
--                      with it. An open request is never removed; it closes by itself
--                      ten minutes after admission (20261223120000).
--   deletion_receipts  3 years from the end of the deletion (completed_at), or from the
--                      request when it never ended
--   store_events       until the end of the tenth calendar year after the event
--   mcp_access_log     90 days from the call
--   mcp_snapshots      when the access ends (expired or revoked): nobody can read it any more
--   mcp_tokens         90 days after the access ended; its log goes with it
--
-- What a deleted row cost stays in spend_days (20261223110000): the trigger there counts
-- inserts and updates, never a delete, so the budget of the running day and month and
-- the money totals do not change. The admission counts look back at most 7 days.
--
-- Calendar arithmetic of the job is done in UTC, whatever the session's time zone.
-- The job runs hourly, at most p_max_rows rows of each kind per run, oldest first.
-- A run that stops rolls back as a whole and the next one takes the same rows; what one
-- run cannot take, the next one does. A failing or missing run is seen by its name in
-- the job alarms where they exist (section 7); server_records_overdue() gives the rows
-- past their day for an alarm to read.

-- 1. The periods.
create function public.server_record_periods()
returns table(kind text, keep interval, counted_from text)
language sql immutable set search_path = '' as $$
  values
    ('ai_requests'::text, interval '12 months', 'created_at, once closed'::text),
    ('deletion_receipts', interval '3 years', 'completed_at, else requested_at'),
    ('store_events', interval '10 years', 'end of the calendar year of received_at'),
    ('mcp_access_log', interval '90 days', 'at'),
    ('mcp_snapshots', interval '0', 'end of the access'),
    ('mcp_tokens', interval '90 days', 'end of the access')
$$;
revoke all on function public.server_record_periods() from public, anon, authenticated;
grant execute on function public.server_record_periods() to service_role;

create function public.server_record_period(p_kind text)
returns interval
language sql immutable set search_path = '' as $$
  select p.keep from public.server_record_periods() p where p.kind = p_kind
$$;
revoke all on function public.server_record_period(text) from public, anon, authenticated;
grant execute on function public.server_record_period(text) to service_role;

-- 2. The AI ledger: settled rows of every outcome go after the period, together with
--    their receipt and review rows. Same signature and checks as 20261216200000.
create or replace function public.ai_gateway_purge_expired_requests(
  p_retention interval,
  p_max_rows integer default 5000
) returns integer
language plpgsql security invoker set search_path = '' as $$
declare
  v_cutoff timestamptz;
  v_deleted integer;
begin
  if p_retention is null or p_retention < interval '8 days' then
    raise exception 'retention must be at least 8 days'
      using errcode = '22023';
  end if;
  if p_max_rows is null or p_max_rows < 1 or p_max_rows > 50000 then
    raise exception 'p_max_rows must be between 1 and 50000'
      using errcode = '22023';
  end if;
  v_cutoff := clock_timestamp() - p_retention;
  -- A month counts as 30 days in the comparison above, the subtraction uses calendar
  -- months: the real cutoff is checked as well.
  if v_cutoff > clock_timestamp() - interval '8 days' then
    raise exception 'retention must be at least 8 days'
      using errcode = '22023';
  end if;

  with victims as (
    select r.user_id, r.request_id
      from ai_gateway_private.requests r
     where r.created_at < v_cutoff
       and (r.state in ('succeeded', 'released')
            or (r.state = 'uncertain'
                and (r.closed_at is not null or r.terminal_verified_at is not null
                     or r.quarantined_at is not null)))
     order by r.created_at, r.request_id
     limit p_max_rows
     for update of r skip locked
  )
  delete from ai_gateway_private.requests d
   using victims v
   where d.user_id = v.user_id
     and d.request_id = v.request_id
     -- Read again under the lock: a row is never removed while it is open.
     and d.state <> 'pending'
     and (d.state <> 'uncertain' or d.closed_at is not null
          or d.terminal_verified_at is not null or d.quarantined_at is not null);
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;
comment on function public.ai_gateway_purge_expired_requests(interval, integer) is
  'L2-140: service_role only. Deletes at most p_max_rows AI request rows older than p_retention (>= 8 days, no default) that are no longer open (succeeded, released, or uncertain and closed, matched or reviewed), with their receipt and review rows. Returns the count. The hourly job passes public.server_record_period(''ai_requests'').';

-- 3. The job.
create function public.purge_expired_server_records(p_max_rows integer default 5000)
returns jsonb
language plpgsql security definer set search_path = '' set timezone = 'UTC' as $$
declare
  now_at timestamptz := clock_timestamp();
  ai integer;
  receipts integer;
  events integer;
  log_rows integer;
  snapshots integer;
  tokens integer;
begin
  if p_max_rows is null or p_max_rows < 1 or p_max_rows > 50000 then
    raise exception 'p_max_rows must be between 1 and 50000' using errcode = '22023';
  end if;

  ai := public.ai_gateway_purge_expired_requests(public.server_record_period('ai_requests'), p_max_rows);

  with due as (
    select r.idempotency_key from public.account_deletion_receipts r
     where coalesce(r.completed_at, r.requested_at) < now_at - public.server_record_period('deletion_receipts')
     order by coalesce(r.completed_at, r.requested_at), r.idempotency_key
     limit p_max_rows for update skip locked)
  delete from public.account_deletion_receipts d using due
   where d.idempotency_key = due.idempotency_key;
  get diagnostics receipts = row_count;

  with due as (
    select e.id from public.webhook_events e
     where e.received_at < (date_trunc('year', now_at at time zone 'UTC')
                            - public.server_record_period('store_events')) at time zone 'UTC'
     order by e.received_at, e.id
     limit p_max_rows for update skip locked)
  delete from public.webhook_events d using due where d.id = due.id;
  get diagnostics events = row_count;

  with due as (
    select l.id from mcp_private.access_log l
     where l.at < now_at - public.server_record_period('mcp_access_log')
     order by l.at, l.id
     limit p_max_rows for update skip locked)
  delete from mcp_private.access_log d using due where d.id = due.id;
  get diagnostics log_rows = row_count;

  with due as (
    select s.token_id from mcp_private.snapshots s join mcp_private.tokens t using (token_id)
     where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
           <= now_at - public.server_record_period('mcp_snapshots')
     order by least(t.expires_at, coalesce(t.revoked_at, t.expires_at)), s.token_id
     limit p_max_rows for update of s skip locked)
  delete from mcp_private.snapshots d using due where d.token_id = due.token_id;
  get diagnostics snapshots = row_count;

  with due as (
    select t.token_id from mcp_private.tokens t
     where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
           < now_at - public.server_record_period('mcp_tokens')
     order by least(t.expires_at, coalesce(t.revoked_at, t.expires_at)), t.token_id
     limit p_max_rows for update skip locked)
  delete from mcp_private.tokens d using due where d.token_id = due.token_id;
  get diagnostics tokens = row_count;

  return jsonb_build_object('ai_requests', ai, 'deletion_receipts', receipts, 'store_events', events,
    'mcp_access_log', log_rows, 'mcp_snapshots', snapshots, 'mcp_tokens', tokens);
end;
$$;
revoke all on function public.purge_expired_server_records(integer) from public, anon, authenticated;
grant execute on function public.purge_expired_server_records(integer) to service_role;

-- 4. Rows still there more than p_grace after their day, by kind. An alarm can read this (none does yet);
--    zero everywhere while the job keeps up.
create function public.server_records_overdue(p_grace interval)
returns table(kind text, overdue bigint)
language plpgsql stable security definer set search_path = '' set timezone = 'UTC' as $$
declare
  at_time timestamptz := clock_timestamp() - p_grace;
begin
  if p_grace is null or p_grace < interval '0' then
    raise exception 'p_grace must not be negative' using errcode = '22023';
  end if;
  return query
  select 'ai_requests'::text, count(*) from ai_gateway_private.requests r
   where r.created_at < at_time - public.server_record_period('ai_requests')
     and (r.state in ('succeeded', 'released')
          or (r.state = 'uncertain' and (r.closed_at is not null or r.terminal_verified_at is not null
                                         or r.quarantined_at is not null)))
  union all
  select 'deletion_receipts', count(*) from public.account_deletion_receipts r
   where coalesce(r.completed_at, r.requested_at) < at_time - public.server_record_period('deletion_receipts')
  union all
  select 'store_events', count(*) from public.webhook_events e
   where e.received_at < (date_trunc('year', at_time at time zone 'UTC')
                          - public.server_record_period('store_events')) at time zone 'UTC'
  union all
  select 'mcp_access_log', count(*) from mcp_private.access_log l
   where l.at < at_time - public.server_record_period('mcp_access_log')
  union all
  select 'mcp_snapshots', count(*) from mcp_private.snapshots s join mcp_private.tokens t using (token_id)
   where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
         <= at_time - public.server_record_period('mcp_snapshots')
  union all
  select 'mcp_tokens', count(*) from mcp_private.tokens t
   where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
         < at_time - public.server_record_period('mcp_tokens');
end;
$$;
revoke all on function public.server_records_overdue(interval) from public, anon, authenticated;
grant execute on function public.server_records_overdue(interval) to service_role;

-- 5. From the second reader of L2-114: a slow call that ran into its timeout keeps its
--    time in p95_ms after the row was closed. Only a time that the closing itself wrote
--    is left out: a settlement by the function always comes before the closing time.
create or replace view public.admin_health_summary with (security_invoker = true) as
with w(window_label, span) as (
  values ('24h'::text, interval '24 hours'), ('1h'::text, interval '1 hour')
)
select
  'ai_gateway'::text as source,
  w.window_label,
  count(r.request_id)::bigint as total,
  (count(r.request_id) filter (where r.state = 'succeeded'))::bigint as ok_count,
  null::bigint as denied_403,
  null::bigint as rate_limited_429,
  (count(r.request_id) filter (where r.state in ('uncertain', 'released')))::bigint as server_error_5xx,
  case when count(r.request_id) = 0 then null::numeric
       else round((count(r.request_id) filter (where r.state in ('uncertain', 'released')))::numeric
                  / count(r.request_id), 4) end as error_rate,
  round((percentile_cont(0.95) within group
          (order by extract(epoch from (r.settled_at - r.created_at)) * 1000)
         filter (where r.settled_at is not null
                   and r.settled_at < r.created_at + ai_gateway_private.closing_time()))::numeric, 1) as p95_ms,
  (select p.total_budget_nano_usd - t.spent_nano_usd - t.held_nano_usd
     from ai_gateway_private.policy p, ai_gateway_private.totals t
    where p.singleton and t.singleton)::bigint as remaining_budget_nano_usd
from w
left join ai_gateway_private.requests r on r.created_at >= now() - w.span
group by w.window_label
union all
select
  'mcp'::text,
  w.window_label,
  count(l.id)::bigint,
  (count(l.id) filter (where l.outcome = 'ok'))::bigint,
  (count(l.id) filter (where l.outcome = 'denied'))::bigint,
  (count(l.id) filter (where l.outcome = 'rate_limited'))::bigint,
  (count(l.id) filter (where l.outcome = 'error'))::bigint,
  case when count(l.id) = 0 then null::numeric
       else round((count(l.id) filter (where l.outcome <> 'ok'))::numeric
                  / count(l.id), 4) end,
  null::numeric,
  null::bigint
from w
left join mcp_private.access_log l on l.at >= now() - w.span
group by w.window_label;

-- 6. Hourly, the same pattern as 20261203100000: without pg_cron a notice only, the
--    function stays callable.
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; purge-expired-server-records NOT scheduled.';
    return;
  end if;
  create extension if not exists pg_cron;
  if exists (select 1 from cron.job where jobname = 'purge-expired-server-records') then
    perform cron.unschedule('purge-expired-server-records');
  end if;
  perform cron.schedule('purge-expired-server-records', '41 * * * *',
    $job$select public.purge_expired_server_records();$job$);
end
$$;

-- 7. Watched like the other jobs where the alarms exist already (20261223100000).
do $$
begin
  if to_regclass('ops_private.rules') is not null then
    execute $rules$
      insert into ops_private.rules (kind, subject, limit_time) values
        ('job_late', 'purge-expired-server-records', '3 hours'),
        ('job_stuck', 'purge-expired-server-records', '30 minutes')
      on conflict (kind, subject) do update set active = true, watched_since = now()
    $rules$;
  end if;
end
$$;
