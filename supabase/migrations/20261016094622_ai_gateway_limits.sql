-- Source preparation only. Selected profile and limits; disabled, no money budget.
-- One short global row lock serializes admission/settlement. No HTTP in SQL.
create schema if not exists ai_gateway_private;
revoke all on schema ai_gateway_private from public, anon, authenticated;
grant usage on schema ai_gateway_private to service_role;
-- Only the backend RPC can inspect live session ownership. No auth DML grant.
grant usage on schema auth to service_role;
grant select(id,user_id) on auth.sessions to service_role;
grant select(id,is_anonymous) on auth.users to service_role;
-- Existing receipt/webhook table; clients cannot write it. Read only necessary
-- entitlement fields, never raw store payloads. Paid AI fails closed without it.
grant select(user_id,tier,status,expires_at,grace_period_expires_at,product_id,environment)
  on public.subscriptions to service_role;

create table ai_gateway_private.policy (
  singleton boolean primary key default true check (singleton),
  version uuid not null default gen_random_uuid(),
  enabled boolean not null default false,
  provider text, model text, billing_version text,
  daily_requests integer check (daily_requests between 1 and 1000),
  requests_per_minute integer check (requests_per_minute between 1 and 60),
  concurrent_requests integer check (concurrent_requests between 1 and 4),
  max_input_bytes integer check (max_input_bytes between 1 and 16384),
  max_input_tokens integer check (max_input_tokens between 1 and 32768),
  max_output_tokens integer check (max_output_tokens between 1 and 4096),
  max_output_bytes integer check (max_output_bytes between 1 and 32768),
  input_nano_usd_per_token bigint check (input_nano_usd_per_token between 1 and 1000000),
  output_nano_usd_per_token bigint check (output_nano_usd_per_token between 1 and 1000000),
  total_budget_nano_usd bigint check (total_budget_nano_usd between 1 and 1000000000000),
  check (not enabled or (provider is not null and model is not null and
    billing_version is not null and daily_requests is not null and
    requests_per_minute is not null and concurrent_requests is not null and
    max_input_bytes is not null and max_input_tokens is not null and
    max_output_tokens is not null and max_output_bytes is not null and
    input_nano_usd_per_token is not null and output_nano_usd_per_token is not null and
    total_budget_nano_usd is not null))
);
-- User selected Haiku 5.5 and 20 daily AI operations on 2026-10-16.
-- nanoUSD/token from the <=100k standard tier: $0.10/$0.50 per million.
-- No cache, batch, tools or thinking. Technical caps are conservative defaults.
-- A numeric budget and provider/tokenizer acceptance are still missing.
insert into ai_gateway_private.policy(singleton,provider,model,billing_version,
  daily_requests,requests_per_minute,concurrent_requests,max_input_bytes,
  max_input_tokens,max_output_tokens,max_output_bytes,input_nano_usd_per_token,
  output_nano_usd_per_token)
values(true,'anthropic','claude-haiku-5-5','haiku55-standard-20261016',
  20,2,1,4096,8192,512,8192,100,500);
create function ai_gateway_private.bump_policy_version() returns trigger
language plpgsql security invoker set search_path = '' as $$
begin new.version := gen_random_uuid(); return new; end;
$$;
revoke all on function ai_gateway_private.bump_policy_version() from public,anon,authenticated;
create trigger policy_version_changed before update on ai_gateway_private.policy
for each row execute function ai_gateway_private.bump_policy_version();

create table ai_gateway_private.totals (
  singleton boolean primary key default true check (singleton),
  held_nano_usd bigint not null default 0 check (held_nano_usd >= 0),
  spent_nano_usd bigint not null default 0 check (spent_nano_usd >= 0)
);
insert into ai_gateway_private.totals(singleton) values(true);

create table ai_gateway_private.requests (
  -- No prompt, response, health/finance payload, bearer token or provider key.
  user_id uuid not null references auth.users(id) on delete cascade,
  request_id uuid not null,
  session_id uuid not null,
  digest text not null check (digest ~ '^[a-f0-9]{64}$'),
  policy_version uuid not null,
  task text not null check(task in ('journal_extract','metrics_extract','ask')),
  billing_snapshot jsonb not null,
  lease uuid not null default gen_random_uuid(),
  state text not null default 'pending' check (state in ('pending','succeeded','uncertain')),
  reserved_nano_usd bigint not null check (reserved_nano_usd > 0),
  cost_nano_usd bigint check (cost_nano_usd between 0 and reserved_nano_usd),
  created_at timestamptz not null default clock_timestamp(),
  settled_at timestamptz,
  primary key(user_id, request_id),
  check ((state = 'pending' and cost_nano_usd is null and settled_at is null) or
    (state <> 'pending' and cost_nano_usd is not null and settled_at is not null))
);
create index requests_user_time on ai_gateway_private.requests(user_id, created_at);
create index requests_pending on ai_gateway_private.requests(user_id) where state in ('pending','uncertain');

alter table ai_gateway_private.policy enable row level security;
alter table ai_gateway_private.totals enable row level security;
alter table ai_gateway_private.requests enable row level security;
revoke all on all tables in schema ai_gateway_private from public, anon, authenticated;
grant select, insert, update, delete on all tables in schema ai_gateway_private to service_role;
create policy backend_only on ai_gateway_private.policy to service_role using (true) with check (true);
create policy backend_only on ai_gateway_private.totals to service_role using (true) with check (true);
create policy backend_only on ai_gateway_private.requests to service_role using (true) with check (true);

create function public.ai_gateway_policy() returns jsonb
language sql security invoker set search_path = '' as $$
  select to_jsonb(p) - 'singleton' from ai_gateway_private.policy p where singleton;
