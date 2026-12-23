-- L2-113: one money budget a day and a month, and a fair share of it.
-- Additive; way back: supabase/rollbacks/20261223110000_ai_gateway_budget.sql
--
-- The limit per account and the budget are checked and taken in one step: every
-- admission holds the single policy row until its transaction ends, so the next
-- one counts what this one has taken (supabase/local/ai_gateway_races.py).
--
-- WHAT COUNTS AS ONE REQUEST: an admitted request, whatever came of it, because
-- the provider may have charged for it. Not counted: what was refused before
-- admission, a repeat with the same id, and a request that ended before the
-- paid call could start (state 'released', section 4).
--
-- Budget: the UTC day and the UTC month in which a request was admitted. An open
-- request counts with its whole reserve, a settled one with its cost.
--   from 70 %  a note in budget_alerts, nothing else changes
--   at 90 %    no background work and no trial or store-test request
--   at 100 %   no request at all; one that no longer fits is refused
-- Trials and store tests together never take more than unpaid_budget_percent,
-- trials alone never more than three quarters of that.

-- 1. The amounts. The limit of requests per account a day is daily_requests of
--    this row and nothing else; the app shows the same number
--    (lib/core/config/ai_limits.dart, compared by test/core/config/ai_limits_test.dart).
alter table ai_gateway_private.policy
  add column daily_budget_nano_usd bigint
    check (daily_budget_nano_usd between 1 and 1000000000000),
  add column monthly_budget_nano_usd bigint
    check (monthly_budget_nano_usd between 1 and 10000000000000),
  add column unpaid_budget_percent integer not null default 20
    check (unpaid_budget_percent between 0 and 90);
-- Small amounts to start with (1 and 10 US dollars). The operator sets the real ones
-- in this row; they are not kept in the repository.
update ai_gateway_private.policy
  set daily_requests = 20,
      daily_budget_nano_usd = 1000000000,
      monthly_budget_nano_usd = 10000000000,
      -- Of a single place a trial would shut out everybody who pays.
      global_concurrent_requests = greatest(global_concurrent_requests, 2)
  where singleton;
alter table ai_gateway_private.policy add constraint enabled_policy_has_budget
  check (not enabled or (daily_budget_nano_usd is not null and monthly_budget_nano_usd is not null));

-- 2. What each day has used. Kept by a trigger, so every way to admit, reprice or
--    settle is counted. Rows of requests may go (a deleted account, the clean-up);
--    what they cost stays here.
create table ai_gateway_private.spend_days (
  day date primary key,
  used_nano_usd bigint not null,
  unpaid_nano_usd bigint not null
);
create table ai_gateway_private.budget_alerts (
  period text not null check (period in ('day', 'month')),
  period_start date not null,
  level integer not null check (level in (70, 90, 100)),
  used_nano_usd bigint not null,
  budget_nano_usd bigint not null,
  noted_at timestamptz not null default clock_timestamp(),
  primary key (period, period_start, level)
);
alter table ai_gateway_private.spend_days enable row level security;
alter table ai_gateway_private.budget_alerts enable row level security;
revoke all on ai_gateway_private.spend_days, ai_gateway_private.budget_alerts
  from public, anon, authenticated, service_role;

insert into ai_gateway_private.spend_days (day, used_nano_usd, unpaid_nano_usd)
select (r.created_at at time zone 'UTC')::date,
       sum(coalesce(r.cost_nano_usd, r.reserved_nano_usd)),
       coalesce(sum(coalesce(r.cost_nano_usd, r.reserved_nano_usd))
         filter (where r.plan in ('trial', 'paid_sandbox')), 0)
  from ai_gateway_private.requests r
 group by 1;

create function ai_gateway_private.count_spend() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  amount bigint;
begin
  if tg_op = 'UPDATE' then
    amount := -coalesce(old.cost_nano_usd, old.reserved_nano_usd);
    insert into ai_gateway_private.spend_days as d
      values ((old.created_at at time zone 'UTC')::date, amount,
              case when old.plan in ('trial', 'paid_sandbox') then amount else 0 end)
      on conflict (day) do update set used_nano_usd = d.used_nano_usd + excluded.used_nano_usd,
        unpaid_nano_usd = d.unpaid_nano_usd + excluded.unpaid_nano_usd;
  end if;
  amount := coalesce(new.cost_nano_usd, new.reserved_nano_usd);
  insert into ai_gateway_private.spend_days as d
    values ((new.created_at at time zone 'UTC')::date, amount,
            case when new.plan in ('trial', 'paid_sandbox') then amount else 0 end)
    on conflict (day) do update set used_nano_usd = d.used_nano_usd + excluded.used_nano_usd,
      unpaid_nano_usd = d.unpaid_nano_usd + excluded.unpaid_nano_usd;
  return null;
