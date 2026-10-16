-- Source-only recovery. Never refunds an uncertain paid inference.
alter table ai_gateway_private.requests add column terminal_verified_at timestamptz;
alter table ai_gateway_private.requests add constraint terminal_requires_full_charge
  check(terminal_verified_at is null or (state='uncertain' and cost_nano_usd=reserved_nano_usd));
drop index ai_gateway_private.requests_pending;
create index requests_pending on ai_gateway_private.requests(user_id)
  where state in ('pending','uncertain') and terminal_verified_at is null;

-- Only validated terminal HTTPS response metadata goes here. No prompt/output.
create table ai_gateway_private.terminal_receipts (
  user_id uuid not null,request_id uuid not null,lease uuid not null,
  provider_request_id text not null unique,message_id text not null unique,
  receipt jsonb not null,recorded_at timestamptz not null default clock_timestamp(),
  primary key(user_id,request_id),
  foreign key(user_id,request_id) references ai_gateway_private.requests on delete cascade
);
alter table ai_gateway_private.terminal_receipts enable row level security;
revoke all on ai_gateway_private.terminal_receipts from public,anon,authenticated,service_role;
grant select,insert on ai_gateway_private.terminal_receipts to service_role;
create policy backend_receipt_read on ai_gateway_private.terminal_receipts for select to service_role using(true);
create policy backend_receipt_insert on ai_gateway_private.terminal_receipts for insert to service_role with check(true);

create or replace function public.ai_gateway_reserve(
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
      where user_id=p_user and state in ('pending','uncertain') and terminal_verified_at is null) >= p.concurrent_requests then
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

-- Recovery is a backend obligation even after logout/policy disablement. The
-- lease identifies one reserved dispatch. Receipt data is never accepted from
-- mobile JSON, an aggregate usage report, elapsed time, an abort or an HTTP error.
create function public.ai_gateway_reconcile(p_user uuid,p_request uuid,p_lease uuid,p_receipt jsonb)
returns boolean language plpgsql security invoker set search_path='' as $$
declare
  r ai_gateway_private.requests%rowtype;
  prior ai_gateway_private.terminal_receipts%rowtype;
  inputs integer;outputs integer;actual_cost bigint;
begin
  perform 1 from ai_gateway_private.policy where singleton for update;
  if not found then return false;end if;
  select * into r from ai_gateway_private.requests
    where user_id=p_user and request_id=p_request and lease=p_lease for update;
  if not found or r.state not in ('pending','uncertain') then return false;end if;
  if p_receipt is null or jsonb_typeof(p_receipt)<>'object' then return false;end if;
  if (select count(*) from jsonb_object_keys(p_receipt))<>7 or
    not p_receipt ?& array['providerRequestId','messageId','model','inputTokens','outputTokens','responseSha256','stopReason'] or
    not ((p_receipt->>'providerRequestId') ~ '^req_[A-Za-z0-9]{8,120}$') or
    not ((p_receipt->>'messageId') ~ '^msg_[A-Za-z0-9]{8,120}$') or
    not ((p_receipt->>'responseSha256') ~ '^[a-f0-9]{64}$') or
    p_receipt->>'model' is distinct from r.billing_snapshot->>'model' or
    r.billing_snapshot->>'provider' is distinct from 'anthropic' or
    p_receipt->>'stopReason' not in ('end_turn','max_tokens','stop_sequence','tool_use','pause_turn','refusal','model_context_window_exceeded') or
    jsonb_typeof(p_receipt->'inputTokens')<>'number' or
    jsonb_typeof(p_receipt->'outputTokens')<>'number' or
    not ((p_receipt->>'inputTokens') ~ '^[0-9]{1,9}$') or
    not ((p_receipt->>'outputTokens') ~ '^[0-9]{1,9}$') then return false;end if;
  -- JSON null/missing/string values cannot satisfy the strict typed receipt.
  if exists(select 1 from jsonb_each(p_receipt) x where jsonb_typeof(x.value)='null') then return false;end if;
  inputs:=(p_receipt->>'inputTokens')::integer;outputs:=(p_receipt->>'outputTokens')::integer;
  if inputs<1 or inputs>(r.billing_snapshot->>'max_input_tokens')::integer or
    outputs>(r.billing_snapshot->>'max_output_tokens')::integer then return false;end if;
  actual_cost:=inputs*(r.billing_snapshot->>'input_nano_usd_per_token')::bigint +
    outputs*(r.billing_snapshot->>'output_nano_usd_per_token')::bigint;
  if actual_cost>r.reserved_nano_usd then return false;end if;
  select * into prior from ai_gateway_private.terminal_receipts
    where user_id=p_user and request_id=p_request;
  if found then
    return prior.lease=p_lease and prior.receipt=p_receipt and r.terminal_verified_at is not null;
  end if;
  if exists(select 1 from ai_gateway_private.terminal_receipts
    where provider_request_id=p_receipt->>'providerRequestId' or message_id=p_receipt->>'messageId') then return false;end if;
  if r.state='pending' then
    update ai_gateway_private.totals set held_nano_usd=held_nano_usd-r.reserved_nano_usd,
      spent_nano_usd=spent_nano_usd+r.reserved_nano_usd where singleton;
    if not found then return false;end if;
  elsif r.cost_nano_usd<>r.reserved_nano_usd then return false;end if;
  insert into ai_gateway_private.terminal_receipts(user_id,request_id,lease,provider_request_id,message_id,receipt)
    values(p_user,p_request,p_lease,p_receipt->>'providerRequestId',p_receipt->>'messageId',p_receipt);
  update ai_gateway_private.requests set state='uncertain',cost_nano_usd=reserved_nano_usd,
    settled_at=coalesce(settled_at,clock_timestamp()),terminal_verified_at=clock_timestamp()
    where user_id=p_user and request_id=p_request;
  -- Full reservation remains spent. This only releases verified-terminal
  -- concurrency. Daily/rate counters and idempotency remain unchanged.
  return true;
end;
$$;
revoke all on function public.ai_gateway_reconcile(uuid,uuid,uuid,jsonb) from public,anon,authenticated;
grant execute on function public.ai_gateway_reconcile(uuid,uuid,uuid,jsonb) to service_role;
