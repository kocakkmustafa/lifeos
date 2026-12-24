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
--   ownerless_purchases  a store purchase row without an owner (public.subscriptions with
--                      user_id null), once it ended: the same period as store_events,
--                      counted from its end, the latest of expires_at,
--                      grace_period_expires_at, last_notification_at and updated_at. Ended
--                      means expired, or cancelled once its paid time is over (the end
--                      counts from expires_at), refunded or revoked. A running one (active,
--                      in_grace_period, on_hold, paused) and a lifetime purchase (period
--                      'lifetime' or a product id ending in '.lifetime') that was not
--                      refunded or revoked are never removed. A Google lifetime purchase is
--                      not removed at all yet: its late restore relies on the stored refund
--                      until L2-181 asks Play's order (docs/RECORD_RETENTION.md).
--   mcp_access_log     90 days from the call
--   mcp_snapshots      one minute after the access ended (expired or revoked): nobody can
--                      read it any more, and a code exchange that began in time has finished
--   mcp_tokens         90 days after the access ended, once its log shows no call of the last
--                      90 days (a refused call after the end keeps it); its log goes with it.
--                      A token that ran out and was never revoked ends at its expiry.
--                      This is the only job that removes ended external access.
--   cron_run_details   the run log of pg_cron (cron.job_run_details), 30 days from the end
--                      of a run (its start when it has no end); the newest run and the newest
--                      successful run of every job always stay, because the job alarms read
--                      them (20261223100000). Nothing else prunes it: with four jobs every
--                      five minutes and two hourly it gains about 1,200 rows a day,
--                      roughly 440,000 rows in a year, and every alarm check reads it without
--                      an index on the job. A row with neither start nor end stays.
--
-- What a deleted row cost stays in spend_days (20261223110000): the trigger there counts
-- inserts and updates, never a delete, so the budget of the running day and month and
-- the money totals do not change. The admission counts look back at most 7 days.
--
-- Calendar arithmetic of the job is done in UTC, whatever the session's time zone.
-- The job runs hourly, at most p_max_rows rows of each kind per run, oldest first.
-- A run that stops rolls back as a whole and the next one takes the same rows; what one
-- run cannot take, the next one does. A failing or missing run is seen by its name in
-- the job alarms (section 7); server_records_overdue() gives the rows
-- past their day to the alarm of section 7.

