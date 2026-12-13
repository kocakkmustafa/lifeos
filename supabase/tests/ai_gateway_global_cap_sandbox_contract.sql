-- LIFE-256: global concurrent ceiling vs Sandbox. Synthetic fixtures only; run
-- on a disposable LOCAL database. Each block is its own transaction and is
-- ROLLBACKed. Discovered by tool/rls_contract_check.sh. Needs 20261213000000.
\set ON_ERROR_STOP on

-- Shared fixture shape: users 1,2 Production; 3,4 Sandbox. Ceiling = 1.
-- (a) NEGATIVE: ceiling still bites Production. A pending Production request
--     makes a SECOND Production user get concurrent_limit.
begin;
insert into auth.users(id, email) values
  ('25600000-0000-4000-8000-000000000001', 'l256-p1@example.test'),
  ('25600000-0000-4000-8000-000000000002', 'l256-p2@example.test');
insert into auth.sessions(id, user_id) values
  ('25600000-0000-4000-8000-0000000000a1', '25600000-0000-4000-8000-000000000001'),
  ('25600000-0000-4000-8000-0000000000a2', '25600000-0000-4000-8000-000000000002');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('25600000-0000-4000-8000-000000000001', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p1', 'Production', now() + interval '30 days'),
  ('25600000-0000-4000-8000-000000000002', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p2', 'Production', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000001',
    '25600000-0000-4000-8000-0000000000a1', '25600000-0000-4000-8000-0000000000c1',
    repeat('a', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid', '(a) first production: ' || res::text;
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000002',
    '25600000-0000-4000-8000-0000000000a2', '25600000-0000-4000-8000-0000000000c2',
    repeat('b', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'concurrent_limit', '(a) global ceiling must still bite production: ' || res::text;
end $$;
rollback;

-- (b) A pending SANDBOX request does NOT block a Production user (ceiling = 1).
begin;
insert into auth.users(id, email) values
  ('25600000-0000-4000-8000-000000000003', 'l256-s3@example.test'),
  ('25600000-0000-4000-8000-000000000004', 'l256-p4@example.test');
insert into auth.sessions(id, user_id) values
  ('25600000-0000-4000-8000-0000000000a3', '25600000-0000-4000-8000-000000000003'),
  ('25600000-0000-4000-8000-0000000000a4', '25600000-0000-4000-8000-000000000004');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('25600000-0000-4000-8000-000000000003', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-s3', 'Sandbox', now() + interval '30 days'),
  ('25600000-0000-4000-8000-000000000004', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p4', 'Production', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000003',
    '25600000-0000-4000-8000-0000000000a3', '25600000-0000-4000-8000-0000000000c3',
    repeat('c', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid_sandbox', '(b) sandbox admitted: ' || res::text;
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000004',
    '25600000-0000-4000-8000-0000000000a4', '25600000-0000-4000-8000-0000000000c4',
    repeat('d', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid',
    '(b) pending sandbox must not block production: ' || res::text;
end $$;
rollback;

-- (c) Sandbox has its own ceiling (same value): a second sandbox user is
--     refused while one sandbox request is pending.
begin;
insert into auth.users(id, email) values
  ('25600000-0000-4000-8000-000000000005', 'l256-s5@example.test'),
  ('25600000-0000-4000-8000-000000000006', 'l256-s6@example.test');
insert into auth.sessions(id, user_id) values
  ('25600000-0000-4000-8000-0000000000a5', '25600000-0000-4000-8000-000000000005'),
  ('25600000-0000-4000-8000-0000000000a6', '25600000-0000-4000-8000-000000000006');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('25600000-0000-4000-8000-000000000005', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-s5', 'Sandbox', now() + interval '30 days'),
  ('25600000-0000-4000-8000-000000000006', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-s6', 'Sandbox', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000005',
    '25600000-0000-4000-8000-0000000000a5', '25600000-0000-4000-8000-0000000000c5',
    repeat('e', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid_sandbox', '(c) first sandbox: ' || res::text;
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000006',
    '25600000-0000-4000-8000-0000000000a6', '25600000-0000-4000-8000-0000000000c6',
    repeat('f', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'concurrent_limit', '(c) sandbox ceiling must bite sandbox: ' || res::text;
end $$;
rollback;