$$;

create function public.ai_gateway_reserve(
  p_user uuid, p_session uuid, p_request uuid, p_digest text, p_version uuid, p_task text
) returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  p ai_gateway_private.policy%rowtype;
  r ai_gateway_private.requests%rowtype;
  t ai_gateway_private.totals%rowtype;
  at_time timestamptz;
  day_start timestamptz;
  reserve_cost bigint;
begin
  select * into p from ai_gateway_private.policy where singleton for update;
  if not found then return jsonb_build_object('outcome','disabled'); end if;
  -- Time and live ownership are sampled AFTER any lock wait.
  at_time := clock_timestamp();
  day_start := date_trunc('day', at_time at time zone 'UTC') at time zone 'UTC';
  if not exists(select 1 from auth.sessions s join auth.users u on u.id=s.user_id
    where s.id=p_session and s.user_id=p_user and u.is_anonymous = false) then
    return jsonb_build_object('outcome','unauthorized');
  end if;
  select * into r from ai_gateway_private.requests where user_id=p_user and request_id=p_request;
  if found then
    if r.digest <> p_digest then return jsonb_build_object('outcome','idempotency_conflict'); end if;
    return jsonb_build_object('outcome',r.state);
  end if;
  if not p.enabled or p.version <> p_version or p_digest !~ '^[a-f0-9]{64}$' then
    return jsonb_build_object('outcome','disabled');
  end if;
  -- Preserve the app's Plus journal/ask and Pro metrics feature contract.
  -- Only server-written Production store rows with a known product, active
  -- paid period (or bounded grace) authorize a paid request. No local flags.
  if p_task not in ('journal_extract','metrics_extract','ask') or p_task is null or
    not exists(select 1 from public.subscriptions s where s.user_id=p_user
      and s.environment='Production'
      and ((s.tier='plus' and p_task in ('journal_extract','ask') and
        s.product_id in ('com.mustafakaankocak.lifeos.plus.monthly','com.mustafakaankocak.lifeos.plus.yearly')) or
        (s.tier='pro' and s.product_id in ('lifeos.premium.monthly','lifeos.premium.yearly',
          'com.mustafakaankocak.lifeos.pro.monthly','com.mustafakaankocak.lifeos.pro.yearly',
          'com.mustafakaankocak.lifeos.pro.lifetime')))
      and ((s.status='active' and s.product_id='com.mustafakaankocak.lifeos.pro.lifetime' and s.expires_at is null) or
        (s.status in ('active','cancelled') and s.expires_at>at_time) or
        (s.status='in_grace_period' and
          greatest(s.expires_at,s.grace_period_expires_at)>at_time))) then
    return jsonb_build_object('outcome','entitlement_required');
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
      where user_id=p_user and state in ('pending','uncertain')) >= p.concurrent_requests then
    return jsonb_build_object('outcome','concurrent_limit');
  end if;
  reserve_cost := p.max_input_tokens::bigint*p.input_nano_usd_per_token +
    p.max_output_tokens::bigint*p.output_nano_usd_per_token;
  if reserve_cost <= 0 or t.held_nano_usd+t.spent_nano_usd+reserve_cost > p.total_budget_nano_usd then
    return jsonb_build_object('outcome','budget_limit');
  end if;
  insert into ai_gateway_private.requests(user_id,session_id,request_id,digest,policy_version,task,
    billing_snapshot,reserved_nano_usd,created_at)
    values(p_user,p_session,p_request,p_digest,p.version,p_task,to_jsonb(p)-'singleton',reserve_cost,at_time)
    returning * into r;
  update ai_gateway_private.totals set held_nano_usd=held_nano_usd+reserve_cost where singleton;
  return jsonb_build_object('outcome','reserved','lease',r.lease);
end;
$$;

create function public.ai_gateway_settle(
  p_user uuid, p_request uuid, p_lease uuid, p_cost bigint, p_outcome text
) returns boolean language plpgsql security invoker set search_path = '' as $$
declare r ai_gateway_private.requests%rowtype;
begin
  -- Same lock order as admission. A revoked session must not erase its bill.
  perform 1 from ai_gateway_private.policy where singleton for update;
  if not found then return false; end if;
  select * into r from ai_gateway_private.requests
    where user_id=p_user and request_id=p_request and lease=p_lease for update;
  if not found or p_outcome not in ('succeeded','uncertain') or p_cost is null or
    p_cost < 0 or p_cost > r.reserved_nano_usd or
    (p_outcome='uncertain' and p_cost <> r.reserved_nano_usd) then return false; end if;
  if r.state <> 'pending' then
    return r.state=p_outcome and r.cost_nano_usd=p_cost;
  end if;
  update ai_gateway_private.totals set held_nano_usd=held_nano_usd-r.reserved_nano_usd,
    spent_nano_usd=spent_nano_usd+p_cost where singleton;
  if not found then return false; end if;
  update ai_gateway_private.requests set state=p_outcome,cost_nano_usd=p_cost,settled_at=clock_timestamp()
    where user_id=p_user and request_id=p_request;
  return true;
end;
$$;

-- Nothing is exposed to mobile JWT/anon clients, including the RPCs.
revoke all on function public.ai_gateway_policy() from public,anon,authenticated;
revoke all on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text) from public,anon,authenticated;
revoke all on function public.ai_gateway_settle(uuid,uuid,uuid,bigint,text) from public,anon,authenticated;
grant execute on function public.ai_gateway_policy() to service_role;
grant execute on function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text) to service_role;
grant execute on function public.ai_gateway_settle(uuid,uuid,uuid,bigint,text) to service_role;
