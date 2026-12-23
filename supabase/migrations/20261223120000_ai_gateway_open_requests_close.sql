-- L2-114: an AI request that never got its answer closes by itself.
-- Additive; way back: supabase/rollbacks/20261223120000_ai_gateway_open_requests_close.sql
--
-- A request is open while it is 'pending', or 'uncertain' without a receipt of the
-- provider or a review. Open requests hold money and stop their account. Ten
-- minutes after its admission a request can no longer be running (a call ends
-- after 20 seconds, the function after 400), so it is closed:
--   pending, count not confirmed   the paid call never started: 'released', the
--                                  whole hold goes back, nothing is charged
--   pending, count confirmed       the provider may have been paid: 'uncertain',
--                                  the hold ends and the estimate is charged once
--   uncertain                      is charged already; only the review ends
-- Nothing is ever sent again. The id stays used up, a late settlement is refused
-- and a late receipt corrects the one charge upwards and never adds a second.
-- Rows are closed at the next admission of anybody and every five minutes.
-- Time stamps for the retention rule: created_at, settled_at, closed_at,
-- terminal_verified_at, quarantined_at.

alter table ai_gateway_private.requests add column closed_at timestamptz;
create index requests_open on ai_gateway_private.requests (created_at)
  where state in ('pending', 'uncertain') and closed_at is null
    and terminal_verified_at is null and quarantined_at is null;

-- The one place of the ten minutes.
create function ai_gateway_private.closing_time() returns interval
language sql immutable set search_path = '' as $$ select interval '10 minutes' $$;
revoke all on function ai_gateway_private.closing_time() from public, anon, authenticated;
grant execute on function ai_gateway_private.closing_time() to service_role;

create function ai_gateway_private.close_open_requests() returns integer
language plpgsql security invoker set search_path = '' as $$
declare
  r ai_gateway_private.requests%rowtype;
  closed integer := 0;
  freed bigint := 0;
  charged bigint := 0;
  still_open bigint;
begin
  perform 1 from ai_gateway_private.policy where singleton for update;
  if not found then return 0; end if;
  for r in
    select * from ai_gateway_private.requests
     where state in ('pending', 'uncertain') and closed_at is null
       and terminal_verified_at is null and quarantined_at is null
       and created_at <= clock_timestamp() - ai_gateway_private.closing_time()
     order by created_at
     limit 200
     -- An account that is being deleted holds its rows: they go anyway.
     for update skip locked
  loop
    closed := closed + 1;
    if r.state = 'pending' then freed := freed + r.reserved_nano_usd; end if;
    if r.state = 'pending' and r.count_estimate_tokens is null
       and r.billing_snapshot ->> 'provider' = 'anthropic' then
      update ai_gateway_private.requests
         set state = 'released', cost_nano_usd = 0, settled_at = clock_timestamp(), closed_at = clock_timestamp()
       where user_id = r.user_id and request_id = r.request_id;
    else
      if r.state = 'pending' then charged := charged + r.reserved_nano_usd; end if;
      update ai_gateway_private.requests
         set state = 'uncertain', cost_nano_usd = coalesce(cost_nano_usd, reserved_nano_usd),
             settled_at = coalesce(settled_at, clock_timestamp()), closed_at = clock_timestamp()
       where user_id = r.user_id and request_id = r.request_id;
    end if;
  end loop;
  -- A deleted account took its open row along: a hold without a row is charged.
  -- Bounded at zero, so that wrong books never stop everybody's next request.
  select coalesce(sum(reserved_nano_usd), 0) into still_open
    from ai_gateway_private.requests
   -- Always so for 'pending'; said here, the index answers instead of the whole table.
   where state = 'pending' and terminal_verified_at is null and quarantined_at is null;
  update ai_gateway_private.totals
     set held_nano_usd = least(greatest(held_nano_usd - freed, 0), still_open),
         spent_nano_usd = spent_nano_usd + charged + greatest(held_nano_usd - freed - still_open, 0)
   where singleton and (freed > 0 or held_nano_usd > still_open);
  return closed;
end;
$$;
revoke all on function ai_gateway_private.close_open_requests() from public, anon, authenticated;
grant execute on function ai_gateway_private.close_open_requests() to service_role;

-- Asked before every request: by time, so it is right between two runs as well.
create or replace function public.ai_gateway_review_status(p_user uuid) returns boolean
language sql security invoker set search_path='' as $$
 select exists(select 1 from ai_gateway_private.requests where user_id=p_user and
 state='uncertain' and terminal_verified_at is null and quarantined_at is null and
 created_at > clock_timestamp() - ai_gateway_private.closing_time());
$$;

create or replace function public.ai_gateway_uncertain_review_queue()
returns table(
  user_id uuid,
  request_id uuid,
  lease uuid,
  task text,
  model text,
  reserved_nano_usd bigint,
  cost_nano_usd bigint,
  created_at timestamptz,
  age_seconds bigint
)
language sql stable security invoker set search_path = '' as $$
  select r.user_id, r.request_id, r.lease, r.task,
         r.billing_snapshot ->> 'model',
         r.reserved_nano_usd, r.cost_nano_usd, r.created_at,
         floor(extract(epoch from (clock_timestamp() - r.created_at)))::bigint
    from ai_gateway_private.requests r
   where r.state = 'uncertain'
     and r.terminal_verified_at is null
     and r.quarantined_at is null
     and r.closed_at is null
   order by r.created_at, r.request_id;
$$;

-- When a row was closed says nothing about how long an answer takes.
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

-- Body of 20261223110000; new: open rows are closed first, and only rows younger
-- than the closing time stop their account or the same text.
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

-- The same schedule pattern as 20260820140000: without pg_cron a notice only, the
-- rows are then closed at the next admission.
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; ai-gateway-close-open-requests NOT scheduled.';
    return;
  end if;
  create extension if not exists pg_cron;
  if exists (select 1 from cron.job where jobname = 'ai-gateway-close-open-requests') then
    perform cron.unschedule('ai-gateway-close-open-requests');
  end if;
  perform cron.schedule('ai-gateway-close-open-requests', '*/5 * * * *',
    $job$select ai_gateway_private.close_open_requests();$job$);
end
$$;
