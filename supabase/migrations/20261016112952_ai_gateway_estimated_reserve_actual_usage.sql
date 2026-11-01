-- Source/mock only. Count + configurable engineering margin is an ESTIMATE.
-- It is not a tokenizer proof or a guaranteed external invoice ceiling.
alter table ai_gateway_private.policy drop constraint haiku_money_envelope;
alter table ai_gateway_private.policy
 add column estimate_margin_percent integer not null default 25 check(estimate_margin_percent between 0 and 100),
 add column estimate_padding_tokens integer not null default 256 check(estimate_padding_tokens between 0 and 4096),
 add column long_input_nano_usd_per_token bigint check(long_input_nano_usd_per_token between 1 and 1000000),
 add column long_output_nano_usd_per_token bigint check(long_output_nano_usd_per_token between 1 and 1000000),
 add column global_concurrent_requests integer not null default 1 check(global_concurrent_requests between 1 and 4);
update ai_gateway_private.policy set enabled=false,billing_version='haiku55-estimate-margin-20261016',
 input_nano_usd_per_token=100,output_nano_usd_per_token=500,
 long_input_nano_usd_per_token=500,long_output_nano_usd_per_token=2500;
-- input_context_ceiling_tokens remains only a reported-usage contract guard.
-- It never enters normal reservation arithmetic. No budget is selected.
alter table ai_gateway_private.policy add constraint estimated_prices_complete
 check(not enabled or (long_input_nano_usd_per_token is not null and long_output_nano_usd_per_token is not null));
alter table ai_gateway_private.policy add constraint haiku_estimate_profile
 check(not enabled or provider<>'anthropic' or model<>'claude-haiku-5-5' or
 (billing_version='haiku55-estimate-margin-20261016' and max_input_estimate_tokens<=8192 and
  input_context_ceiling_tokens=1048576 and max_input_bytes<=4096 and max_output_tokens<=512 and
  input_nano_usd_per_token>=100 and output_nano_usd_per_token>=500 and
  long_input_nano_usd_per_token>=500 and long_output_nano_usd_per_token>=2500));
alter table ai_gateway_private.totals add column admission_stopped boolean not null default false;
-- PostgreSQL names a multi-column inline CHECK differently across versions.
-- Resolve only the exact legacy "actual cost <= estimate" constraint.
do $$ declare target text;begin
 select conname into strict target from pg_catalog.pg_constraint
 where conrelid='ai_gateway_private.requests'::regclass and contype='c' and
 pg_catalog.pg_get_constraintdef(oid) like '%cost_nano_usd <= reserved_nano_usd%';
 execute format('alter table ai_gateway_private.requests drop constraint %I',target);
end;$$;
alter table ai_gateway_private.requests add constraint recorded_debt_nonnegative check(cost_nano_usd>=0);
alter table ai_gateway_private.requests drop constraint terminal_requires_full_charge;
alter table ai_gateway_private.requests add constraint terminal_retains_charge
 check(terminal_verified_at is null or (state='uncertain' and cost_nano_usd>=reserved_nano_usd));
alter table ai_gateway_private.requests drop constraint quarantine_keeps_full_charge;
alter table ai_gateway_private.requests add constraint quarantine_keeps_charge
 check(quarantined_at is null or (state='uncertain' and cost_nano_usd>=reserved_nano_usd));
alter table ai_gateway_private.requests
 add column count_estimate_tokens integer check(count_estimate_tokens>0),
 add column actual_input_tokens integer check(actual_input_tokens>0),
 add column actual_output_tokens integer check(actual_output_tokens>=0),
 add column actual_cost_nano_usd bigint check(actual_cost_nano_usd>=0),
 add constraint complete_actual_usage check(
   (actual_input_tokens is null and actual_output_tokens is null and actual_cost_nano_usd is null) or
   (actual_input_tokens is not null and actual_output_tokens is not null and actual_cost_nano_usd is not null));
