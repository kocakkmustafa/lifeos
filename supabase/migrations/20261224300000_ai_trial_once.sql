-- L2-117: the free AI trial is given once per person, also when an account is removed
-- and a new one is opened with the same address or the same Apple or Google sign-in.
-- Additive; way back: supabase/rollbacks/20261224300000_ai_trial_once.sql
--
-- What is kept, and only when the removed account had used its trial (an AI request was
-- admitted under the trial and not released): one row per sign-in of that account, holding
--   key_hash  SHA-256 of a secret key and the sign-in: the address (lower case, without a
--             "+" part in the name, and for gmail.com and googlemail.com without dots in the
--             name), and each outside sign-in as provider and its subject;
--   gone_at   when the account was removed.
-- No address, no account id, nothing else. The secret key is drawn here at random, lives
-- only in this database and is readable by no API role: without it a row cannot be matched
-- to an address. The rows are kept 12 months from gone_at (server_record_periods
-- 'used_trials') and removed by the hourly job purge-expired-server-records.
--
-- Effect: an account whose address or outside sign-in matches a row of the last 12 months
-- gets no free trial; the gateway answers entitlement_required as after a used trial.
-- Everything else stays open to it: sign-in, entries, sync, purchase, and the paid AI.
-- An account that never used its trial leaves no row. The removal of an account never
-- fails because of this step: an error here is logged as a warning and nothing is kept.

-- 1. The secret key and the kept rows. No API role has any right on them.
create table ai_gateway_private.trial_key_secret (
  singleton boolean primary key default true check (singleton),
  secret bytea not null check (octet_length(secret) >= 32)
);
-- Three random version 4 identifiers: 366 random bits from the server's strong source.
insert into ai_gateway_private.trial_key_secret(secret)
  values (pg_catalog.uuid_send(gen_random_uuid()) || pg_catalog.uuid_send(gen_random_uuid())
          || pg_catalog.uuid_send(gen_random_uuid()));

create table ai_gateway_private.used_trials (
  key_hash bytea primary key check (octet_length(key_hash) = 32),
  gone_at timestamptz not null
);
create index used_trials_gone_at on ai_gateway_private.used_trials(gone_at);

alter table ai_gateway_private.trial_key_secret enable row level security;
alter table ai_gateway_private.used_trials enable row level security;
revoke all on ai_gateway_private.trial_key_secret, ai_gateway_private.used_trials
  from public, anon, authenticated, service_role;

-- 2. The keys of one account.
create function ai_gateway_private.trial_address(p_email text) returns text
language sql immutable set search_path = '' as $$
  select case when x.domain in ('gmail.com', 'googlemail.com')
              then pg_catalog.replace(x.name, '.', '') || '@gmail.com'
              else x.name || '@' || x.domain end
    from (select pg_catalog.split_part(pg_catalog.split_part(a.address, '@', 1), '+', 1) as name,
                 pg_catalog.split_part(a.address, '@', 2) as domain
            from (select pg_catalog.lower(pg_catalog.btrim(p_email)) as address) a) x
$$;
revoke all on function ai_gateway_private.trial_address(text) from public, anon, authenticated, service_role;

create function ai_gateway_private.trial_keys(p_user uuid) returns bytea[]
language sql stable security definer set search_path = '' as $$
  with signins(v) as (
    select 'address:' || ai_gateway_private.trial_address(u.email)
      from auth.users u
     where u.id = p_user and pg_catalog.btrim(coalesce(u.email, '')) like '_%@_%'
    union
    -- The address and phone sign-ins carry the account id, which a new account never has.
    select 'signin:' || i.provider || ':' || i.provider_id
      from auth.identities i
     where i.user_id = p_user and i.provider not in ('email', 'phone', 'anonymous')
       and coalesce(i.provider_id, '') <> '')
  select coalesce(pg_catalog.array_agg(pg_catalog.sha256(k.secret || pg_catalog.convert_to(s.v, 'UTF8'))), '{}')
    from signins s cross join ai_gateway_private.trial_key_secret k
   where k.singleton
$$;
revoke all on function ai_gateway_private.trial_keys(uuid) from public, anon, authenticated, service_role;

-- Called by ai_gateway_reserve, which runs with the rights of service_role.
create function ai_gateway_private.trial_used_before(p_user uuid, p_at timestamptz) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from ai_gateway_private.used_trials u
                  where u.key_hash = any(ai_gateway_private.trial_keys(p_user))
                    and u.gone_at >= p_at - public.server_record_period('used_trials'))
$$;
revoke all on function ai_gateway_private.trial_used_before(uuid, timestamptz) from public, anon, authenticated;
grant execute on function ai_gateway_private.trial_used_before(uuid, timestamptz) to service_role;

