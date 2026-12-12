-- YENI-7: Sandbox / production separation. Additive only; nothing is removed.
--
-- Unchanged (owner decision 2026-10-30, 20261030120000): an active, unexpired
-- App Store/Play SANDBOX subscription still opens paid AI access, so App
-- Review and TestFlight keep working. Same products, tiers, grace rule, trial,
-- daily/minute/concurrency brakes and NULL global budget as 20261101000000.
--
-- What changes: the entitlement is now LABELLED with the environment it came
-- from, and production counters/reports count Production only.
--   1. ai_gateway_reserve returns and records plan 'paid_sandbox' when the
--      paid right comes only from a Sandbox row. A Production row wins: a user
--      with both is 'paid'. A row whose environment IS NULL never authorizes
--      (as before) and is never counted as Production.
--   2. ai_gateway_private.requests gets a nullable `plan` column (old rows
--      stay NULL = recorded before this migration, i.e. not attributable).
--   3. ai_gateway_private.v_request_counters_by_plan: production usage is the
--      'paid' row; sandbox and trial are separate rows.
--   4. public.v_subscribers_by_environment: active subscriber counts with
--      Production, Sandbox and unknown (NULL) in separate columns.
--   5. public.webhook_events gets a nullable `environment` column
--      (Sandbox | Production | Unknown) for the notification ledger.
--
-- Source only. Not applied here; no deployment. The edge function reads the
-- `plan` string only to pass it through, so old and new values are both safe.

-- 5. Ledger environment.
alter table public.webhook_events
  add column if not exists environment text;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.webhook_events'::regclass
      and conname = 'webhook_events_environment_check'
  ) then
    alter table public.webhook_events
      add constraint webhook_events_environment_check
      check (environment is null or environment in ('Sandbox','Production','Unknown'));
  end if;
end $$;

comment on column public.webhook_events.environment is
  'Store environment of the event: Sandbox | Production | Unknown (store did not say). NULL = recorded before YENI-7 or a bare dedup gate. Production counters must filter environment = ''Production''.';

-- 2. Plan recorded per admitted request.
alter table ai_gateway_private.requests
  add column if not exists plan text;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'ai_gateway_private.requests'::regclass
      and conname = 'requests_plan_check'
  ) then
    alter table ai_gateway_private.requests
      add constraint requests_plan_check
      check (plan is null or plan in ('trial','paid','paid_sandbox'));
  end if;
end $$;

comment on column ai_gateway_private.requests.plan is
  'trial | paid (Production subscription) | paid_sandbox (App Review/TestFlight Sandbox subscription). NULL = admitted before YENI-7.';

-- 1. Reserve: same rules as 20261101000000, plus the plan label.
create or replace function public.ai_gateway_reserve(
  p_user uuid, p_session uuid, p_request uuid, p_digest text, p_version uuid, p_task text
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
  -- Paid: only server-written store rows with a known product and an active
  -- paid period (or bounded grace). Production and Sandbox (App Review/
  -- TestFlight; owner decision 2026-10-30) both authorize; they are told apart
  -- so the plan can be recorded. environment IS NULL matches neither.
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
    -- Trial: anchored at server-side account creation (install time is not
    -- verifiable server-side), limited in time AND in admitted requests.
    trial_end := account_created + make_interval(hours => p.trial_hours);
    if at_time >= trial_end or
      (select count(*) from ai_gateway_private.requests
        where user_id=p_user and created_at >= account_created
          and created_at < trial_end) >= p.trial_requests then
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
      where user_id=p_user and created_at >= day_start) >= p.daily_requests then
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
  -- An actual-cost overrun of a reservation still freezes admission for
  -- review: an anomaly guard, not a spending ceiling.
  if t.admission_stopped then return jsonb_build_object('outcome','budget_overrun');end if;
  if (select count(*) from ai_gateway_private.requests where state in ('pending','uncertain') and
      terminal_verified_at is null and quarantined_at is null)>=p.global_concurrent_requests then
    return jsonb_build_object('outcome','concurrent_limit');end if;
  reserve_cost := ai_gateway_private.estimated_reserve(to_jsonb(p),p.max_input_estimate_tokens);
  -- No global cap unless an operator configures one (NULL = no ceiling).
  if reserve_cost <= 0 or (p.total_budget_nano_usd is not null and
      t.held_nano_usd+t.spent_nano_usd+reserve_cost > p.total_budget_nano_usd) then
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
revoke all on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text) from public,anon,authenticated;
grant execute on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text) to service_role;

-- 3. Request counters by plan. Production usage = plan 'paid' only.
create or replace view ai_gateway_private.v_request_counters_by_plan as
  select coalesce(r.plan,'unrecorded') as plan,
         count(*) as requests,
         coalesce(sum(r.reserved_nano_usd),0)::bigint as reserved_nano_usd,
         coalesce(sum(r.cost_nano_usd),0)::bigint as cost_nano_usd
    from ai_gateway_private.requests r
   group by coalesce(r.plan,'unrecorded');

alter view ai_gateway_private.v_request_counters_by_plan set (security_invoker = true);
revoke all on ai_gateway_private.v_request_counters_by_plan from public, anon, authenticated;

-- 4. Active subscribers by environment. Production is its own column;
-- Sandbox and NULL/unknown are never added to it.
create or replace view public.v_subscribers_by_environment as
  select count(*) filter (where s.environment = 'Production') as production,
         count(*) filter (where s.environment = 'Sandbox') as sandbox,
         count(*) filter (where s.environment is null) as unknown
    from public.subscriptions s
   where s.user_id is not null
     and s.status in ('active','cancelled','in_grace_period')
     and (s.expires_at is null
          or s.expires_at > now()
          or (s.status = 'in_grace_period'
              and greatest(s.expires_at, s.grace_period_expires_at) > now()));

comment on view public.v_subscribers_by_environment is
  'Active subscription rows with a buyer, split by store environment. The production column counts environment = Production only; Sandbox (App Review/TestFlight) and unknown (NULL) are separate.';

alter view public.v_subscribers_by_environment set (security_invoker = true);
revoke all on public.v_subscribers_by_environment from anon, authenticated;
