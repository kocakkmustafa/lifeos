-- LIFE-011: global concurrency scale. Synthetic fixtures only; run on a
-- disposable LOCAL/CI database. Each block is its own transaction and is
-- ROLLBACKed. Discovered by tool/rls_contract_check.sh. Needs 20261215000000.
\set ON_ERROR_STOP on

-- Users: 1 A (Production), 2 B (Production), 3 C (Production).
-- (i) A pending row older than the 420 s window does not block another user.
begin;
insert into auth.users(id, email) values
  ('01100000-0000-4000-8000-000000000001', 'l011-a1@example.test'),
  ('01100000-0000-4000-8000-000000000002', 'l011-b1@example.test');
insert into auth.sessions(id, user_id) values
  ('01100000-0000-4000-8000-0000000000a1', '01100000-0000-4000-8000-000000000001'),
  ('01100000-0000-4000-8000-0000000000a2', '01100000-0000-4000-8000-000000000002');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('01100000-0000-4000-8000-000000000001', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-a1', 'Production', now() + interval '30 days'),
  ('01100000-0000-4000-8000-000000000002', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-b1', 'Production', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000001',
    '01100000-0000-4000-8000-0000000000a1', '01100000-0000-4000-8000-0000000000c1',
    repeat('a', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(i) first: ' || res::text;
  update ai_gateway_private.requests set created_at = now() - interval '10 minutes'
    where user_id = '01100000-0000-4000-8000-000000000001';
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000002',
    '01100000-0000-4000-8000-0000000000a2', '01100000-0000-4000-8000-0000000000c2',
    repeat('b', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(i) stale pending must not block: ' || res::text;
end $$;
rollback;

-- (ii) A's uncertain row does not block B globally but stops A (review_required).
begin;
insert into auth.users(id, email) values
  ('01100000-0000-4000-8000-000000000003', 'l011-a3@example.test'),
  ('01100000-0000-4000-8000-000000000004', 'l011-b4@example.test');
insert into auth.sessions(id, user_id) values
  ('01100000-0000-4000-8000-0000000000a3', '01100000-0000-4000-8000-000000000003'),
  ('01100000-0000-4000-8000-0000000000a4', '01100000-0000-4000-8000-000000000004');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('01100000-0000-4000-8000-000000000003', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-a3', 'Production', now() + interval '30 days'),
  ('01100000-0000-4000-8000-000000000004', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-b4', 'Production', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 1 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000003',
    '01100000-0000-4000-8000-0000000000a3', '01100000-0000-4000-8000-0000000000c3',
    repeat('c', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(ii) first: ' || res::text;
  -- A non-pending row must carry cost and settled_at (20261016094622 check).
  update ai_gateway_private.requests
     set state = 'uncertain', cost_nano_usd = reserved_nano_usd, settled_at = now()
   where user_id = '01100000-0000-4000-8000-000000000003';
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000004',
    '01100000-0000-4000-8000-0000000000a4', '01100000-0000-4000-8000-0000000000c4',
    repeat('d', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(ii) uncertain must not block others: ' || res::text;
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000003',
    '01100000-0000-4000-8000-0000000000a3', '01100000-0000-4000-8000-0000000000c5',
    repeat('e', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'review_required', '(ii) A must be stopped: ' || res::text;
end $$;
rollback;

-- (iii) Fresh pending rows fill the ceiling (2) -> third user gets concurrent_limit.
begin;
insert into auth.users(id, email) values
  ('01100000-0000-4000-8000-000000000005', 'l011-u5@example.test'),
  ('01100000-0000-4000-8000-000000000006', 'l011-u6@example.test'),
  ('01100000-0000-4000-8000-000000000007', 'l011-u7@example.test');
insert into auth.sessions(id, user_id) values
  ('01100000-0000-4000-8000-0000000000a5', '01100000-0000-4000-8000-000000000005'),
  ('01100000-0000-4000-8000-0000000000a6', '01100000-0000-4000-8000-000000000006'),
  ('01100000-0000-4000-8000-0000000000a7', '01100000-0000-4000-8000-000000000007');
insert into public.subscriptions(user_id, store, product_id, tier, period, status,
  original_transaction_id, environment, expires_at) values
  ('01100000-0000-4000-8000-000000000005', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-u5', 'Production', now() + interval '30 days'),
  ('01100000-0000-4000-8000-000000000006', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-u6', 'Production', now() + interval '30 days'),
  ('01100000-0000-4000-8000-000000000007', 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l011-u7', 'Production', now() + interval '30 days');
update ai_gateway_private.policy set enabled = true, global_concurrent_requests = 2 where singleton;
do $$
declare
  ver uuid := (select version from ai_gateway_private.policy where singleton);
  res jsonb;
begin
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000005',
    '01100000-0000-4000-8000-0000000000a5', '01100000-0000-4000-8000-0000000000c6',
    repeat('1', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(iii) first: ' || res::text;
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000006',
    '01100000-0000-4000-8000-0000000000a6', '01100000-0000-4000-8000-0000000000c7',
    repeat('2', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'reserved', '(iii) second: ' || res::text;
  res := public.ai_gateway_reserve('01100000-0000-4000-8000-000000000007',
    '01100000-0000-4000-8000-0000000000a7', '01100000-0000-4000-8000-0000000000c8',
    repeat('3', 64), ver, 'journal_extract');
  assert res->>'outcome' = 'concurrent_limit', '(iii) fresh pending must fill ceiling: ' || res::text;
end $$;
rollback;

-- (iv) global_concurrent_requests accepts 64, rejects 65 (and 0).
begin;
update ai_gateway_private.policy set global_concurrent_requests = 64 where singleton;
do $$
begin
  assert (select global_concurrent_requests from ai_gateway_private.policy where singleton) = 64,
    '(iv) 64 accepted';
  begin
    update ai_gateway_private.policy set global_concurrent_requests = 65 where singleton;
    raise exception '(iv) 65 must be rejected';
  exception when check_violation then null;
  end;
  begin
    update ai_gateway_private.policy set global_concurrent_requests = 0 where singleton;
    raise exception '(iv) 0 must be rejected';
  exception when check_violation then null;
  end;
end $$;
rollback;

-- (v) Per-user concurrent_requests range is unchanged (1..4): 4 accepted, 5 rejected.
begin;
do $$
begin
  update ai_gateway_private.policy set concurrent_requests = 4 where singleton;
  begin
    update ai_gateway_private.policy set concurrent_requests = 5 where singleton;
    raise exception '(v) 5 must be rejected';
  exception when check_violation then null;
  end;
end $$;
rollback;