create function ai_gateway_private.estimated_reserve(p jsonb,n integer) returns bigint
language sql immutable security invoker set search_path='' as $$
 select (ceil(n::numeric*(100+(p->>'estimate_margin_percent')::integer)/100)::bigint+
   (p->>'estimate_padding_tokens')::bigint)*(p->>'long_input_nano_usd_per_token')::bigint+
   (p->>'max_output_tokens')::bigint*(p->>'long_output_nano_usd_per_token')::bigint;
$$;
create function ai_gateway_private.actual_usage_cost(p jsonb,i integer,o integer) returns bigint
language sql immutable security invoker set search_path='' as $$
 select i::bigint*(case when i>100000 then coalesce(p->>'long_input_nano_usd_per_token',p->>'input_nano_usd_per_token') else p->>'input_nano_usd_per_token' end)::bigint+
 o::bigint*(case when i>100000 then coalesce(p->>'long_output_nano_usd_per_token',p->>'output_nano_usd_per_token') else p->>'output_nano_usd_per_token' end)::bigint;
$$;
revoke all on function ai_gateway_private.estimated_reserve(jsonb,integer) from public,anon,authenticated;
revoke all on function ai_gateway_private.actual_usage_cost(jsonb,integer,integer) from public,anon,authenticated;
grant execute on function ai_gateway_private.estimated_reserve(jsonb,integer) to service_role;
grant execute on function ai_gateway_private.actual_usage_cost(jsonb,integer,integer) to service_role;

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
  if (select count(*) from ai_gateway_private.requests where state in ('pending','uncertain') and
      terminal_verified_at is null and quarantined_at is null)>=p.global_concurrent_requests then
    return jsonb_build_object('outcome','concurrent_limit');end if;
  reserve_cost := ai_gateway_private.estimated_reserve(to_jsonb(p),p.max_input_estimate_tokens);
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
create or replace function public.ai_gateway_reconcile(p_user uuid,p_request uuid,p_lease uuid,p_receipt jsonb)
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
  if inputs<1 or inputs>coalesce(r.billing_snapshot->>'input_context_ceiling_tokens',r.billing_snapshot->>'max_input_tokens')::integer or
    outputs>(r.billing_snapshot->>'max_output_tokens')::integer then return false;end if;
  actual_cost:=ai_gateway_private.actual_usage_cost(r.billing_snapshot,inputs,outputs);
  select * into prior from ai_gateway_private.terminal_receipts
    where user_id=p_user and request_id=p_request;
  if found then
    return prior.lease=p_lease and prior.receipt=p_receipt and r.terminal_verified_at is not null;
  end if;
  if exists(select 1 from ai_gateway_private.terminal_receipts
    where provider_request_id=p_receipt->>'providerRequestId' or message_id=p_receipt->>'messageId') then return false;end if;
  if r.state='pending' then
    update ai_gateway_private.totals set held_nano_usd=held_nano_usd-r.reserved_nano_usd,
      spent_nano_usd=spent_nano_usd+greatest(r.reserved_nano_usd,actual_cost),
      admission_stopped=admission_stopped or actual_cost>r.reserved_nano_usd where singleton;
    if not found then return false;end if;
  elsif r.cost_nano_usd<r.reserved_nano_usd then return false;
  else
    update ai_gateway_private.totals set
      spent_nano_usd=spent_nano_usd+greatest(r.cost_nano_usd,actual_cost)-r.cost_nano_usd,
      admission_stopped=admission_stopped or actual_cost>r.reserved_nano_usd where singleton;
    if not found then return false;end if;
  end if;
  insert into ai_gateway_private.terminal_receipts(user_id,request_id,lease,provider_request_id,message_id,receipt)
    values(p_user,p_request,p_lease,p_receipt->>'providerRequestId',p_receipt->>'messageId',p_receipt);
  update ai_gateway_private.requests set state='uncertain',cost_nano_usd=greatest(reserved_nano_usd,coalesce(cost_nano_usd,0),actual_cost),
    actual_input_tokens=inputs,actual_output_tokens=outputs,actual_cost_nano_usd=actual_cost,
    settled_at=coalesce(settled_at,clock_timestamp()),terminal_verified_at=clock_timestamp()
    where user_id=p_user and request_id=p_request;
  -- Full reservation remains spent. This only releases verified-terminal
  -- concurrency. Daily/rate counters and idempotency remain unchanged.
  return true;
