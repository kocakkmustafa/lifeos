-- LIFE-097: public.ai_gateway_purge_expired_requests(interval, integer) contract.
-- Synthetic data, disposable LOCAL database; everything is ROLLED BACK.
-- Needs 20261216200000 and 20261223170000 (L2-140: every settled row goes). tool/ci_local_extra.sh finds supabase/tests/*.sql itself.
--
-- Measured:
--   (a) catalog: invoker, search_path pinned to '', retention has NO default,
--       only service_role may execute (public/anon/authenticated may not).
--   (b) anon and authenticated calls fail with 42501 (app users cannot purge).
--   (c) old rows that are no longer open go, with their receipt and review
--       rows (succeeded, and uncertain once reconciled or quarantined);
--       new rows, pending and open uncertain rows stay.
--   (d) the batch limit holds and the oldest rows go first.
--   (e) bad arguments fail with 22023 (null, under the 8-day floor, batch bounds).
--   (f) the money totals are not touched.
\set ON_ERROR_STOP on
begin;

-- (a) Catalog.
do $$
declare
  f regprocedure := 'public.ai_gateway_purge_expired_requests(interval,integer)'::regprocedure;
  r text;
begin
  assert not (select prosecdef from pg_proc where oid = f), '(a) must be SECURITY INVOKER';
  assert (select proconfig from pg_proc where oid = f) = array['search_path=""'],
    '(a) search_path must be pinned to empty';
  assert (select pronargdefaults from pg_proc where oid = f) = 1,
    '(a) only p_max_rows may have a default; retention must be given by the caller';
  assert pg_get_function_result(f) = 'integer', '(a) must return the deleted row count';
  foreach r in array array['public','anon','authenticated'] loop
    assert not has_function_privilege(r, f, 'execute'), '(a) ' || r || ' must not execute the purge';
  end loop;
  assert has_function_privilege('service_role', f, 'execute'), '(a) service_role must execute the purge';
end $$;

-- (b) App users cannot call it.
set local role anon;
do $$
begin
  begin
    perform public.ai_gateway_purge_expired_requests(interval '30 days');
    raise exception '(b) anon purge accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

set local role authenticated;
do $$
begin
  begin
    perform public.ai_gateway_purge_expired_requests(interval '30 days', 10);
    raise exception '(b) authenticated purge accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

-- Synthetic data. a1, a2, a6, a7, a8 and a9 are the purge targets in (c).
delete from ai_gateway_private.requests;
insert into auth.users(id) values ('09700000-0000-4000-8000-000000000001');
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at,
  terminal_verified_at, quarantined_at) values
  -- a1 succeeded, 41 days old: deleted.
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a1','09700000-0000-4000-8000-0000000000b1',
    repeat('1',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 500,
    now() - interval '41 days', now() - interval '41 days', null, null),
  -- a2 succeeded, created 40 days ago, settled 1 day ago: deleted (age = created_at).
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a2','09700000-0000-4000-8000-0000000000b1',
    repeat('2',64), gen_random_uuid(), 'journal_extract', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 700,
    now() - interval '40 days', now() - interval '1 day', null, null),
  -- a10 succeeded, created 20 days ago, settled 40 days ago: kept (age = created_at).
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-000000000a10','09700000-0000-4000-8000-0000000000b1',
    repeat('0',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 500,
    now() - interval '20 days', now() - interval '40 days', null, null),
  -- a3 succeeded, 1 day old: kept (inside retention).
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a3','09700000-0000-4000-8000-0000000000b1',
    repeat('3',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 500,
    now() - interval '1 day', now() - interval '1 day', null, null),
  -- a5 uncertain, open, 40 days old: kept (review queue / retry block).
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a5','09700000-0000-4000-8000-0000000000b1',
    repeat('5',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'uncertain', 1000,
    now() - interval '40 days', now() - interval '40 days', null, null),
  -- a6 uncertain, quarantined (with review row), 40 days old: deleted with its review row.
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a6','09700000-0000-4000-8000-0000000000b1',
    repeat('6',64), gen_random_uuid(), 'ask', '{}'::jsonb, '09700000-0000-4000-8000-0000000000c6', 1000, 'uncertain', 1000,
    now() - interval '40 days', now() - interval '40 days', null, now() - interval '39 days'),
  -- a7 uncertain, reconciled (with receipt row), 40 days old: deleted with its receipt row.
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a7','09700000-0000-4000-8000-0000000000b1',
    repeat('7',64), gen_random_uuid(), 'ask', '{}'::jsonb, '09700000-0000-4000-8000-0000000000c7', 1000, 'uncertain', 1000,
    now() - interval '40 days', now() - interval '40 days', now() - interval '39 days', null),
  -- a8 succeeded, 40 days old, with a receipt row: deleted with it.
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a8','09700000-0000-4000-8000-0000000000b1',
    repeat('8',64), gen_random_uuid(), 'ask', '{}'::jsonb, '09700000-0000-4000-8000-0000000000c8', 1000, 'succeeded', 500,
    now() - interval '40 days', now() - interval '40 days', null, null),
  -- a9 succeeded, 40 days old, with a review row: deleted with it.
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a9','09700000-0000-4000-8000-0000000000b1',
    repeat('9',64), gen_random_uuid(), 'ask', '{}'::jsonb, '09700000-0000-4000-8000-0000000000c9', 1000, 'succeeded', 500,
    now() - interval '40 days', now() - interval '40 days', null, null);
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at) values
  -- a4 pending, 40 days old: kept (held money).
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a4','09700000-0000-4000-8000-0000000000b1',
    repeat('4',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'pending', null,
    now() - interval '40 days', null);
insert into ai_gateway_private.manual_reviews(user_id, request_id, lease, review_ref, decision) values
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a6',
    '09700000-0000-4000-8000-0000000000c6', gen_random_uuid(), 'unknown_charged_no_retry'),
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a9',
    '09700000-0000-4000-8000-0000000000c9', gen_random_uuid(), 'unknown_charged_no_retry');
insert into ai_gateway_private.terminal_receipts(user_id, request_id, lease, provider_request_id, message_id, receipt) values
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a7',
    '09700000-0000-4000-8000-0000000000c7', 'fixture-req-a7', 'fixture-msg-a7', '{}'::jsonb),
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000a8',
    '09700000-0000-4000-8000-0000000000c8', 'fixture-req-a8', 'fixture-msg-a8', '{}'::jsonb);

create temp table _purge_totals_before on commit drop as
  select held_nano_usd, spent_nano_usd from ai_gateway_private.totals where singleton;

-- (c) a1, a2, a6, a7, a8 and a9 go; a3, a4, a5 and a10 stay.
set local role service_role;
do $$
declare n int;
begin
  n := public.ai_gateway_purge_expired_requests(interval '30 days', 1000);
  assert n = 6, '(c) expected 6 deleted rows, got ' || n;
  assert not exists (select 1 from ai_gateway_private.requests where request_id in
    ('09700000-0000-4000-8000-0000000000a1','09700000-0000-4000-8000-0000000000a2',
     '09700000-0000-4000-8000-0000000000a6','09700000-0000-4000-8000-0000000000a7',
     '09700000-0000-4000-8000-0000000000a8','09700000-0000-4000-8000-0000000000a9')),
    '(c) an old settled row was not deleted';
  assert (select count(*) from ai_gateway_private.requests where request_id in
    ('09700000-0000-4000-8000-0000000000a3','09700000-0000-4000-8000-0000000000a4',
     '09700000-0000-4000-8000-0000000000a5','09700000-0000-4000-8000-000000000a10')) = 4,
    '(c) a new, pending or open uncertain row was deleted';
  assert (select count(*) from ai_gateway_private.manual_reviews) = 0, '(c) a review row of a deleted request stayed';
  assert (select count(*) from ai_gateway_private.terminal_receipts) = 0, '(c) a receipt row of a deleted request stayed';
  -- A second run finds nothing more.
  n := public.ai_gateway_purge_expired_requests(interval '30 days');
  assert n = 0, '(c) second run deleted ' || n;
  -- The floor itself is accepted: a10 (20 days old) goes, a3 (1 day old) stays.
  n := public.ai_gateway_purge_expired_requests(interval '8 days');
  assert n = 1, '(c) 8-day run deleted ' || n;
  assert not exists (select 1 from ai_gateway_private.requests
    where request_id = '09700000-0000-4000-8000-000000000a10'), '(c) 8-day run kept a10';
  assert exists (select 1 from ai_gateway_private.requests
    where request_id = '09700000-0000-4000-8000-0000000000a3'), '(c) 8-day run deleted a3';
end $$;
reset role;

-- (d) Batch limit, oldest first. Inserted newest first, so heap/insert order
-- would pick the wrong rows if the ORDER BY were missing.
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at) values
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000d3','09700000-0000-4000-8000-0000000000b1',
    repeat('c',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 500,
    now() - interval '45 days', now() - interval '45 days');
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at) values
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000d2','09700000-0000-4000-8000-0000000000b1',
    repeat('b',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 500,
    now() - interval '50 days', now() - interval '50 days');
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at) values
  ('09700000-0000-4000-8000-000000000001','09700000-0000-4000-8000-0000000000d1','09700000-0000-4000-8000-0000000000b1',
    repeat('a',64), gen_random_uuid(), 'ask', '{}'::jsonb, gen_random_uuid(), 1000, 'succeeded', 500,
    now() - interval '60 days', now() - interval '60 days');
set local role service_role;
do $$
declare n int;
begin
  n := public.ai_gateway_purge_expired_requests(interval '30 days', 2);
  assert n = 2, '(d) batch of 2 deleted ' || n;
  assert exists (select 1 from ai_gateway_private.requests
    where request_id = '09700000-0000-4000-8000-0000000000d3'), '(d) newest old row went before older ones';
  n := public.ai_gateway_purge_expired_requests(interval '30 days', 2);
  assert n = 1, '(d) remainder deleted ' || n;
end $$;
reset role;

-- (e) Bad arguments: 22023.
set local role service_role;
do $$
declare
  calls text[] := array[
    'select public.ai_gateway_purge_expired_requests(null)',
    'select public.ai_gateway_purge_expired_requests(interval ''7 days 23:59:59'')',
    'select public.ai_gateway_purge_expired_requests(interval ''-30 days'')',
    -- Compares as 8 days (year = 360 days) but cuts only 2-3 calendar days back.
    'select public.ai_gateway_purge_expired_requests(interval ''-1 year 368 days'')',
    'select public.ai_gateway_purge_expired_requests(interval ''30 days'', 0)',
    'select public.ai_gateway_purge_expired_requests(interval ''30 days'', 50001)',
    'select public.ai_gateway_purge_expired_requests(interval ''30 days'', null)'];
  c text;
begin
  foreach c in array calls loop
    begin
      execute c;
      raise exception '(e) accepted: %', c;
    exception when invalid_parameter_value then null;
    end;
  end loop;
end $$;
reset role;

-- (f) Money totals untouched.
do $$
begin
  assert (select (t.held_nano_usd, t.spent_nano_usd) = (b.held_nano_usd, b.spent_nano_usd)
    from ai_gateway_private.totals t, _purge_totals_before b where t.singleton),
    '(f) purge changed the money totals';
end $$;

rollback;