-- 1. The periods.
create function public.server_record_periods()
returns table(kind text, keep interval, counted_from text)
language sql immutable set search_path = '' as $$
  -- The period of the store records is written once: a store event and the store state of
  -- an ended purchase without an owner are kept alike.
  with store(keep) as (values (interval '10 years'))
  select v.kind, v.keep, v.counted_from from (values
    ('ai_requests'::text, interval '12 months', 'created_at, once closed'::text),
    ('deletion_receipts', interval '3 years', 'completed_at, else requested_at'),
    ('store_events', (select st.keep from store st), 'end of the calendar year of received_at'),
    ('ownerless_purchases', (select st.keep from store st),
     'end of the calendar year in which the purchase ended (latest of expires_at, grace_period_expires_at, last_notification_at, updated_at)'),
    ('mcp_access_log', interval '90 days', 'at'),
    ('mcp_snapshots', interval '1 minute', 'end of the access'),
    ('mcp_tokens', interval '90 days', 'end of the access, and the last logged call'),
    ('cron_run_details', interval '30 days', 'end_time, else start_time; never the newest or newest successful run of a job')
  ) as v(kind, keep, counted_from)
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
  purchases integer;
  purchases_before timestamptz;
  log_rows integer;
  snapshots integer;
  tokens integer;
  token_ids text[];
  cron_runs integer := 0;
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

  -- A purchase without an owner, once it ended; never a running one, never a lifetime one
  -- that was not refunded or revoked.
  purchases_before := (date_trunc('year', now_at at time zone 'UTC')
                       - public.server_record_period('ownerless_purchases')) at time zone 'UTC';
  with due as (
    select s.id from public.subscriptions s
     where s.user_id is null
       and (s.status in ('refunded', 'revoked')
            or (s.status in ('expired', 'cancelled')
                and s.period <> 'lifetime' and s.product_id not like '%.lifetime'))
       and not (s.store = 'google' and (s.period = 'lifetime' or s.product_id like '%.lifetime'))
       and greatest(s.expires_at, s.grace_period_expires_at, s.last_notification_at, s.updated_at) < purchases_before
     order by greatest(s.expires_at, s.grace_period_expires_at, s.last_notification_at, s.updated_at), s.id
     limit p_max_rows for update skip locked)
  delete from public.subscriptions d using due
   where d.id = due.id
     -- Read again under the lock: still without an owner, still ended, still over its day.
     -- Not reachable by a test: the row is locked from the selection on and nothing can
     -- change it in between; kept as a guard like the recheck of the AI requests.
     and d.user_id is null
     and (d.status in ('refunded', 'revoked')
          or (d.status in ('expired', 'cancelled')
              and d.period <> 'lifetime' and d.product_id not like '%.lifetime'))
     and not (d.store = 'google' and (d.period = 'lifetime' or d.product_id like '%.lifetime'))
     and greatest(d.expires_at, d.grace_period_expires_at, d.last_notification_at, d.updated_at) < purchases_before;
  get diagnostics purchases = row_count;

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

  -- A token whose log still shows a call of the last 90 days stays, with that log.
  -- First the due tokens are locked; the delete is a new statement and reads the log again,
  -- so a call logged after the selection began keeps its token. A call logged after the
  -- lock waits for it (the log row locks its token) and then fails on the foreign key.
  select coalesce(array_agg(x.token_id), '{}') into token_ids from (
    select t.token_id from mcp_private.tokens t
     where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
           < now_at - public.server_record_period('mcp_tokens')
       and not exists (select 1 from mcp_private.access_log l
                        where l.token_id = t.token_id
                          and l.at >= now_at - public.server_record_period('mcp_tokens'))
     order by least(t.expires_at, coalesce(t.revoked_at, t.expires_at)), t.token_id
     limit p_max_rows for update skip locked) x;
  delete from mcp_private.tokens d
   where d.token_id = any(token_ids)
     and not exists (select 1 from mcp_private.access_log l
                     where l.token_id = d.token_id
                       and l.at >= now_at - public.server_record_period('mcp_tokens'));
  get diagnostics tokens = row_count;

  -- The run log of pg_cron. Without pg_cron there is none (0). Where the owner of this
  -- function may not delete there, or may not even look into its schema, the other kinds
  -- still go and the answer says null; the rows stay, so the count of overdue rows shows them
  -- to the alarm, or says null where it cannot see all of them, and the alarm opens. Where the row policy of pg_cron binds the owner (it shows a role that may
  -- not bypass it only the runs under its own user name), the rights alone would let it prune
  -- those few and answer a number: refused the same way. The lookup of the table is inside
  -- the block: without the right on the schema the lookup itself is refused.
  begin
    if pg_catalog.to_regclass('cron.job_run_details') is not null then
      if pg_catalog.row_security_active('cron.job_run_details') then
        raise exception 'row security binds the owner' using errcode = '42501';
      end if;
      with keep as (
        select max(k.runid) as runid from cron.job_run_details k group by k.jobid
        union
        select max(k.runid) from cron.job_run_details k where k.status = 'succeeded' group by k.jobid),
      due as (
        select d.runid from cron.job_run_details d
         where coalesce(d.end_time, d.start_time) < now_at - public.server_record_period('cron_run_details')
           and d.runid not in (select keep.runid from keep)
         order by coalesce(d.end_time, d.start_time), d.runid
         limit p_max_rows for update skip locked)
      delete from cron.job_run_details d using due where d.runid = due.runid;
      get diagnostics cron_runs = row_count;
    end if;
  exception when insufficient_privilege then
    -- Worded without the statement itself: unconditional_write_contract.sql also reads
    -- quoted text, as a statement that might be run.
    raise warning 'purge_expired_server_records: no right to prune the pg_cron run log';
    cron_runs := null;
  end;

  return jsonb_build_object('ai_requests', ai, 'deletion_receipts', receipts, 'store_events', events,
    'ownerless_purchases', purchases, 'mcp_access_log', log_rows, 'mcp_snapshots', snapshots, 'mcp_tokens', tokens,
    'cron_run_details', cron_runs);
end;
$$;
revoke all on function public.purge_expired_server_records(integer) from public, anon, authenticated;
grant execute on function public.purge_expired_server_records(integer) to service_role;

