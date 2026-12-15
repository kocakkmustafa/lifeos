-- LIFE-256: global concurrent ceiling vs Sandbox. Synthetic fixtures only; run
-- on a disposable LOCAL database. Each block is its own transaction and is
-- ROLLBACKed. Discovered by tool/rls_contract_check.sh. Needs 20261213000000.
\set ON_ERROR_STOP on

-- Fixtures (ceiling = 1 in every block): (a) 1,2 Production · (b) 3 Sandbox, 4 Production
-- · (c) 5,6 Sandbox · (d) 7 trial, 8 Production · (e) 9,10 Production, 11 Sandbox
-- · (f) 12 Production, 13 Sandbox.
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

-- (d) A pending TRIAL request still counts against the Production-side ceiling
--     (user 7 has no subscription → trial; user 8 Production is refused).
begin;
insert into auth.users(id, email) values
  ('25600000-0000-4000-8000-000000000007', 'l256-t7@example.test'),
  ('25600000-0000-4000-8000-000000000008', 'l256-p8@example.test');
insert into auth.sessions(id, user_id) values
  ('25600000-0000-4000-8000-0000000000a7', '25600000-0000-4000-8000-000000000007'),
  ('25600000-0000-4000-8000-0000000000a8', '25600000-0000-4000-8000-000000000008');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('25600000-0000-4000-8000-000000000008', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p8', 'Production', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000007',
    '25600000-0000-4000-8000-0000000000a7', '25600000-0000-4000-8000-0000000000c7',
    repeat('1', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'trial', '(d) trial admitted: ' || res::text;
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000008',
    '25600000-0000-4000-8000-0000000000a8', '25600000-0000-4000-8000-0000000000c8',
    repeat('2', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'concurrent_limit', '(d) pending trial must count for production: ' || res::text;
end $$;
rollback;

-- (e) A pending legacy NULL-plan row (written before 20261211020000) still counts
--     against the Production-side ceiling, and NOT against the Sandbox ceiling.
begin;
insert into auth.users(id, email) values
  ('25600000-0000-4000-8000-000000000009', 'l256-p9@example.test'),
  ('25600000-0000-4000-8000-000000000010', 'l256-p10@example.test'),
  ('25600000-0000-4000-8000-000000000011', 'l256-s11@example.test');
insert into auth.sessions(id, user_id) values
  ('25600000-0000-4000-8000-0000000000a9', '25600000-0000-4000-8000-000000000009'),
  ('25600000-0000-4000-8000-0000000000b0', '25600000-0000-4000-8000-000000000010'),
  ('25600000-0000-4000-8000-0000000000b1', '25600000-0000-4000-8000-000000000011');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('25600000-0000-4000-8000-000000000009', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p9', 'Production', now() + interval '30 days'),
  ('25600000-0000-4000-8000-000000000010', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p10', 'Production', now() + interval '30 days'),
  ('25600000-0000-4000-8000-000000000011', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-s11', 'Sandbox', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000009',
    '25600000-0000-4000-8000-0000000000a9', '25600000-0000-4000-8000-0000000000c9',
    repeat('3', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(e) first production: ' || res::text;
  -- Make it look like a legacy row: no plan label.
  update ai_gateway_private.requests set plan = null
    where user_id = '25600000-0000-4000-8000-000000000009';
  assert (select count(*) from ai_gateway_private.requests
    where user_id = '25600000-0000-4000-8000-000000000009' and plan is null) = 1, '(e) legacy row prepared';
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000010',
    '25600000-0000-4000-8000-0000000000b0', '25600000-0000-4000-8000-0000000000d0',
    repeat('4', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'concurrent_limit', '(e) pending NULL-plan row must count for production: ' || res::text;
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000011',
    '25600000-0000-4000-8000-0000000000b1', '25600000-0000-4000-8000-0000000000d1',
    repeat('5', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid_sandbox',
    '(e) pending NULL-plan row must not block sandbox: ' || res::text;
end $$;
rollback;

-- (f) A pending PRODUCTION request does NOT block a Sandbox user (mirror of (b)).
begin;
insert into auth.users(id, email) values
  ('25600000-0000-4000-8000-000000000012', 'l256-p12@example.test'),
  ('25600000-0000-4000-8000-000000000013', 'l256-s13@example.test');
insert into auth.sessions(id, user_id) values
  ('25600000-0000-4000-8000-0000000000b2', '25600000-0000-4000-8000-000000000012'),
  ('25600000-0000-4000-8000-0000000000b3', '25600000-0000-4000-8000-000000000013');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('25600000-0000-4000-8000-000000000012', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-p12', 'Production', now() + interval '30 days'),
  ('25600000-0000-4000-8000-000000000013', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l256-s13', 'Sandbox', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000012',
    '25600000-0000-4000-8000-0000000000b2', '25600000-0000-4000-8000-0000000000d2',
    repeat('6', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid', '(f) production admitted: ' || res::text;
  res := public.ai_gateway_reserve('25600000-0000-4000-8000-000000000013',
    '25600000-0000-4000-8000-0000000000b3', '25600000-0000-4000-8000-0000000000d3',
    repeat('7', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved' and res->>'plan' = 'paid_sandbox',
    '(f) pending production must not block sandbox: ' || res::text;
end $$;
rollback;
