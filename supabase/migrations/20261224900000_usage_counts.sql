-- L2-220 part a: the first month, counted only for a person who chose it.
-- Additive; way back: supabase/rollbacks/20261224900000_usage_counts.sql
--
-- The question: does a new person reach a first entry of their own, and do they come
-- back on day 1, 7 and 30? Four marks answer it, nothing else:
--   first_entry  the first record the person confirmed on the device
--   day_1        the app was opened on the day after it
--   day_7        ... on one of the days 7 to 13 after it
--   day_30       ... on one of the days 30 to 36 after it
-- A mark carries the week of the first entry (its Monday) and the day it arrived: no content,
-- no kind of record, no amount, no time of day, no device, no version. The phone works
-- the marks out itself and sends each at most once.
--
-- Only with consent: a fifth purpose, 'usage_count', recorded like the four others
-- (20261223030000). Off unless the person turned it on; without it the server keeps no
-- mark. Taken back: the trigger below removes every mark of the account in the same
-- transaction, and the phone sends nothing more. The account removed: its marks go with it.
-- Marks are kept 90 days from their arrival (server_record_periods, the hourly job).
--
-- Counted is only who allowed it by the day of the first entry (the phone decides that),
-- on a new account: later consents would bring only people who came back.
--
-- The report (usage_first_month) gives counts per week, never a rate, only for a week that
-- is final, and leaves out every number that describes fewer than 10 people. Nobody but the
-- owner of the database may run it.

-- 0. Behind a long transaction this gives up instead of holding up consents and sign-ins.
select pg_catalog.set_config('lock_timeout', '10s', true);

-- 1. The fifth purpose.
alter table ai_gateway_private.consent_decisions
  drop constraint consent_decisions_purpose_check;
alter table ai_gateway_private.consent_decisions
  add constraint consent_decisions_purpose_check
  check (purpose in ('ai_transfer', 'health', 'crash_report', 'external_access', 'usage_count'));

-- Must equal ConsentPurpose in lib/domain/consent/consent.dart
-- (test/core/privacy/consent_server_record_test.dart).
create or replace function ai_gateway_private.consent_is_current(p_purpose text, p_text text, p_scope integer)
returns boolean language sql immutable set search_path = '' as $$
  select (p_purpose, p_text, p_scope) in (
    ('ai_transfer', 'ai-text-v2', 1),
    ('health', 'health-v1', 1),
    ('crash_report', 'crash-v1', 1),
    ('external_access', 'external-v1', 1),
    ('usage_count', 'usage-v1', 1)
  );
$$;
revoke all on function ai_gateway_private.consent_is_current(text, text, integer)
  from public, anon, authenticated, service_role;

-- 2. The marks. One row per account and mark.
create table ai_gateway_private.usage_marks (
  user_id uuid not null references auth.users(id) on delete cascade,
  event text not null check (event in ('first_entry', 'day_1', 'day_7', 'day_30')),
  cohort_week date not null check (extract(isodow from cohort_week) = 1),
  -- The day of arrival (UTC), no time of day.
  recorded_at timestamptz not null default pg_catalog.date_trunc('day', pg_catalog.now(), 'UTC')
    check (recorded_at = pg_catalog.date_trunc('day', recorded_at, 'UTC')),
  primary key (user_id, event)
);
create index usage_marks_recorded_at on ai_gateway_private.usage_marks(recorded_at);
alter table ai_gateway_private.usage_marks enable row level security;
revoke all on ai_gateway_private.usage_marks from public, anon, authenticated, service_role;

-- 3. The phone sends one mark. Answers 'counted' (also when it was there already),
--    'already' (first_entry only: a lost answer, or another phone of the account counts),
--    'consent_required', 'not_new', 'no_first_entry' or 'too_early'; nothing is stored then.
--    The days are judged by usage_mark_fits, apart from the clock:
--    a mark arrives until 57 days after the Monday of its week (see 5), and a phone a day ahead of us
--    (its time zone) is still in it.
create function ai_gateway_private.usage_mark_fits(p_event text, p_cohort_week date, p_today date)
returns text language sql immutable set search_path = '' as $$
  select case
    when d.after_days is null or p_cohort_week is null
      or extract(isodow from p_cohort_week) <> 1
      or p_cohort_week > p_today + 1 or p_cohort_week < p_today - 57 then 'invalid_mark'
    -- The earliest first entry of the week is its Monday.
    when d.after_days > 0 and p_today < p_cohort_week + d.after_days - 1 then 'too_early'
    else 'fits' end
  from (select case p_event when 'first_entry' then 0 when 'day_1' then 1
                            when 'day_7' then 7 when 'day_30' then 30 end as after_days) d;
