-- Way back of 20261223110000_ai_gateway_budget.sql. First put the gateway version
-- back that does not call ai_gateway_release. There is no daily or monthly budget
-- afterwards: switch the gateway off (policy.enabled) or set total_budget_nano_usd
-- before this runs. Requests that never reached the paid call are removed; they
-- cost nothing and the older state list does not know them. The number of places
-- stays. spend_days also knows what deleted accounts have cost: save it first.
begin; -- so that the check below stops everything, whatever runs this file
do $$ begin
  if to_regprocedure('ai_gateway_private.close_open_requests()') is not null then
    raise exception 'first the way back of 20261223120000';
  end if;
  if exists (select 1 from ai_gateway_private.policy where enabled and total_budget_nano_usd is null) then
    raise exception 'switch the gateway off or set total_budget_nano_usd first: no budget would be left';
  end if;
end $$;
drop function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text,boolean);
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

drop function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[],boolean);
create function public.ai_gateway_reserve_consented(
  p_user uuid, p_session uuid, p_request uuid, p_digest text, p_version uuid, p_task text,
  p_consent_version text, p_classes text[]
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
  return public.ai_gateway_reserve(p_user, p_session, p_request, p_digest, p_version, p_task);
end;
$$;
revoke all on function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[])
  from public, anon, authenticated;
grant execute on function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[])
  to service_role;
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
  (count(r.request_id) filter (where r.state = 'uncertain'))::bigint as server_error_5xx,
  case when count(r.request_id) = 0 then null::numeric
       else round((count(r.request_id) filter (where r.state = 'uncertain'))::numeric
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

drop function public.ai_gateway_release(uuid, uuid, uuid);
drop function public.ai_gateway_budget_status();
drop function ai_gateway_private.budget_room(text, timestamptz);
drop trigger spend_counted on ai_gateway_private.requests;
drop function ai_gateway_private.count_spend();
drop table ai_gateway_private.budget_alerts;
drop table ai_gateway_private.spend_days;
delete from ai_gateway_private.requests where state = 'released';
alter table ai_gateway_private.requests drop constraint released_costs_nothing;
alter table ai_gateway_private.requests drop constraint requests_state_check;
alter table ai_gateway_private.requests add constraint requests_state_check
  check (state in ('pending', 'succeeded', 'uncertain'));
alter table ai_gateway_private.policy drop constraint enabled_policy_has_budget;
alter table ai_gateway_private.policy
  drop column daily_budget_nano_usd, drop column monthly_budget_nano_usd, drop column unpaid_budget_percent;
commit;