end;
$$;
revoke all on function ai_gateway_private.count_spend() from public, anon, authenticated, service_role;
create trigger spend_counted
  after insert or update of reserved_nano_usd, cost_nano_usd, created_at, plan
  on ai_gateway_private.requests
  for each row execute function ai_gateway_private.count_spend();

-- 3. Is there room for one more request of this kind (a plan of requests.plan or
--    'background')? The caller holds the policy row. Notes the level it finds
--    once per period: that note is what an alarm is made from; nothing is sent.
create function ai_gateway_private.budget_room(p_kind text, p_at timestamptz)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  p ai_gateway_private.policy%rowtype;
  today date := (p_at at time zone 'UTC')::date;
  room boolean := true;
  b record;
begin
  select * into p from ai_gateway_private.policy where singleton;
  for b in
    select x.period, x.starts, x.budget,
           coalesce(sum(d.used_nano_usd), 0) + x.cost as used,
           coalesce(sum(d.unpaid_nano_usd), 0) + x.cost as unpaid
      from (select v.period, v.starts, v.budget,
                   ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens) as cost
              from (values ('day', today, p.daily_budget_nano_usd),
                           ('month', date_trunc('month', today::timestamp)::date, p.monthly_budget_nano_usd))
                   as v(period, starts, budget)) x
      left join ai_gateway_private.spend_days d on d.day between x.starts and today
     group by x.period, x.starts, x.budget, x.cost
  loop
    -- No amount, no request.
    if b.budget is null or b.used is null then return false; end if;
    if b.used * 100 >= b.budget * 70 then
      insert into ai_gateway_private.budget_alerts (period, period_start, level, used_nano_usd, budget_nano_usd)
        values (b.period, b.starts,
                case when b.used > b.budget then 100 when b.used * 100 > b.budget * 90 then 90 else 70 end,
                b.used, b.budget)
        on conflict do nothing;
    end if;
    room := room and case p_kind
      when 'paid' then b.used <= b.budget
      when 'background' then b.used * 100 <= b.budget * 90
      when 'paid_sandbox' then b.used * 100 <= b.budget * 90
        and b.unpaid * 100 <= b.budget * p.unpaid_budget_percent
      -- Trials leave a quarter of the share to store tests.
      when 'trial' then b.used * 100 <= b.budget * 90
        and b.unpaid * 400 <= b.budget * p.unpaid_budget_percent * 3
      else false end;
  end loop;
  return room;
end;
$$;
revoke all on function ai_gateway_private.budget_room(text, timestamptz) from public, anon, authenticated;
grant execute on function ai_gateway_private.budget_room(text, timestamptz) to service_role;

-- For the alarm and the operator: both budgets, what they have used and the
-- highest level noted in the running period. Amounts only, no account.
create function public.ai_gateway_budget_status()
returns table (period text, period_start date, budget_nano_usd bigint,
               used_nano_usd bigint, unpaid_nano_usd bigint, level integer)
language sql stable security definer set search_path = '' as $$
  select x.period, x.starts, x.budget,
         coalesce((select sum(d.used_nano_usd) from ai_gateway_private.spend_days d
                    where d.day between x.starts and x.today), 0)::bigint,
         coalesce((select sum(d.unpaid_nano_usd) from ai_gateway_private.spend_days d
                    where d.day between x.starts and x.today), 0)::bigint,
         coalesce((select max(a.level) from ai_gateway_private.budget_alerts a
                    where a.period = x.period and a.period_start = x.starts), 0)
    from ai_gateway_private.policy p
   cross join lateral (values
     ('day', (now() at time zone 'UTC')::date, p.daily_budget_nano_usd, (now() at time zone 'UTC')::date),
     ('month', date_trunc('month', now() at time zone 'UTC')::date, p.monthly_budget_nano_usd,
      (now() at time zone 'UTC')::date)) as x(period, starts, budget, today)
   where p.singleton;
$$;
revoke all on function public.ai_gateway_budget_status() from public, anon, authenticated;
grant execute on function public.ai_gateway_budget_status() to service_role;