$$;
revoke all on function ai_gateway_private.usage_mark_fits(text, date, date)
  from public, anon, authenticated, service_role;

create function public.usage_mark(p_account uuid, p_event text, p_cohort_week date)
returns text language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  fits text;
begin
  if uid is null or not exists (
    select 1 from auth.users u where u.id = uid and u.is_anonymous = false
  ) then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_account is distinct from uid then
    raise exception 'wrong_account' using errcode = '42501';
  end if;
  fits := ai_gateway_private.usage_mark_fits(p_event, p_cohort_week, (pg_catalog.now() at time zone 'UTC')::date);
  if fits = 'invalid_mark' then
    raise exception 'invalid_mark' using errcode = '22023';
  end if;
  -- A withdrawal of the same account waits for this, or this sees it.
  perform ai_gateway_private.consent_lock(uid);
  -- Taken back once, on any phone: never counted again, also after a new consent.
  if not ai_gateway_private.consent_active(uid, 'usage_count')
    or exists (select 1 from ai_gateway_private.consent_decisions d
                where d.user_id = uid and d.purpose = 'usage_count' and not d.granted) then
    return 'consent_required';
  end if;
  if p_event <> 'first_entry' then
    if not exists (select 1 from ai_gateway_private.usage_marks m
                    where m.user_id = uid and m.event = 'first_entry'
                      and m.cohort_week = p_cohort_week) then
      return 'no_first_entry';
    end if;
    if fits = 'too_early' then
      return 'too_early';
    end if;
  end if;
  if p_event = 'first_entry' then
    -- An account older than the week before is no new person (a new phone, a new install).
    if exists (select 1 from auth.users u where u.id = uid
                and (u.created_at at time zone 'UTC')::date < p_cohort_week - 7) then
      return 'not_new';
    end if;
    if exists (select 1 from ai_gateway_private.usage_marks m
                where m.user_id = uid and m.event = 'first_entry') then
      return 'already';
    end if;
  end if;
  insert into ai_gateway_private.usage_marks(user_id, event, cohort_week)
  values (uid, p_event, p_cohort_week)
  on conflict (user_id, event) do nothing;
  return 'counted';
end;
$$;
revoke all on function public.usage_mark(uuid, text, date) from public, anon, service_role;
grant execute on function public.usage_mark(uuid, text, date) to authenticated;

-- 4. Taken back, or a grant for an old text: the marks of the account go at once.
create function ai_gateway_private.usage_marks_follow_consent() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  -- A withdrawal and a new consent can arrive in one call: the withdrawal counts.
  if not new.granted or not ai_gateway_private.consent_active(new.user_id, 'usage_count') then
    delete from ai_gateway_private.usage_marks where user_id = new.user_id;
  end if;
  return null;
end;
$$;
revoke all on function ai_gateway_private.usage_marks_follow_consent()
  from public, anon, authenticated, service_role;
create trigger usage_marks_follow_consent
  after insert on ai_gateway_private.consent_decisions
  for each row when (new.purpose = 'usage_count')
  execute function ai_gateway_private.usage_marks_follow_consent();

