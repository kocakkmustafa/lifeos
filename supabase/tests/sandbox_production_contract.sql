-- YENI-7 Sandbox / production separation contract. Synthetic fixtures only: run
-- on a disposable LOCAL database, never production. Discovered by
-- tool/rls_contract_check.sh. Everything is ROLLBACKed.
-- Out of scope here: gateway HTTP behaviour (Deno tests) and the RTDN ledger
-- label (supabase/functions/google-rtdn/environment_test.ts).
\set ON_ERROR_STOP on
begin;

insert into auth.users(id, email) values
  ('71700000-0000-4000-8000-000000000001', 'sbx-only@example.test'),
  ('71700000-0000-4000-8000-000000000002', 'prod-only@example.test'),
  ('71700000-0000-4000-8000-000000000003', 'both@example.test'),
  ('71700000-0000-4000-8000-000000000004', 'null-env@example.test');
insert into auth.sessions(id, user_id) values
  ('71700000-0000-4000-8000-0000000000a1', '71700000-0000-4000-8000-000000000001'),
  ('71700000-0000-4000-8000-0000000000a2', '71700000-0000-4000-8000-000000000002'),
  ('71700000-0000-4000-8000-0000000000a3', '71700000-0000-4000-8000-000000000003'),
  ('71700000-0000-4000-8000-0000000000a4', '71700000-0000-4000-8000-000000000004');

-- Active Pro subscriptions, one environment per fixture user (user 3 has both).
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('71700000-0000-4000-8000-000000000001', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'yeni7-sbx-1', 'Sandbox', now() + interval '30 days'),
  ('71700000-0000-4000-8000-000000000002', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'yeni7-prod-2', 'Production', now() + interval '30 days'),
  ('71700000-0000-4000-8000-000000000003', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'yeni7-sbx-3', 'Sandbox', now() + interval '30 days'),
  ('71700000-0000-4000-8000-000000000003', 'google', 'lifeos.premium.yearly', 'pro', 'yearly', 'active', 'yeni7-prod-3', 'Production', now() + interval '300 days'),
  ('71700000-0000-4000-8000-000000000004', 'google', 'com.mustafakaankocak.lifeos.pro.lifetime', 'pro', 'lifetime', 'active', 'yeni7-null-4', null, null);

-- Varsayılan global_concurrent_requests = 1: bekleyen sandbox isteği (a) üretim
-- isteğini (b) global tavanla reddederdi; sözleşme tavanı değil plan etiketini sınar.
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 4 where singleton;

do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
  prod_before bigint;
  prod_after bigint;
begin
  -- (a) Sandbox-only active subscription: still admitted, labelled paid_sandbox.
  res := public.ai_gateway_reserve('71700000-0000-4000-8000-000000000001',
    '71700000-0000-4000-8000-0000000000a1', '71700000-0000-4000-8000-0000000000c1',
    repeat('a', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', 'sandbox subscription must still be admitted: ' || res::text;
  assert res->>'plan' = 'paid_sandbox', 'sandbox plan label: ' || res::text;
  assert (select plan from ai_gateway_private.requests
           where request_id = '71700000-0000-4000-8000-0000000000c1') = 'paid_sandbox',
    'sandbox plan recorded on the request row';

  -- (b) Production-only: plan paid.
  res := public.ai_gateway_reserve('71700000-0000-4000-8000-000000000002',
    '71700000-0000-4000-8000-0000000000a2', '71700000-0000-4000-8000-0000000000c2',
    repeat('b', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid',
    'production plan label: ' || res::text;

  -- Both environments: Production wins.
  res := public.ai_gateway_reserve('71700000-0000-4000-8000-000000000003',
    '71700000-0000-4000-8000-0000000000a3', '71700000-0000-4000-8000-0000000000c3',
    repeat('c', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid',
    'production wins over sandbox: ' || res::text;

  -- (c) NULL-environment row never authorizes as a subscription: the user falls
  --     to the trial, and is never labelled paid or paid_sandbox.
  res := public.ai_gateway_reserve('71700000-0000-4000-8000-000000000004',
    '71700000-0000-4000-8000-0000000000a4', '71700000-0000-4000-8000-0000000000c4',
    repeat('d', 64), ver, 'journal_extract');
  assert res->>'plan' = 'trial', 'NULL environment is not paid: ' || res::text;

  -- (c) Production counter ignores Sandbox and trial requests.
  assert (select requests from ai_gateway_private.v_request_counters_by_plan where plan = 'paid') = 2,
    'production counter counts only Production-labelled requests (users 2 and 3)';
  assert (select requests from ai_gateway_private.v_request_counters_by_plan where plan = 'paid_sandbox') = 1,
    'sandbox counted apart';
  assert (select requests from ai_gateway_private.v_request_counters_by_plan where plan = 'trial') = 1,
    'trial counted apart';

  -- (c) Subscriber report: NULL and Sandbox rows add nothing to production.
  assert (select production from public.v_subscribers_by_environment) = 2, 'production subscribers';
  assert (select sandbox from public.v_subscribers_by_environment) = 2, 'sandbox subscribers';
  assert (select unknown from public.v_subscribers_by_environment) = 1, 'unknown subscribers';

  -- (d) Old Production behaviour unchanged: a second request is still bounded by
  --     the per-user brakes (concurrent_limit while the first is pending).
  res := public.ai_gateway_reserve('71700000-0000-4000-8000-000000000002',
    '71700000-0000-4000-8000-0000000000a2', '71700000-0000-4000-8000-0000000000c5',
    repeat('e', 64), ver, 'journal_extract');
  assert res->>'outcome' in ('concurrent_limit','rate_limit'),
    'production brakes unchanged: ' || res::text;
  assert (select count(*) from ai_gateway_private.requests
           where user_id = '71700000-0000-4000-8000-000000000002') = 1,
    'a refused request leaves no row';
end $$;

-- Ledger environment: only the three explicit values (or NULL) are accepted.
do $$
begin
  insert into public.webhook_events(store, event_id, environment)
    values ('google', 'yeni7-env-ok', 'Sandbox');
  begin
    insert into public.webhook_events(store, event_id, environment)
      values ('google', 'yeni7-env-bad', 'Staging');
    assert false, 'environment CHECK must reject unknown values';
  exception when check_violation then null;
  end;
end $$;

-- Client roles cannot read the new views.
do $$
declare client_role text;
begin
  foreach client_role in array array['anon', 'authenticated'] loop
    assert not has_table_privilege(client_role, 'public.v_subscribers_by_environment', 'SELECT'),
      'subscriber report not readable by ' || client_role;
    assert not has_table_privilege(client_role, 'ai_gateway_private.v_request_counters_by_plan', 'SELECT'),
      'request counters not readable by ' || client_role;
  end loop;
end $$;

rollback;
