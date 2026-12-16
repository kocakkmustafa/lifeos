-- LIFE-011: AI gateway concurrency for 1000+ users (audit SUN-2 / SUN-3).
--
-- Problem: the global ceiling (policy.global_concurrent_requests, default 1,
-- check 1..4) counted every 'pending' AND 'uncertain' row with no age bound.
-- One hung row (or one uncertain row of any user) held global capacity
-- forever, so every other user got concurrent_limit (SUN-2). With the ceiling
-- at 1 and a peak of ~1000 users, ~12% of requests were refused (SUN-3).
--
-- Decision:
--   a. global_concurrent_requests check widened from 1..4 to 1..64. The
--      per-user concurrent_requests check (1..4) is NOT touched.
--   b. ai_gateway_reserve: the global count (both production-side and sandbox
--      branches) now counts only rows that can really still be in flight:
--         state = 'pending'
--         AND created_at > now - 420 seconds
--         AND terminal_verified_at is null AND quarantined_at is null.
--      'uncertain' rows no longer count globally: they already stop their own
--      user with review_required (per-user check below, unchanged) and must
--      not take capacity from everyone else. A pending row older than the
--      window cannot be a live request any more, so it cannot block others.
--      Maximum request lifetime reasoning (420 s):
--        * provider deadline in handler.ts is min(providerDeadlineMs, 20000) ms
--          (withDeadline, 20 s) for the generation call; DB round-trips
--          (consent, reserve, settle) have no own deadline;
--        * Supabase Edge Function limits (vendor documentation, not re-verified
--          here): request idle timeout 150 s, wall clock 150 s on Free and
--          400 s on paid plans. The idle timeout can cut the client while the
--          invocation keeps running, so the paid wall clock is the safe bound;
--        * 420 s = 400 s wall clock + 20 s margin for clock/commit skew. Erring
--          long only keeps a hung row a few minutes longer; erring short
--          could admit more live calls than the ceiling.
--      The per-user count, daily/rate checks, review_required, sandbox vs
--      production split and budget checks are unchanged. Per-user counting
--      still includes pending+uncertain with no age bound.
--   c. Partial index for the global count (pending only).
--
-- LIVE POLICY VALUE IS NOT CHANGED HERE (no update). Recommended value for
-- 1000+ users: global_concurrent_requests = 16 (one provider call is <= 20 s,
-- so 16 slots sustain at least ~48 calls/minute in the 20 s worst case and
-- ~320 calls/minute at a typical ~3 s call; raise toward 64 only after
-- provider rate limits are confirmed). H1 sets it at deploy time.
--
-- Rollback: re-apply the ai_gateway_reserve body from
-- 20261213000000_ai_gateway_global_cap_split_sandbox.sql, set every row of
-- ai_gateway_private.policy to global_concurrent_requests <= 4 first, then
-- re-add the check as between 1 and 4, and drop index
-- ai_gateway_private.requests_global_pending.
-- Source only. Not applied here; live migration is an H1 step (migration
-- first, then the function).

-- (a) Widen the global ceiling check. The original inline check has an
-- auto-generated name, so find it by definition; idempotent. PostgreSQL renders
-- `between 1 and 4` as `((global_concurrent_requests >= 1) AND
-- (global_concurrent_requests <= 4))`, so match that exact column-only range.
do $$
declare
  c record;
begin
  for c in
    select con.conname
      from pg_catalog.pg_constraint con
     where con.conrelid = 'ai_gateway_private.policy'::regclass
       and con.contype = 'c'
       and pg_catalog.pg_get_constraintdef(con.oid) like
         'CHECK (((global_concurrent_requests >= 1) AND (global_concurrent_requests <= 4)))'
  loop
    execute format('alter table ai_gateway_private.policy drop constraint %I', c.conname);
  end loop;
end $$;
alter table ai_gateway_private.policy
  drop constraint if exists policy_global_concurrent_requests_range;
alter table ai_gateway_private.policy
  add constraint policy_global_concurrent_requests_range
  check (global_concurrent_requests between 1 and 64);

-- (c) Partial index for the global in-flight count.
create index if not exists requests_global_pending
  on ai_gateway_private.requests (created_at)
  where state = 'pending' and terminal_verified_at is null and quarantined_at is null;

-- (b) Body copied from 20261213000000; only the two global-count statements change.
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