-- 3. At the removal of an account. BEFORE: its requests and sign-ins are still there
--    (they go with the account by their foreign keys).
create or replace function ai_gateway_private.remember_used_trial() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  hours integer;
begin
  if old.is_anonymous then return old; end if;
  begin
    select p.trial_hours into hours from ai_gateway_private.policy p where p.singleton;
    if exists (select 1 from ai_gateway_private.requests r
                where r.user_id = old.id and r.state <> 'released'
                  and (r.plan = 'trial'
                       -- Rows from before the plan column: inside the trial time of the account.
                       or (r.plan is null and r.created_at < old.created_at
                           + pg_catalog.make_interval(hours => coalesce(hours, 24))))) then
      if not exists (select 1 from ai_gateway_private.trial_key_secret k where k.singleton) then
        raise warning 'remember_used_trial: no key, nothing kept';
      end if;
      insert into ai_gateway_private.used_trials(key_hash, gone_at)
        select distinct k, pg_catalog.clock_timestamp()
          from pg_catalog.unnest(ai_gateway_private.trial_keys(old.id)) k
      on conflict (key_hash) do update set gone_at = excluded.gone_at;
    end if;
  exception when others then
    raise warning 'remember_used_trial: nothing kept (%)', sqlstate;
  end;
  return old;
end;
$$;
revoke all on function ai_gateway_private.remember_used_trial() from public, anon, authenticated, service_role;

-- A way back where postgres could not drop the trigger leaves it in place (see there).
do $$
begin
  if not exists (select 1 from pg_catalog.pg_trigger g
                  where g.tgrelid = 'auth.users'::regclass and g.tgname = 'remember_used_trial') then
    create trigger remember_used_trial before delete on auth.users
      for each row execute function ai_gateway_private.remember_used_trial();
  end if;
end
$$;

-- 4. Admission: the body of 20261223120000; new is only the check at the start of the trial.
create or replace function public.ai_gateway_reserve(
  p_user uuid, p_session uuid, p_request uuid, p_digest text, p_version uuid, p_task text,
  p_background boolean default false
) returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  p ai_gateway_private.policy%rowtype;
  r ai_gateway_private.requests%rowtype;
  t ai_gateway_private.totals%rowtype;
  at_time timestamptz;
  day_start timestamptz;
  account_created timestamptz;
  trial_end timestamptz;
  paid_production boolean;
  paid_sandbox boolean;
  open_since timestamptz;
  v_plan text;
  reserve_cost bigint;