-- 5. The report, for the owner of the database only. p_today is the day it is read for.
--    Lines:
--      'agreed'  people: accounts whose consent is on today. Among them are phones that never
--                count (in use before, or closed), so it is no denominator of a week. Left
--                out while fewer than 10 of them are outside the weeks shown.
--      'cohort'  one line per week of first entries: people (first_entry: the denominator),
--                day_1, day_7, day_30
--    A week is final 58 days after its Monday: its last first entry (6), the last day a phone
--    still sends (50), a day of time zone (1); usage_mark takes nothing for it later. Before
--    that it shows nothing ('week still open'). From day 89 on its first marks reach their
--    period and go: 'over', no number. Write a week down once in between: a withdrawal or a
--    removed account lowers it afterwards.
--    It says who came back among those with a first entry, not how many new people never
--    reached one: nothing is known of them.
--    A number is left out (null) when it describes fewer than 10 people, and also when fewer
--    than 10 of the week are NOT in it: the difference would tell as much. The note names
--    both alike as 'small group'. Who was asked is not counted: a refusal is never sent; the
--    store's figure of new installs is read beside it, never mixed into it.
create function ai_gateway_private.usage_first_month(
  p_today date default (pg_catalog.now() at time zone 'UTC')::date)
returns table(line text, cohort_week date, people bigint, day_1 bigint, day_7 bigint,
              day_30 bigint, note text)
language sql stable set search_path = '' as $$
  with agreed as (
    select count(*) as n from (
      select distinct d.user_id from ai_gateway_private.consent_decisions d
       where d.purpose = 'usage_count'
         and ai_gateway_private.consent_active(d.user_id, 'usage_count')) a),
  weeks as (
    select m.cohort_week,
           count(*) filter (where m.event = 'first_entry') as people,
           count(*) filter (where m.event = 'day_1') as d1,
           count(*) filter (where m.event = 'day_7') as d7,
           count(*) filter (where m.event = 'day_30') as d30
      from ai_gateway_private.usage_marks m group by m.cohort_week),
  judged as (
    select w.*,
           case when p_today < w.cohort_week + 58 then 'week still open'
                when p_today >= w.cohort_week + 89 then 'over'
                when w.people < 10 then 'small group' end as closed,
           w.d1 >= 10 and w.people - w.d1 >= 10 as show_1,
           w.d7 >= 10 and w.people - w.d7 >= 10 as show_7,
           w.d30 >= 10 and w.people - w.d30 >= 10 as show_30
      from weeks w)
  select 'agreed'::text, null::date, case when a.n - s.shown >= 10 then a.n end,
         null::bigint, null::bigint, null::bigint,
         case when a.n - s.shown >= 10 then '' else 'small group; ' end
           || 'asked is not counted; includes phones that never count'
    from agreed a
    cross join (select coalesce(sum(j.people) filter (where j.closed is null), 0) as shown from judged j) s
  union all
  select 'cohort', j.cohort_week,
         case when j.closed is null then j.people end,
         case when j.closed is null and j.show_1 then j.d1 end,
         case when j.closed is null and j.show_7 then j.d7 end,
         case when j.closed is null and j.show_30 then j.d30 end,
         coalesce(j.closed, pg_catalog.concat_ws('; ',
           case when not j.show_1 then 'day 1 small group' end,
           case when not j.show_7 then 'day 7 small group' end,
           case when not j.show_30 then 'day 30 small group' end))
    from judged j
  order by 1, 2;
$$;
revoke all on function ai_gateway_private.usage_first_month(date)
  from public, anon, authenticated, service_role;

-- 6. The retention job learns the kind usage_marks (bodies of 20261224500000 and
--    20261224300000; new are the row of the period, the block of the job and the count of
--    overdue rows).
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
    ('used_trials', interval '12 months', 'gone_at: the last trial request while the account lives, then its removal'),
    ('usage_marks', interval '90 days', 'recorded_at')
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
  marks integer;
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

  with due as (
    select m.user_id, m.event from ai_gateway_private.usage_marks m
     where m.recorded_at < now_at - public.server_record_period('usage_marks')
     order by m.recorded_at, m.user_id, m.event
     limit p_max_rows for update skip locked)
  delete from ai_gateway_private.usage_marks d using due
   where d.user_id = due.user_id and d.event = due.event;
  get diagnostics marks = row_count;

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
    'cron_run_details', cron_runs, 'used_trials', trials,
    'usage_marks', marks);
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
  return query
  select 'usage_marks'::text, count(*) from ai_gateway_private.usage_marks m
   where m.recorded_at < at_time - public.server_record_period('usage_marks');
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
