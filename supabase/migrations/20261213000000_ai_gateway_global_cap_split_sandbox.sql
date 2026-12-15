-- LIFE-256: the global concurrent-request ceiling must not let a pending
-- Sandbox (App Review / TestFlight) request block Production users.
--
-- Intent (20261211020000, YENI-7): Sandbox and Production entitlements and
-- counters are SEPARATE. The per-user brake already counts one user's own
-- rows. The global ceiling (policy.global_concurrent_requests, default 1) was
-- the only counter that ignored the plan, so one pending 'paid_sandbox'
-- request made every Production/trial user get a transient concurrent_limit.
--
-- Decision:
--   * Global ceiling counts every in-flight request EXCEPT plan 'paid_sandbox'
--     (Production, trial and legacy NULL-plan rows keep counting as before).
--   * Sandbox gets its OWN ceiling with the same configured value
--     (policy.global_concurrent_requests) over 'paid_sandbox' rows only, so
--     test traffic stays bounded without a new policy column or a new knob and
--     without touching Production capacity. The per-user brake is unchanged.
--
-- Only the two global-count statements change versus 20261211020000. The
-- function is CREATE OR REPLACE (idempotent). Reversible: re-apply the
-- ai_gateway_reserve body from 20261211020000_sandbox_uretim_ayrimi.sql.
-- Source only. Not applied here; live migration is an H1 step.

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
  if t.admission_stopped then return jsonb_build_object('outcome','budget_overrun');end if;
  -- LIFE-256: global ceiling, split by plan. Sandbox rows are counted only
  -- against the sandbox ceiling; everything else (paid, trial, NULL plan)
  -- against the production-side ceiling. Same configured value for both.
  if v_plan = 'paid_sandbox' then
    if (select count(*) from ai_gateway_private.requests where state in ('pending','uncertain') and
        terminal_verified_at is null and quarantined_at is null and plan = 'paid_sandbox')>=p.global_concurrent_requests then
      return jsonb_build_object('outcome','concurrent_limit');end if;
  else
    if (select count(*) from ai_gateway_private.requests where state in ('pending','uncertain') and
        terminal_verified_at is null and quarantined_at is null and plan is distinct from 'paid_sandbox')>=p.global_concurrent_requests then
      return jsonb_build_object('outcome','concurrent_limit');end if;
  end if;
  reserve_cost := ai_gateway_private.estimated_reserve(to_jsonb(p),p.max_input_estimate_tokens);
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