end;
$$;
create or replace function public.ai_gateway_quarantine(p_user uuid,p_request uuid,p_lease uuid,p_review_ref uuid)
returns boolean language plpgsql security invoker set search_path='' as $$
declare r ai_gateway_private.requests%rowtype;prior ai_gateway_private.manual_reviews%rowtype;
begin
 perform 1 from ai_gateway_private.policy where singleton for update;
 if not found or p_review_ref is null then return false;end if;
 select * into r from ai_gateway_private.requests where user_id=p_user and request_id=p_request and lease=p_lease for update;
 if not found or r.state not in ('pending','uncertain') or r.terminal_verified_at is not null then return false;end if;
 select * into prior from ai_gateway_private.manual_reviews where user_id=p_user and request_id=p_request;
 if found then return prior.lease=p_lease and prior.review_ref=p_review_ref and r.quarantined_at is not null;end if;
 if r.state='pending' then
  update ai_gateway_private.totals set held_nano_usd=held_nano_usd-r.reserved_nano_usd,
   spent_nano_usd=spent_nano_usd+r.reserved_nano_usd where singleton;
  if not found then return false;end if;
 elsif r.cost_nano_usd<r.reserved_nano_usd then return false;end if;
 insert into ai_gateway_private.manual_reviews(user_id,request_id,lease,review_ref,decision)
 values(p_user,p_request,p_lease,p_review_ref,'unknown_charged_no_retry');
 update ai_gateway_private.requests set state='uncertain',cost_nano_usd=greatest(reserved_nano_usd,coalesce(cost_nano_usd,0)),
  settled_at=coalesce(settled_at,clock_timestamp()),quarantined_at=clock_timestamp()
  where user_id=p_user and request_id=p_request;
 return true;
end;
$$;

-- Initial admission reserves the configured maximum estimate+margin before any
-- count HTTP, preserving daily/rate/global concurrency. Exact count reprices it.
create function public.ai_gateway_estimate_reservation(p_user uuid,p_request uuid,p_lease uuid,p_estimate integer)
returns boolean language plpgsql security invoker set search_path='' as $$
declare r ai_gateway_private.requests%rowtype;amount bigint;
begin
 perform 1 from ai_gateway_private.policy where singleton for update;
 if not found then return false;end if;
 select * into r from ai_gateway_private.requests where user_id=p_user and request_id=p_request and lease=p_lease for update;
 if not found or r.state<>'pending' or p_estimate is null or p_estimate<1 or
 p_estimate>(r.billing_snapshot->>'max_input_estimate_tokens')::integer then return false;end if;
 if exists(select 1 from ai_gateway_private.totals where singleton and admission_stopped) then return false;end if;
 if r.count_estimate_tokens is not null then return r.count_estimate_tokens=p_estimate;end if;
 amount:=ai_gateway_private.estimated_reserve(r.billing_snapshot,p_estimate);
 if amount is null or amount<=0 or amount>r.reserved_nano_usd then return false;end if;
 -- An already accepted paid call may report debt after another call overruns;
 -- this count-only phase must NOT start new generation after the global stop.
 update ai_gateway_private.totals set held_nano_usd=held_nano_usd-r.reserved_nano_usd+amount where singleton;
 if not found then return false;end if;
 update ai_gateway_private.requests set reserved_nano_usd=amount,count_estimate_tokens=p_estimate
 where user_id=p_user and request_id=p_request;
 return true;
