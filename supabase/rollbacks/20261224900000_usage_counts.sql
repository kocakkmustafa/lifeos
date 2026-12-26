-- Way back of 20261224900000_usage_counts.sql (L2-220 part a).
-- The marks go with their table. Decisions of the purpose 'usage_count' stay as proof of
-- what a person chose; the purpose list is checked again only for new rows (not valid).
begin;
drop trigger usage_marks_follow_consent on ai_gateway_private.consent_decisions;
drop function ai_gateway_private.usage_marks_follow_consent();
drop function ai_gateway_private.usage_first_month(date);
drop function public.usage_mark(uuid, text, date);
drop function ai_gateway_private.usage_mark_fits(text, date, date);

-- The bodies of 20261224500000 and 20261224300000: the job forgets the kind before its
-- table goes.
create or replace function public.server_record_periods()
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
    ('cron_run_details', interval '30 days', 'end_time, else start_time; never the newest or newest successful run of a job'),
    ('used_trials', interval '12 months', 'gone_at: the last trial request while the account lives, then its removal')
  ) as v(kind, keep, counted_from)
$$;

create or replace function public.purge_expired_server_records(p_max_rows integer default 5000)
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
  trials integer;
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

  with due as (
    select u.key_hash from ai_gateway_private.used_trials u
     where u.gone_at < now_at - public.server_record_period('used_trials')
     order by u.gone_at, u.key_hash
     limit p_max_rows for update skip locked)
  delete from ai_gateway_private.used_trials d using due where d.key_hash = due.key_hash;
  get diagnostics trials = row_count;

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
    'cron_run_details', cron_runs, 'used_trials', trials);
end;
$$;

create or replace function public.server_records_overdue(p_grace interval)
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
  return query
  select 'used_trials'::text, count(*) from ai_gateway_private.used_trials u
   where u.gone_at < at_time - public.server_record_period('used_trials');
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

drop table ai_gateway_private.usage_marks;

create or replace function ai_gateway_private.consent_is_current(p_purpose text, p_text text, p_scope integer)
returns boolean language sql immutable set search_path = '' as $$
  select (p_purpose, p_text, p_scope) in (
    ('ai_transfer', 'ai-text-v2', 1),
    ('health', 'health-v1', 1),
    ('crash_report', 'crash-v1', 1),
    ('external_access', 'external-v1', 1)
  );
$$;
alter table ai_gateway_private.consent_decisions
  drop constraint consent_decisions_purpose_check;
alter table ai_gateway_private.consent_decisions
  add constraint consent_decisions_purpose_check
  check (purpose in ('ai_transfer', 'health', 'crash_report', 'external_access')) not valid;
commit;
