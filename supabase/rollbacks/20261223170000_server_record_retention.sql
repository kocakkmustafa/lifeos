-- Way back of 20261223170000_server_record_retention.sql (L2-140).
-- Order of the ways back: this one runs BEFORE the way back of
-- 20261223120000_ai_gateway_open_requests_close.sql (L2-114). The functions of this
-- migration read requests.closed_at, which that way back drops. In the other order this
-- way back fails: its view reads closed_at.
-- Rows the job removed do not come back; they are only in a backup taken before.
-- After this, nothing removes the AI ledger except the manual purge of succeeded rows
-- (as in 20261216200000), and deletion receipts, store events, ended store purchases
-- without an owner and ended MCP access stay without a time limit again (this job is the
-- only one that removes ended external access), and the run log of pg_cron grows again. The texts must
-- then not name these periods. Dropping the four functions below also drops the kind
-- ownerless_purchases and the counts of the rows that go with others; nothing else of
-- it exists.
begin;
do $$
begin
  if to_regclass('cron.job') is not null then
    if exists (select 1 from cron.job where jobname = 'purge-expired-server-records') then
      perform cron.unschedule('purge-expired-server-records');
    end if;
  end if;
end
$$;
-- The three rules are switched off and not deleted, as in the way back of 20261223140000:
-- an alarm of theirs that is open then ends by itself, and the measure below returns at
-- once for a rule that is off.
update ops_private.rules set active = false
 where (kind in ('job_late', 'job_stuck') and subject = 'purge-expired-server-records')
    or (kind = 'retention_overdue' and subject = 'server-records');

-- ops_private.measure as in 20261223100000, before server_records_overdue goes.
create or replace function ops_private.measure(r ops_private.rules, out firing boolean, out amount bigint, out mark text)
language plpgsql security definer set search_path = '' as $$
declare
  since timestamptz;
  begun timestamptz;
  known boolean;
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
drop function public.server_records_overdue(interval);
drop function public.purge_expired_server_records(integer);

-- The view as in 20261223120000.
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
         filter (where r.settled_at is not null and r.closed_at is null))::numeric, 1) as p95_ms,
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

-- The purge as in 20261216200000.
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
  -- The interval comparison above counts a month as 30 days, while the
  -- subtraction uses calendar months: check the real cutoff as well
  -- (e.g. '-1 year 368 days' compares as 8 days but cuts only ~2 days back).
  if v_cutoff > clock_timestamp() - interval '8 days' then
    raise exception 'retention must be at least 8 days'
      using errcode = '22023';
  end if;

  with victims as (
    select r.user_id, r.request_id
      from ai_gateway_private.requests r
     where r.state = 'succeeded'
       and r.created_at < v_cutoff
       and not exists (select 1 from ai_gateway_private.terminal_receipts t
                        where t.user_id = r.user_id and t.request_id = r.request_id)
       and not exists (select 1 from ai_gateway_private.manual_reviews m
                        where m.user_id = r.user_id and m.request_id = r.request_id)
     order by r.created_at, r.request_id
     limit p_max_rows
     for update of r skip locked
  )
  delete from ai_gateway_private.requests d
   using victims v
   where d.user_id = v.user_id
     and d.request_id = v.request_id
     and d.state = 'succeeded';
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

comment on function public.ai_gateway_purge_expired_requests(interval, integer) is
  'LIFE-097: service_role only. Deletes at most p_max_rows succeeded AI request rows older than p_retention (>= 8 days, no default), without receipt/review rows. Returns the count. Not scheduled here.';

drop function public.server_record_period(text);
drop function public.server_record_periods();
commit;