begin
  select * into p from ai_gateway_private.policy where singleton for update;
  if not found then return jsonb_build_object('outcome','disabled'); end if;
  -- Time and live ownership are sampled AFTER any lock wait.
  at_time := clock_timestamp();
  -- What waited too long is closed first: its hold is not in the way of anybody.
  open_since := at_time - ai_gateway_private.closing_time();
  perform ai_gateway_private.close_open_requests();
  day_start := date_trunc('day', at_time at time zone 'UTC') at time zone 'UTC';
  select u.created_at into account_created from auth.sessions s
    join auth.users u on u.id = s.user_id
    where s.id = p_session and s.user_id = p_user and u.is_anonymous = false;
  if not found then return jsonb_build_object('outcome','unauthorized'); end if;
  select * into r from ai_gateway_private.requests where user_id=p_user and request_id=p_request;
  if found then
    if r.digest <> p_digest then return jsonb_build_object('outcome','idempotency_conflict'); end if;
    return jsonb_build_object('outcome',r.state);
  end if;
  if not p.enabled or p.version <> p_version or p_digest !~ '^[a-f0-9]{64}$' or
    p_task is null or p_task not in ('journal_extract','metrics_extract','ask','narrative_extract') then
    return jsonb_build_object('outcome','disabled');
  end if;
  select coalesce(bool_or(s.environment='Production'),false),
         coalesce(bool_or(s.environment='Sandbox'),false)
    into paid_production, paid_sandbox
    from public.subscriptions s where s.user_id=p_user
      and s.environment in ('Production','Sandbox')
      and ((s.tier='plus' and p_task in ('journal_extract','narrative_extract','ask') and
        s.product_id in ('com.mustafakaankocak.lifeos.plus.monthly','com.mustafakaankocak.lifeos.plus.yearly')) or
        (s.tier='pro' and s.product_id in ('lifeos.premium.monthly','lifeos.premium.yearly',
          'com.mustafakaankocak.lifeos.pro.monthly','com.mustafakaankocak.lifeos.pro.yearly',
          'com.mustafakaankocak.lifeos.pro.lifetime')))
      and ((s.status='active' and s.product_id='com.mustafakaankocak.lifeos.pro.lifetime' and s.expires_at is null) or
        (s.status in ('active','cancelled') and s.expires_at>at_time) or
        (s.status='in_grace_period' and
          greatest(s.expires_at,s.grace_period_expires_at)>at_time));
  if paid_production then
    v_plan := 'paid';
  elsif paid_sandbox then
    v_plan := 'paid_sandbox';
  else
    -- The trial is given once per sign-in, also to a new account of the same person.
    if ai_gateway_private.trial_used_before(p_user, at_time) then
      return jsonb_build_object('outcome','entitlement_required');
    end if;
    trial_end := account_created + make_interval(hours => p.trial_hours);
    if at_time >= trial_end or
      (select count(*) from ai_gateway_private.requests
        where user_id=p_user and created_at >= account_created
          and created_at < trial_end and state <> 'released') >= p.trial_requests then
      return jsonb_build_object('outcome','entitlement_required');
    end if;
    v_plan := 'trial';
  end if;
  if exists(select 1 from ai_gateway_private.requests where user_id=p_user and
    state='uncertain' and terminal_verified_at is null and quarantined_at is null and created_at > open_since) then
    return jsonb_build_object('outcome','review_required');
  end if;
  if exists(select 1 from ai_gateway_private.requests where user_id=p_user and digest=p_digest and
    state='uncertain' and terminal_verified_at is null and created_at > open_since) then
    return jsonb_build_object('outcome','request_not_retryable');
  end if;
  select * into t from ai_gateway_private.totals where singleton for update;
  if not found then return jsonb_build_object('outcome','disabled'); end if;
  if (select count(*) from ai_gateway_private.requests
      where user_id=p_user and created_at >= day_start and state <> 'released'
        -- What somebody tried before buying does not eat the bought allowance.
        and (v_plan = 'trial' or coalesce(plan,'paid') = v_plan)) >= p.daily_requests then
    return jsonb_build_object('outcome','daily_limit');
  end if;
  -- What never reached the paid call does not count above, but it is not endless.
  if (select count(*) from ai_gateway_private.requests
      where user_id=p_user and created_at >= day_start and state = 'released'
        and (v_plan = 'trial' or coalesce(plan,'paid') = v_plan)) >= 3 * p.daily_requests then
    return jsonb_build_object('outcome','daily_limit');
  end if;
  if (select count(*) from ai_gateway_private.requests where user_id=p_user and
      created_at >= at_time - interval '60 seconds') >= p.requests_per_minute then
    return jsonb_build_object('outcome','rate_limit');
  end if;
  if (select count(*) from ai_gateway_private.requests
      where user_id=p_user and state in ('pending','uncertain') and terminal_verified_at is null and quarantined_at is null
        and created_at > open_since) >= p.concurrent_requests then
    return jsonb_build_object('outcome','concurrent_limit');
  end if;
  if t.admission_stopped then return jsonb_build_object('outcome','budget_overrun');end if;
  -- LIFE-011: global ceiling counts only rows that can really be in flight:
  -- state 'pending' and younger than the maximum request lifetime (420 s, see
  -- header). 'uncertain' rows are excluded (their user is stopped by
  -- review_required above). Sandbox / production split (LIFE-256) is kept.
  if v_plan = 'paid_sandbox' then
    if (select count(*) from ai_gateway_private.requests where state = 'pending' and
        created_at > at_time - interval '420 seconds' and
        terminal_verified_at is null and quarantined_at is null and plan = 'paid_sandbox')>=p.global_concurrent_requests then
      return jsonb_build_object('outcome','concurrent_limit');end if;
  else
    if (select count(*) from ai_gateway_private.requests where state = 'pending' and
        created_at > at_time - interval '420 seconds' and
        terminal_verified_at is null and quarantined_at is null and plan is distinct from 'paid_sandbox')>=p.global_concurrent_requests then
      return jsonb_build_object('outcome','concurrent_limit');end if;
    -- Trials fill at most half of the places (one when there is only one).
    if v_plan = 'trial' and (select count(*) from ai_gateway_private.requests where state = 'pending' and
        created_at > at_time - interval '420 seconds' and
        terminal_verified_at is null and quarantined_at is null and plan = 'trial')>=greatest(1,p.global_concurrent_requests/2) then
      return jsonb_build_object('outcome','concurrent_limit');end if;
  end if;
  reserve_cost := ai_gateway_private.estimated_reserve(to_jsonb(p),p.max_input_estimate_tokens);
  if reserve_cost <= 0 or (p.total_budget_nano_usd is not null and
      t.held_nano_usd+t.spent_nano_usd+reserve_cost > p.total_budget_nano_usd) then
    return jsonb_build_object('outcome','budget_limit');
  end if;
  if p_background is distinct from false and not ai_gateway_private.budget_room('background', at_time) then
    return jsonb_build_object('outcome','background_paused');
  end if;
  if not ai_gateway_private.budget_room(v_plan, at_time) then
    return jsonb_build_object('outcome','budget_limit');
  end if;
  insert into ai_gateway_private.requests(user_id,session_id,request_id,digest,policy_version,task,
    billing_snapshot,reserved_nano_usd,created_at,plan)
    values(p_user,p_session,p_request,p_digest,p.version,p_task,to_jsonb(p)-'singleton',reserve_cost,at_time,v_plan)
    returning * into r;
  update ai_gateway_private.totals set held_nano_usd=held_nano_usd+reserve_cost where singleton;
  return jsonb_build_object('outcome','reserved','lease',r.lease,'plan',v_plan);
end;
$$;

-- 5. The retention job learns the kind used_trials (bodies of 20261223170000; new are the
--    row of the period, the block of the job and the count of overdue rows).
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
    ('used_trials', interval '12 months', 'gone_at, the removal of the account')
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

-- The account removal leaves no row from here on; the trial is again given per account.
