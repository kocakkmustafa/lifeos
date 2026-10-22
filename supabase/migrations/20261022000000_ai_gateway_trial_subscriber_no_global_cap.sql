-- Owner decision 2026-10-21 (LifeOS live AI): a new account gets a 1-day trial
-- with 20 free AI entries; afterwards AI is for paying subscribers only, 20
-- entries per (UTC) day; model Claude Haiku 5.5 via the company Claude API;
-- NO global monthly ceiling. Manual entry stays unlimited (not gated here).
--
-- Source only. This migration does not enable the gateway, register a key or
-- call any provider; activation is a separate, explicit operator step.
--
-- Counting rule (failed/unknown): a request counts toward the trial and the
-- daily allowance once it is ADMITTED (a reserved row exists), whatever its
-- final state (succeeded, uncertain/failed). An HTTP error or timeout is not
-- proof that the provider did not bill, so it is never refunded to the user's
-- allowance. Requests rejected before admission (auth, validation,
-- entitlement, limits, review) do not count. A retry with the same request id
-- returns the stored state and is never counted twice.

-- The trial anchor is the server-side account creation time (read only).
grant select(created_at) on auth.users to service_role;

alter table ai_gateway_private.policy
  add column trial_hours integer not null default 24
    check (trial_hours between 1 and 168),
  add column trial_requests integer not null default 20
    check (trial_requests between 1 and 1000);

-- The original inline "enabled => complete" CHECK required a numeric global
-- budget. Recreate it without that clause; a NULL budget means no global cap.
do $$ declare target text; begin
  select conname into strict target from pg_catalog.pg_constraint
  where conrelid = 'ai_gateway_private.policy'::regclass and contype = 'c'
    and pg_catalog.pg_get_constraintdef(oid) like '%total_budget_nano_usd IS NOT NULL%';
  execute format('alter table ai_gateway_private.policy drop constraint %I', target);
end $$;
alter table ai_gateway_private.policy add constraint enabled_policy_complete
  check (not enabled or (provider is not null and model is not null and
    billing_version is not null and daily_requests is not null and
    requests_per_minute is not null and concurrent_requests is not null and
    max_input_bytes is not null and max_input_estimate_tokens is not null and
    max_output_tokens is not null and max_output_bytes is not null and
    input_nano_usd_per_token is not null and output_nano_usd_per_token is not null));

update ai_gateway_private.policy
  set daily_requests = 20, trial_hours = 24, trial_requests = 20,
      total_budget_nano_usd = null
  where singleton;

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
  paid boolean;
  plan text;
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
    p_task is null or p_task not in ('journal_extract','metrics_extract','ask') then
    return jsonb_build_object('outcome','disabled');
  end if;
  -- Paid: only server-written Production store rows with a known product and
  -- an active paid period (or bounded grace). No client flag is trusted.
  paid := exists(select 1 from public.subscriptions s where s.user_id=p_user
      and s.environment='Production'
      and ((s.tier='plus' and p_task in ('journal_extract','ask') and
        s.product_id in ('com.mustafakaankocak.lifeos.plus.monthly','com.mustafakaankocak.lifeos.plus.yearly')) or
        (s.tier='pro' and s.product_id in ('lifeos.premium.monthly','lifeos.premium.yearly',
          'com.mustafakaankocak.lifeos.pro.monthly','com.mustafakaankocak.lifeos.pro.yearly',
          'com.mustafakaankocak.lifeos.pro.lifetime')))
      and ((s.status='active' and s.product_id='com.mustafakaankocak.lifeos.pro.lifetime' and s.expires_at is null) or
        (s.status in ('active','cancelled') and s.expires_at>at_time) or
        (s.status='in_grace_period' and
          greatest(s.expires_at,s.grace_period_expires_at)>at_time)));
  if paid then
    plan := 'paid';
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
    plan := 'trial';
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
    billing_snapshot,reserved_nano_usd,created_at)
    values(p_user,p_session,p_request,p_digest,p.version,p_task,to_jsonb(p)-'singleton',reserve_cost,at_time)
    returning * into r;
  update ai_gateway_private.totals set held_nano_usd=held_nano_usd+reserve_cost where singleton;
  return jsonb_build_object('outcome','reserved','lease',r.lease,'plan',plan);
end;
$$;
revoke all on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text) from public,anon,authenticated;
grant execute on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text) to service_role;