-- 4. A request that ended before the paid call: the adapter starts that call only
--    after the database has confirmed the token count (count_estimate_tokens), so
--    without it nothing was bought. The hold goes back, the request is not counted
--    towards the day or the trial; its id is used up and the limit per minute
--    still sees it.
do $$ declare target text; begin
  select conname into strict target from pg_catalog.pg_constraint
  where conrelid = 'ai_gateway_private.requests'::regclass and contype = 'c'
    and pg_catalog.pg_get_constraintdef(oid) like '%succeeded%';
  execute format('alter table ai_gateway_private.requests drop constraint %I', target);
end $$;
alter table ai_gateway_private.requests add constraint requests_state_check
  check (state in ('pending', 'succeeded', 'uncertain', 'released'));
alter table ai_gateway_private.requests add constraint released_costs_nothing
  check (state <> 'released' or (cost_nano_usd = 0 and count_estimate_tokens is null));

create function public.ai_gateway_release(p_user uuid, p_request uuid, p_lease uuid)
returns boolean language plpgsql security invoker set search_path = '' as $$
declare r ai_gateway_private.requests%rowtype;
begin
  perform 1 from ai_gateway_private.policy where singleton for update;
  if not found then return false; end if;
  select * into r from ai_gateway_private.requests
    where user_id = p_user and request_id = p_request and lease = p_lease for update;
  if not found then return false; end if;
  if r.state = 'released' then return true; end if;
  -- Only the adapter of this provider confirms the count first.
  if r.state <> 'pending' or r.count_estimate_tokens is not null
    or r.billing_snapshot ->> 'provider' is distinct from 'anthropic' then return false; end if;
  update ai_gateway_private.totals set held_nano_usd = held_nano_usd - r.reserved_nano_usd where singleton;
  if not found then return false; end if;
  update ai_gateway_private.requests set state = 'released', cost_nano_usd = 0, settled_at = clock_timestamp()
    where user_id = p_user and request_id = p_request;
  return true;
end;
$$;
revoke all on function public.ai_gateway_release(uuid, uuid, uuid) from public, anon, authenticated;
grant execute on function public.ai_gateway_release(uuid, uuid, uuid) to service_role;

-- An outage before the paid call stays visible as an error.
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
         filter (where r.settled_at is not null))::numeric, 1) as p95_ms,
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

-- 5. Body copied from 20261215000000; new: the budget, the share of trials in the
--    places, background work, and what counts towards the day and the trial.
drop function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text);
create function public.ai_gateway_reserve(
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
  v_plan text;
  reserve_cost bigint;
begin
  select * into p from ai_gateway_private.policy where singleton for update;
  if not found then return jsonb_build_object('outcome','disabled'); end if;
  -- Time and live ownership are sampled AFTER any lock wait.
  at_time := clock_timestamp();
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
    state='uncertain' and terminal_verified_at is null and quarantined_at is null) then
    return jsonb_build_object('outcome','review_required');
  end if;
  if exists(select 1 from ai_gateway_private.requests where user_id=p_user and digest=p_digest and
    state='uncertain' and terminal_verified_at is null) then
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
      where user_id=p_user and state in ('pending','uncertain') and terminal_verified_at is null and quarantined_at is null) >= p.concurrent_requests then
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
revoke all on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text,boolean) from public,anon,authenticated;
grant execute on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text,boolean) to service_role;

-- 6. The same check of the consent as before; new: a request nobody is waiting
--    for says so (it stops at 90 % of a budget).
drop function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[]);
create function public.ai_gateway_reserve_consented(
  p_user uuid, p_session uuid, p_request uuid, p_digest text, p_version uuid, p_task text,
  p_consent_version text, p_classes text[], p_background boolean default false
) returns jsonb language plpgsql security invoker set search_path = '' as $$
begin
  -- The lock makes a withdrawal wait for this transaction, or this one see it.
  -- An unknown or null class is in no record; no class at all is no question.
  perform 1 from ai_gateway_private.consents c
    where c.user_id = p_user and c.withdrawn_at is null
      and c.consent_version = p_consent_version
      and cardinality(p_classes) > 0 and p_classes <@ c.scope
    for share;
  if not found then return jsonb_build_object('outcome', 'consent_required'); end if;
  return public.ai_gateway_reserve(p_user, p_session, p_request, p_digest, p_version, p_task, p_background);
end;
$$;
revoke all on function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[],boolean)
  from public, anon, authenticated;
grant execute on function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[],boolean)
  to service_role;