-- 4. Rows still there more than p_grace after their day, by kind. The alarm of section 7 reads it;
--    zero everywhere while the job keeps up. The kinds with a dot count the rows that go WITH
--    those rows (receipt and review rows of the AI requests, log rows and snapshots of the
--    tokens). Only the mcp_tokens ones can repeat a row: every mcp_tokens.snapshots row is
--    also in mcp_snapshots, and a log row older than 90 days is in both
--    mcp_tokens.access_log and mcp_access_log. The answer of the job counts the rows of the
--    kinds without a dot only.
create function public.server_records_overdue(p_grace interval)
returns table(kind text, overdue bigint)
language plpgsql stable security definer set search_path = '' set timezone = 'UTC' as $$
declare
  at_time timestamptz := clock_timestamp() - p_grace;
  cron_overdue bigint := 0;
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
  select 'ai_requests.receipts', count(*) from ai_gateway_private.terminal_receipts x
    join ai_gateway_private.requests r using (user_id, request_id)
   where r.created_at < at_time - public.server_record_period('ai_requests')
     and (r.state in ('succeeded', 'released')
          or (r.state = 'uncertain' and (r.closed_at is not null or r.terminal_verified_at is not null
                                         or r.quarantined_at is not null)))
  union all
  select 'ai_requests.reviews', count(*) from ai_gateway_private.manual_reviews x
    join ai_gateway_private.requests r using (user_id, request_id)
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
  select 'ownerless_purchases', count(*) from public.subscriptions p
   where p.user_id is null
     and (p.status in ('refunded', 'revoked')
          or (p.status in ('expired', 'cancelled')
              and p.period <> 'lifetime' and p.product_id not like '%.lifetime'))
     and not (p.store = 'google' and (p.period = 'lifetime' or p.product_id like '%.lifetime'))
     and greatest(p.expires_at, p.grace_period_expires_at, p.last_notification_at, p.updated_at)
         < (date_trunc('year', at_time at time zone 'UTC')
            - public.server_record_period('ownerless_purchases')) at time zone 'UTC'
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
         < at_time - public.server_record_period('mcp_tokens')
     and not exists (select 1 from mcp_private.access_log l
                      where l.token_id = t.token_id and l.at >= at_time - public.server_record_period('mcp_tokens'))
  union all
  select 'mcp_tokens.access_log', count(*) from mcp_private.access_log x join mcp_private.tokens t using (token_id)
   where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
         < at_time - public.server_record_period('mcp_tokens')
     and not exists (select 1 from mcp_private.access_log l
                      where l.token_id = t.token_id and l.at >= at_time - public.server_record_period('mcp_tokens'))
  union all
  select 'mcp_tokens.snapshots', count(*) from mcp_private.snapshots x join mcp_private.tokens t using (token_id)
   where least(t.expires_at, coalesce(t.revoked_at, t.expires_at))
         < at_time - public.server_record_period('mcp_tokens')
     and not exists (select 1 from mcp_private.access_log l
                      where l.token_id = t.token_id and l.at >= at_time - public.server_record_period('mcp_tokens'));
  -- The run log of pg_cron: 0 without pg_cron. Null where the owner of this function cannot
  -- see every row of it: no right on its schema or table, or the row policy of pg_cron, which
  -- shows a role that may not bypass it only the runs under its own user name (a count would
  -- then look clean). The alarm reads null as not clean.
  begin
    if pg_catalog.to_regclass('cron.job_run_details') is null then
      cron_overdue := 0;
    elsif pg_catalog.row_security_active('cron.job_run_details') then
      cron_overdue := null;
    else
      select count(*) into cron_overdue from cron.job_run_details d
       where coalesce(d.end_time, d.start_time) < at_time - public.server_record_period('cron_run_details')
         and d.runid not in (select max(k.runid) from cron.job_run_details k group by k.jobid
                             union
                             select max(k.runid) from cron.job_run_details k where k.status = 'succeeded'
                              group by k.jobid);
    end if;
  exception when insufficient_privilege then
    cron_overdue := null;
  end;
  return query select 'cron_run_details'::text, cron_overdue;
end;
$$;
revoke all on function public.server_records_overdue(interval) from public, anon, authenticated;
grant execute on function public.server_records_overdue(interval) to service_role;

-- 5. p95_ms: a slow call that ran into its timeout keeps its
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

-- 7. Watched like the other jobs (20261223100000): late, stuck, and rows past their day.
--    ops_private.measure as in 20261223100000 with one more branch, for the rule
--    retention_overdue/server-records. Its rights stay as they are.
insert into ops_private.rules (kind, subject, limit_time, limit_count, active) values
  ('job_late', 'purge-expired-server-records', '3 hours', null, true),
  ('job_stuck', 'purge-expired-server-records', '30 minutes', null, true),
  -- The time is what the hourly job may be behind, on top of the period itself.
  ('retention_overdue', 'server-records', '3 hours', 1, true)
on conflict (kind, subject) do update set active = true, watched_since = now();

create or replace function ops_private.measure(r ops_private.rules, out firing boolean, out amount bigint, out mark text)
language plpgsql security definer set search_path = '' as $$
declare
  since timestamptz;
  begun timestamptz;
  known boolean;
  unknown boolean;
