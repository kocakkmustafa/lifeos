-- L2-115: an account whose own place is held by an earlier request is told how long to
-- wait. Additive; way back: supabase/rollbacks/20261224310000_ai_gateway_wait_time.sql
--
-- concurrent_limit of the account now carries retry_after (seconds, 3 to 600): 3 while
-- one of its open requests is younger than 30 seconds (a running call ends within the
-- provider deadline of 20 seconds), else the time until its oldest open request closes
-- (closing_time() after admission, 20261223120000). The full limit of all accounts keeps
-- the bare outcome; the gateway then says 3 seconds as before.
-- An older gateway function reads only the outcome and keeps working.

-- Body of 20261224300000; new is only the answer of the account's own limit.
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
  oldest_open timestamptz;
  newest_open timestamptz;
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
    -- How long until a place of this account is free: a call that runs ends within
    -- seconds, so a young open row keeps the short wait; when every open row is older
    -- than any running call can be, the oldest one closes at its closing time.
    select min(created_at), max(created_at) into oldest_open, newest_open
      from ai_gateway_private.requests
      where user_id=p_user and state in ('pending','uncertain') and terminal_verified_at is null and quarantined_at is null
        and created_at > open_since;
    return jsonb_build_object('outcome','concurrent_limit','retry_after',
      case when newest_open > at_time - interval '30 seconds' then 3
           else greatest(3, least(600, ceil(extract(epoch from
             (oldest_open + ai_gateway_private.closing_time() - at_time)))::integer)) end);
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
