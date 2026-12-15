-- LIFE-010: public.ai_gateway_uncertain_review_queue() / ai_gateway_admission_stopped()
-- contract. Synthetic data, disposable LOCAL database; everything is ROLLED BACK.
-- Needs 20261215100000. tool/ci_local_extra.sh finds supabase/tests/*.sql itself.
\set ON_ERROR_STOP on
begin;

-- (a) Privileges: anon/authenticated/public cannot execute; service_role can.
do $$
declare f text; r text;
begin
  foreach f in array array['public.ai_gateway_uncertain_review_queue()', 'public.ai_gateway_admission_stopped()'] loop
    foreach r in array array['anon','authenticated'] loop
      assert not has_function_privilege(r, f, 'execute'), '(a) ' || r || ' must not execute ' || f;
    end loop;
    assert has_function_privilege('service_role', f, 'execute'), '(a) service_role must execute ' || f;
  end loop;
end $$;

-- (b) anon and authenticated calls fail with insufficient_privilege (42501).
set local role anon;
do $$
begin
  begin
    perform * from public.ai_gateway_uncertain_review_queue();
    raise exception '(b) anon queue accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.ai_gateway_admission_stopped();
    raise exception '(b) anon admission_stopped accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

set local role authenticated;
do $$
begin
  begin
    perform * from public.ai_gateway_uncertain_review_queue();
    raise exception '(b) authenticated queue accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.ai_gateway_admission_stopped();
    raise exception '(b) authenticated admission_stopped accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

-- (c) Result columns: exactly the identifier/money set, no text-bearing column.
do $$
declare res text;
begin
  res := pg_get_function_result('public.ai_gateway_uncertain_review_queue()'::regprocedure);
  assert res !~* '(prompt|text_|_text|response|content|digest|payload|message|body)',
    '(c) text-bearing column in result: ' || res;
  assert (select array_agg(a order by o) from unnest(
      (select proargnames from pg_proc where oid = 'public.ai_gateway_uncertain_review_queue()'::regprocedure))
      with ordinality as t(a, o)
      where a is not null)
    = array['user_id','request_id','lease','task','model','reserved_nano_usd','cost_nano_usd','created_at','age_seconds'],
    '(c) unexpected column set: ' || res;
end $$;

-- (d) Synthetic data.
delete from ai_gateway_private.requests;
insert into auth.users(id) values ('01000000-0000-4000-8000-000000000001');
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at,
  terminal_verified_at) values
  -- A uncertain, open: must be listed (oldest).
  ('01000000-0000-4000-8000-000000000001','01000000-0000-4000-8000-0000000000a1','01000000-0000-4000-8000-0000000000b1',
    repeat('a',64), gen_random_uuid(), 'ask', '{"model":"fixture-model"}'::jsonb,
    '01000000-0000-4000-8000-0000000000c1', 1000, 'uncertain', 1000,
    now() - interval '2 hours', now() - interval '2 hours', null),
  -- B uncertain, open: must be listed (newer).
  ('01000000-0000-4000-8000-000000000001','01000000-0000-4000-8000-0000000000a2','01000000-0000-4000-8000-0000000000b1',
    repeat('b',64), gen_random_uuid(), 'journal_extract', '{"model":"fixture-model"}'::jsonb,
    '01000000-0000-4000-8000-0000000000c2', 2000, 'uncertain', 2000,
    now() - interval '1 hour', now() - interval '1 hour', null),
  -- C uncertain but terminal_verified_at set: must NOT be listed.
  ('01000000-0000-4000-8000-000000000001','01000000-0000-4000-8000-0000000000a3','01000000-0000-4000-8000-0000000000b1',
    repeat('c',64), gen_random_uuid(), 'ask', '{"model":"fixture-model"}'::jsonb,
    '01000000-0000-4000-8000-0000000000c3', 1000, 'uncertain', 1000,
    now() - interval '3 hours', now() - interval '3 hours', now() - interval '1 hour'),
  -- D succeeded: must NOT be listed.
  ('01000000-0000-4000-8000-000000000001','01000000-0000-4000-8000-0000000000a4','01000000-0000-4000-8000-0000000000b1',
    repeat('d',64), gen_random_uuid(), 'ask', '{"model":"fixture-model"}'::jsonb,
    '01000000-0000-4000-8000-0000000000c4', 1000, 'succeeded', 500,
    now() - interval '4 hours', now() - interval '4 hours', null);
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, lease, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at) values
  -- E pending: must NOT be listed.
  ('01000000-0000-4000-8000-000000000001','01000000-0000-4000-8000-0000000000a5','01000000-0000-4000-8000-0000000000b1',
    repeat('e',64), gen_random_uuid(), 'ask', '{"model":"fixture-model"}'::jsonb,
    '01000000-0000-4000-8000-0000000000c5', 1000, 'pending', null, now() - interval '5 hours', null);
update ai_gateway_private.totals set admission_stopped = false where singleton;

-- (e) service_role reads: only A and B, oldest first, with expected values.
set local role service_role;
do $$
declare q record; n int;
begin
  select count(*) into n from public.ai_gateway_uncertain_review_queue();
  assert n = 2, '(e) expected 2 queue rows, got ' || n;
  select * into q from public.ai_gateway_uncertain_review_queue() limit 1;
  assert q.request_id = '01000000-0000-4000-8000-0000000000a1'
    and q.user_id = '01000000-0000-4000-8000-000000000001'
    and q.lease = '01000000-0000-4000-8000-0000000000c1'
    and q.task = 'ask' and q.model = 'fixture-model'
    and q.reserved_nano_usd = 1000 and q.cost_nano_usd = 1000
    and q.age_seconds between 7199 and 7260, '(e) row A mismatch: ' || q::text;
  assert not exists (select 1 from public.ai_gateway_uncertain_review_queue()
    where request_id in ('01000000-0000-4000-8000-0000000000a3','01000000-0000-4000-8000-0000000000a4',
                         '01000000-0000-4000-8000-0000000000a5')),
    '(e) terminal-verified, succeeded or pending row must not be listed';
  assert public.ai_gateway_admission_stopped() is false, '(e) admission_stopped should be false';
end $$;
reset role;

-- (f) After ai_gateway_quarantine the row leaves the queue.
set local role service_role;
do $$
begin
  assert public.ai_gateway_quarantine('01000000-0000-4000-8000-000000000001',
    '01000000-0000-4000-8000-0000000000a1', '01000000-0000-4000-8000-0000000000c1',
    '01000000-0000-4000-8000-0000000000d1') is true, '(f) quarantine refused';
  assert (select count(*) from public.ai_gateway_uncertain_review_queue()) = 1, '(f) expected 1 row after quarantine';
  assert not exists (select 1 from public.ai_gateway_uncertain_review_queue()
    where request_id = '01000000-0000-4000-8000-0000000000a1'), '(f) quarantined row still listed';
end $$;
reset role;

-- (g) admission_stopped is reported (even with an empty queue).
update ai_gateway_private.totals set admission_stopped = true where singleton;
delete from ai_gateway_private.requests;
set local role service_role;
do $$
begin
  assert (select count(*) from public.ai_gateway_uncertain_review_queue()) = 0, '(g) queue should be empty';
  assert public.ai_gateway_admission_stopped() is true, '(g) admission_stopped should be true';
end $$;
reset role;

rollback;