begin
  firing := false;
  amount := 0;
  if not r.active then return; end if;

  if r.kind in ('job_late', 'job_stuck') then
    known := false;
    if pg_catalog.to_regclass('cron.job') is not null then
      select true into known from cron.job j where j.jobname = r.subject and j.active;
      known := coalesce(known, false);
      select max(d.end_time) into since
        from cron.job_run_details d join cron.job j using (jobid)
       where j.jobname = r.subject and d.status = 'succeeded';
      -- The newest run only: an older one that a crash left open is over.
      select case when d.status in ('starting', 'running', 'connecting', 'sending') then d.start_time end into begun
        from cron.job_run_details d join cron.job j using (jobid)
       where j.jobname = r.subject order by d.runid desc limit 1;
    end if;
    if r.kind = 'job_stuck' then
      firing := coalesce(begun < now() - r.limit_time, false);
      amount := coalesce(extract(epoch from now() - begun) / 60, 0)::bigint;
    else
      since := greatest(since, r.watched_since);
      -- A job that is gone or switched off will not run: no need to wait.
      firing := not known or since < now() - r.limit_time;
      amount := (extract(epoch from now() - since) / 60)::bigint;
    end if;

  elsif r.kind = 'backup_late' then
    select greatest(b.finished_at, r.watched_since) into since from ops_private.backup_state b;
    since := coalesce(since, r.watched_since);
    firing := since < now() - r.limit_time;
    amount := (extract(epoch from now() - since) / 3600)::bigint;

  elsif r.kind = 'retention_overdue' and r.subject = 'sync-pairing-sessions' then
    -- The two periods of purge_sync_pairing_sessions().
    select count(*) into amount from public.sync_pairing_sessions s
     where s.expires_at < now() - interval '7 days' - r.limit_time
        or (s.expires_at < now() - r.limit_time and s.approved_at is not null and s.consumed_at is null);
    firing := amount >= r.limit_count;

  elsif r.kind = 'retention_overdue' and r.subject = 'server-records' then
    -- Rows past their day by more than the hourly job may be behind (20261223170000);
    -- the kinds with a dot are rows that go with others and are not counted twice.
    -- Rows that were overdue before the job was there are its first work, not an alarm:
    -- the job has the time of the rule after watched_since to catch up.
    -- A kind its count cannot see (null) is not clean: the alarm opens.
    if now() < r.watched_since + r.limit_time then return; end if;
    select coalesce(sum(o.overdue), 0), coalesce(bool_or(o.overdue is null), false) into amount, unknown
      from public.server_records_overdue(r.limit_time) o
     where o.kind not like '%.%';
    firing := amount >= r.limit_count or unknown;

  elsif r.kind = 'access_refused' then
    select coalesce(sum(c.calls), 0) into amount from ops_private.refused_calls c
     where c.subject = r.subject and c.slot > now() - r.limit_time;
    firing := amount >= r.limit_count;

  elsif r.kind = 'access_rights_changed' then
    select count(*), pg_catalog.md5(string_agg(c.change || c.line, '|' order by c.line, c.change))
      into amount, mark from ops_private.rights_changed() c;
    firing := amount >= r.limit_count;

  elsif r.kind = 'budget_used' and r.subject = 'stopped' then
    -- The gateway itself takes nothing more: it stopped, or one more request does
    -- not fit into its total.
    select count(*) into amount from ai_gateway_private.totals t, ai_gateway_private.policy p
     where t.singleton and p.singleton
       and (t.admission_stopped or t.held_nano_usd + t.spent_nano_usd
         + ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens) > p.total_budget_nano_usd);
    -- Its budget for the day or the month comes with a later migration
    -- (20261223110000), reckoned the same way. Its noted level stays for the whole period, also when
    -- there is room again, so it is not asked.
    if amount = 0 and pg_catalog.to_regprocedure('public.ai_gateway_budget_status()') is not null then
      execute 'select count(*) from (select 1 from public.ai_gateway_budget_status() s, ai_gateway_private.policy p
        where p.singleton and s.used_nano_usd + ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)
          > s.budget_nano_usd limit 1) x' into amount;
    end if;
    firing := amount >= r.limit_count;

  elsif r.kind = 'budget_used' then
    select floor(case when r.subject like 'day-%' then s.day_nano_usd * 100.0 / w.ai_day_nano_usd
                      else s.month_nano_usd * 100.0 / w.ai_month_nano_usd end)::bigint
      into amount from ops_private.watcher w, ops_private.budget_spent((now() at time zone 'UTC')::date) s;
    if amount is null then
      raise exception 'watch_budget() was not called: nothing to compare with' using errcode = '55000';
    end if;
    firing := amount >= r.limit_count;

  elsif r.kind = 'mail_failing' then
    -- Its own notice does not count: it can only leave once the mail works.
    select count(*), min(n.created_at) into amount, since
      from ops_private.notices n join ops_private.alarms a on a.id = n.alarm_id
     where n.sent_at is null and a.kind <> 'mail_failing';
    -- What was found before the mail was switched on waits since then.
    select greatest(since, w.mail_on_since) < now() - r.limit_time and since is not null
           or coalesce(w.last_daily_at < now() - interval '25 hours', w.mail_on_since < now() - r.limit_time)
      into firing from ops_private.watcher w;
    firing := coalesce(firing, false);

  else
    raise exception 'no measure for this rule' using errcode = '0A000';
  end if;
end
$$;