end;
$$;
create function public.ai_gateway_mark_uncertain(p_user uuid,p_request uuid,p_lease uuid)
returns boolean language plpgsql security invoker set search_path='' as $$
declare r ai_gateway_private.requests%rowtype;
begin
 perform 1 from ai_gateway_private.policy where singleton for update;
 if not found then return false;end if;
 select * into r from ai_gateway_private.requests where user_id=p_user and request_id=p_request and lease=p_lease for update;
 if not found then return false;end if;
 if r.state='uncertain' then return r.cost_nano_usd>=r.reserved_nano_usd;end if;
 if r.state<>'pending' then return false;end if;
 return public.ai_gateway_settle(p_user,p_request,p_lease,r.reserved_nano_usd,'uncertain');
end;
$$;
create function public.ai_gateway_settle_usage(p_user uuid,p_request uuid,p_lease uuid,p_usage jsonb)
returns boolean language plpgsql security invoker set search_path='' as $$
declare r ai_gateway_private.requests%rowtype;i integer;o integer;cost bigint;
begin
 perform 1 from ai_gateway_private.policy where singleton for update;
 if not found then return false;end if;
 select * into r from ai_gateway_private.requests where user_id=p_user and request_id=p_request and lease=p_lease for update;
 if not found or p_usage is null or jsonb_typeof(p_usage)<>'object' or
 (select count(*) from jsonb_object_keys(p_usage))<>2 or
 not p_usage ?& array['inputTokens','outputTokens'] then return false;end if;
 if jsonb_typeof(p_usage->'inputTokens') is distinct from 'number' or
 jsonb_typeof(p_usage->'outputTokens') is distinct from 'number' or
 (p_usage->>'inputTokens') !~ '^[0-9]{1,9}$' or (p_usage->>'outputTokens') !~ '^[0-9]{1,9}$' then return false;end if;
 i:=(p_usage->>'inputTokens')::integer;o:=(p_usage->>'outputTokens')::integer;
 if i<1 or i>(r.billing_snapshot->>'input_context_ceiling_tokens')::integer or
 o>(r.billing_snapshot->>'max_output_tokens')::integer then return false;end if;
 cost:=ai_gateway_private.actual_usage_cost(r.billing_snapshot,i,o);
 if r.state='succeeded' then return r.actual_input_tokens=i and r.actual_output_tokens=o and r.actual_cost_nano_usd=cost;end if;
 if r.state<>'pending' then return false;end if;
 update ai_gateway_private.totals set held_nano_usd=held_nano_usd-r.reserved_nano_usd,
 spent_nano_usd=spent_nano_usd+cost,admission_stopped=admission_stopped or cost>r.reserved_nano_usd where singleton;
 if not found then return false;end if;
 update ai_gateway_private.requests set state='succeeded',cost_nano_usd=cost,actual_input_tokens=i,
 actual_output_tokens=o,actual_cost_nano_usd=cost,settled_at=clock_timestamp()
 where user_id=p_user and request_id=p_request;
 return true;
end;
$$;
revoke all on function public.ai_gateway_estimate_reservation(uuid,uuid,uuid,integer) from public,anon,authenticated;
revoke all on function public.ai_gateway_mark_uncertain(uuid,uuid,uuid) from public,anon,authenticated;
revoke all on function public.ai_gateway_settle_usage(uuid,uuid,uuid,jsonb) from public,anon,authenticated;
grant execute on function public.ai_gateway_estimate_reservation(uuid,uuid,uuid,integer) to service_role;
grant execute on function public.ai_gateway_mark_uncertain(uuid,uuid,uuid) to service_role;
grant execute on function public.ai_gateway_settle_usage(uuid,uuid,uuid,jsonb) to service_role;
-- admission_stopped is deliberately never cleared by any gateway/recovery RPC.
-- Unknown estimated charges are NOT proof of complete real provider liability.
