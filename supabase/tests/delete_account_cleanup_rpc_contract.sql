-- LIFE-192: public.delete_account_cleanup_step(uuid, text) contract.
-- Synthetic LOCAL disposable database only. Never production. Everything is
-- rolled back at the end.
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/delete_account_cleanup_rpc_contract.sql
-- The step order below is cleanupSteps in
-- supabase/functions/delete-account/deletion_contract.ts (the Deno test
-- deletion_cleanup_rpc_test.ts keeps that list equal to the function body).
\set ON_ERROR_STOP on
begin;

-- (a) Catalogue: definer, pinned empty search_path, EXECUTE only for service_role.
do $catalog$
declare
  fn regprocedure := 'public.delete_account_cleanup_step(uuid,text)'::regprocedure;
begin
  if not (select prosecdef from pg_proc where oid = fn) then
    raise exception 'delete_account_cleanup_step is not SECURITY DEFINER';
  end if;
  if not (coalesce((select proconfig from pg_proc where oid = fn), array[]::text[])
          @> array['search_path=""']) then
    raise exception 'delete_account_cleanup_step has no empty pinned search_path';
  end if;
  if has_function_privilege('anon', fn, 'EXECUTE')
     or has_function_privilege('authenticated', fn, 'EXECUTE') then
    raise exception 'a client role can EXECUTE delete_account_cleanup_step';
  end if;
  if exists (select 1 from pg_proc p,
               lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
              where p.oid = fn and a.grantee = 0 and a.privilege_type = 'EXECUTE') then
    raise exception 'PUBLIC can EXECUTE delete_account_cleanup_step';
  end if;
  if not has_function_privilege('service_role', fn, 'EXECUTE') then
    raise exception 'service_role cannot EXECUTE delete_account_cleanup_step';
  end if;
end
$catalog$;
\echo 'PASS catalogue: definer, search_path="", EXECUTE only for service_role'

-- Fixtures: user A (to be erased) and user B (must survive untouched).
insert into auth.users(id, email) values
  ('92100000-0000-0000-0000-000000000001', 'cleanup-a@example.test'),
  ('92100000-0000-0000-0000-000000000002', 'cleanup-b@example.test');
insert into public.trackers(id, user_id, title) values
  ('92100000-0000-0000-0000-000000000101', '92100000-0000-0000-0000-000000000001', 'A'),
  ('92100000-0000-0000-0000-000000000102', '92100000-0000-0000-0000-000000000002', 'B');
insert into public.tracker_entries(id, user_id, tracker_id, occurred_at, value_text) values
  ('92100000-0000-0000-0000-000000000201', '92100000-0000-0000-0000-000000000001', '92100000-0000-0000-0000-000000000101', now(), 'A'),
  ('92100000-0000-0000-0000-000000000202', '92100000-0000-0000-0000-000000000002', '92100000-0000-0000-0000-000000000102', now(), 'B');
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, store_event_at) values
  ('92100000-0000-0000-0000-000000000001', 'apple', 'p1', 'plus', 'monthly', 'active', 'cleanup-rpc-a', now()),
  ('92100000-0000-0000-0000-000000000002', 'apple', 'p2', 'plus', 'monthly', 'active', 'cleanup-rpc-b', now());
insert into public.households(id, owner_id, name) values
  ('92100000-0000-0000-0000-000000000301', '92100000-0000-0000-0000-000000000001', 'A household'),
  ('92100000-0000-0000-0000-000000000302', '92100000-0000-0000-0000-000000000002', 'B household');
insert into public.household_members(household_id, user_id, role) values
  ('92100000-0000-0000-0000-000000000302', '92100000-0000-0000-0000-000000000001', 'partner'),
  ('92100000-0000-0000-0000-000000000302', '92100000-0000-0000-0000-000000000002', 'owner');
-- B's household: an invitation B issued and A consumed (must survive, link
-- nulled), and one A issued (must be deleted).
insert into public.household_invitations(household_id, code, invited_by, consumed_by, consumed_at) values
  ('92100000-0000-0000-0000-000000000302', 'cleanup-surviving-invite', '92100000-0000-0000-0000-000000000002', '92100000-0000-0000-0000-000000000001', now()),
  ('92100000-0000-0000-0000-000000000302', 'cleanup-deleted-invite', '92100000-0000-0000-0000-000000000001', null, null);
-- YENI-72 ledger fixtures. A1: A's error row with a replayable payload and the
-- id inside an error message and a second payload field. A2: A's row with a
-- non-object payload and no detail (must not make the step fail). B1: B's row
-- (untouched). H1: a row already detached from its owner (user_id NULL) whose
-- payload still names A, standing in for the history of earlier deletions
-- (untouched: separately gated). C1: user C, whose id has hex letters, stored in
-- upper case (the redaction is case-insensitive).
insert into auth.users(id, email) values
  ('92100000-0000-0000-0000-0000000000cd', 'cleanup-c@example.test');
insert into public.webhook_events(store, event_id, user_id, outcome, detail, redrive_payload) values
  ('apple', 'yeni72-a1', '92100000-0000-0000-0000-000000000001', 'error',
   '{"message": "Key (user_id)=(92100000-0000-0000-0000-000000000001) is not present", "subtype": "RENEW"}',
   '{"user_id": "92100000-0000-0000-0000-000000000001", "store": "apple", "product_id": "p1", "original_transaction_id": "cleanup-rpc-a", "note": "92100000-0000-0000-0000-000000000001"}'),
  ('google', 'yeni72-a2', '92100000-0000-0000-0000-000000000001', 'applied',
   null,
   '["92100000-0000-0000-0000-000000000001"]'),
  ('apple', 'yeni72-b1', '92100000-0000-0000-0000-000000000002', 'error',
   '{"message": "92100000-0000-0000-0000-000000000002"}',
   '{"user_id": "92100000-0000-0000-0000-000000000002", "store": "apple"}'),
  ('apple', 'yeni72-h1', null, 'applied',
   null,
   '{"user_id": "92100000-0000-0000-0000-000000000001", "store": "apple"}'),
  ('google', 'yeni72-c1', '92100000-0000-0000-0000-0000000000cd', 'error',
   '{"message": "owner 92100000-0000-0000-0000-0000000000CD missing"}',
   '{"user_id": "92100000-0000-0000-0000-0000000000CD", "store": "google"}'),
  -- A3: A's already given-up row whose last error text names A.
  ('google', 'yeni72-a3', '92100000-0000-0000-0000-000000000001', 'dead_letter',
   null,
   '{"user_id": "92100000-0000-0000-0000-000000000001", "store": "google"}');
update public.webhook_events
   set redrive_last_error = 'fk: owner 92100000-0000-0000-0000-000000000001 missing'
 where event_id = 'yeni72-a3';
do $fixtures$
declare t text;
begin
  foreach t in array array['user_profiles', 'weekly_insights', 'ai_memory_facts', 'device_health_kit'] loop
    execute format('insert into public.%I(user_id) values($1),($2)', t)
      using '92100000-0000-0000-0000-000000000001'::uuid, '92100000-0000-0000-0000-000000000002'::uuid;
  end loop;
end
$fixtures$;

-- (b) Client roles are refused at the door (42501), not misreported as no-ops.
set local role anon;
do $anon$
begin
  begin
    perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'profile');
    raise exception using errcode = 'P0002', message = 'anon cleanup accepted';
  exception when insufficient_privilege then null;
  end;
end
$anon$;
reset role;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"92100000-0000-0000-0000-000000000001","role":"authenticated"}', true);
do $auth$
begin
  begin
    -- Even the caller's own id: the RPC is not a client surface.
    perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'profile');
    raise exception using errcode = 'P0002', message = 'authenticated cleanup accepted';
  exception when insufficient_privilege then null;
  end;
end
$auth$;
reset role;
do $untouched$
begin
  if (select count(*) from public.user_profiles where user_id in
        ('92100000-0000-0000-0000-000000000001', '92100000-0000-0000-0000-000000000002')) <> 2 then
    raise exception 'a refused client call still changed data';
  end if;
end
$untouched$;
\echo 'PASS anon/authenticated: 42501 and no data change'

-- (d) Bad input is an error (22023), as the service role, and changes nothing.
set local role service_role;
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
do $bad$
begin
  begin
    perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'no-such-step');
    raise exception using errcode = 'P0002', message = 'unknown step accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.delete_account_cleanup_step(null::uuid, 'profile');
    raise exception using errcode = 'P0002', message = 'null user accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', null);
    raise exception using errcode = 'P0002', message = 'null step accepted';
  exception when invalid_parameter_value then null;
  end;
end
$bad$;
reset role;
do $badchanged$
begin
  if (select count(*) from public.user_profiles where user_id in
        ('92100000-0000-0000-0000-000000000001', '92100000-0000-0000-0000-000000000002')) <> 2 then
    raise exception 'a rejected call still changed data';
  end if;
end
$badchanged$;
\echo 'PASS bad input: unknown step, null user, null step are 22023 and change nothing'

-- (c) service_role runs the 12 steps in cleanupSteps order.
set local role service_role;
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
select public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'invitation-consumer');
reset role;
do $consumer$
begin
  -- Only the link is severed; B's consumed invitation stays, A's own too.
  if not exists (select 1 from public.household_invitations
                  where code = 'cleanup-surviving-invite' and consumed_by is null and consumed_at is not null)
     or not exists (select 1 from public.household_invitations where code = 'cleanup-deleted-invite') then
    raise exception 'invitation-consumer did more or less than null consumed_by';
  end if;
end
$consumer$;

set local role service_role;
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
do $steps$
declare s text;
begin
  foreach s in array array['invitation-inviter', 'household-membership', 'owned-household',
    'tracker-entries', 'trackers', 'profile', 'weekly-insights', 'ai-memory', 'subscriptions',
    'device-health-kit', 'webhook-ledger-identity'] loop
    perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', s);
  end loop;
  -- Idempotent: a retry after success finds nothing and still succeeds.
  perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'profile');
  perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'webhook-ledger-identity');
  perform public.delete_account_cleanup_step('92100000-0000-0000-0000-0000000000cd', 'webhook-ledger-identity');
end
$steps$;
reset role;

-- YENI-72: the ledger rows stay, the deleted user's id leaves every payload
-- field, nobody else's row changes, and detached (historical) rows stay as
-- they were.
do $ledger$
declare a1 record; a2 record; a3 record; b1 record; h1 record; c1 record;
begin
  select * into a3 from public.webhook_events where event_id = 'yeni72-a3';
  if a3.id is null or a3.outcome <> 'dead_letter'
     or a3.redrive_last_error <> 'fk: owner [deleted-user] missing'
     or (a3.redrive_payload -> 'user_id') is distinct from 'null'::jsonb then
    raise exception 'given-up row handled wrongly: % % %', a3.outcome, a3.redrive_last_error, a3.redrive_payload;
  end if;
  select * into a1 from public.webhook_events where event_id = 'yeni72-a1';
  select * into a2 from public.webhook_events where event_id = 'yeni72-a2';
  select * into b1 from public.webhook_events where event_id = 'yeni72-b1';
  select * into h1 from public.webhook_events where event_id = 'yeni72-h1';
  select * into c1 from public.webhook_events where event_id = 'yeni72-c1';
  if a1.id is null or a2.id is null or c1.id is null then
    raise exception 'ledger rows were deleted';
  end if;
  if a1.user_id is distinct from '92100000-0000-0000-0000-000000000001'::uuid
     or a1.store <> 'apple' or a1.event_id <> 'yeni72-a1' then
    raise exception 'ledger row columns changed: %', row_to_json(a1);
  end if;
  -- Queued failed writes of the deleted user are given up, not replayed
  -- ownerless; the applied row keeps its outcome; B's queued row stays queued.
  if a1.outcome <> 'dead_letter' or a1.redrive_last_error <> 'account deleted'
     or c1.outcome <> 'dead_letter' or a2.outcome <> 'applied' or b1.outcome <> 'error' then
    raise exception 'outcomes wrong: a1=% (%), c1=%, a2=%, b1=%',
      a1.outcome, a1.redrive_last_error, c1.outcome, a2.outcome, b1.outcome;
  end if;
  if exists (select 1 from public.webhook_events
              where outcome = 'error' and redrive_payload is not null
                and (user_id = '92100000-0000-0000-0000-000000000001'
                     or user_id = '92100000-0000-0000-0000-0000000000cd')) then
    raise exception 'a deleted user still has a replayable queued write';
  end if;
  if a1.detail::text ilike '%92100000-0000-0000-0000-000000000001%'
     or a1.redrive_payload::text ilike '%92100000-0000-0000-0000-000000000001%'
     or a2.redrive_payload::text ilike '%92100000-0000-0000-0000-000000000001%'
     or c1.detail::text ilike '%92100000-0000-0000-0000-0000000000cd%'
     or c1.redrive_payload::text ilike '%92100000-0000-0000-0000-0000000000cd%' then
    raise exception 'deleted user id remains in the ledger: % % % %',
      a1.detail, a1.redrive_payload, a2.redrive_payload, c1.redrive_payload;
  end if;
  if (a1.redrive_payload -> 'user_id') is distinct from 'null'::jsonb
     or (c1.redrive_payload -> 'user_id') is distinct from 'null'::jsonb then
    raise exception 'redrive user_id is not JSON null: % %', a1.redrive_payload, c1.redrive_payload;
  end if;
  if a1.redrive_payload ->> 'note' <> '[deleted-user]'
     or a1.detail ->> 'message' <> 'Key (user_id)=([deleted-user]) is not present'
     or a1.detail ->> 'subtype' <> 'RENEW'
     or a1.redrive_payload ->> 'original_transaction_id' <> 'cleanup-rpc-a'
     or a1.redrive_payload ->> 'product_id' <> 'p1' then
    raise exception 'redaction changed more than the id: % %', a1.detail, a1.redrive_payload;
  end if;
  if a2.redrive_payload <> '["[deleted-user]"]'::jsonb or a2.detail is not null then
    raise exception 'non-object payload handled wrongly: % %', a2.redrive_payload, a2.detail;
  end if;
  if b1.detail <> '{"message": "92100000-0000-0000-0000-000000000002"}'::jsonb
     or b1.redrive_payload <> '{"user_id": "92100000-0000-0000-0000-000000000002", "store": "apple"}'::jsonb then
    raise exception 'user B ledger row changed: % %', b1.detail, b1.redrive_payload;
  end if;
  if h1.redrive_payload <> '{"user_id": "92100000-0000-0000-0000-000000000001", "store": "apple"}'::jsonb then
    raise exception 'a detached historical row changed: %', h1.redrive_payload;
  end if;
end
$ledger$;
\echo 'PASS webhook-ledger-identity: id redacted from detail and redrive_payload of the user''s rows only; rows kept; B and detached rows untouched'

do $result$
declare t text; n integer;
begin
  foreach t in array array['tracker_entries', 'trackers', 'user_profiles', 'weekly_insights',
    'ai_memory_facts', 'subscriptions', 'device_health_kit'] loop
    execute format('select count(*) from public.%I where user_id = $1', t) into n
      using '92100000-0000-0000-0000-000000000001'::uuid;
    if n <> 0 then raise exception 'user A rows remain in %: %', t, n; end if;
    execute format('select count(*) from public.%I where user_id = $1', t) into n
      using '92100000-0000-0000-0000-000000000002'::uuid;
    if n <> 1 then raise exception 'user B rows changed in %: %', t, n; end if;
  end loop;
  if exists (select 1 from public.households where owner_id = '92100000-0000-0000-0000-000000000001')
     or exists (select 1 from public.household_members where user_id = '92100000-0000-0000-0000-000000000001')
     or exists (select 1 from public.household_invitations
                 where invited_by = '92100000-0000-0000-0000-000000000001'
                    or consumed_by = '92100000-0000-0000-0000-000000000001') then
    raise exception 'user A household rows remain';
  end if;
  if not exists (select 1 from public.households where id = '92100000-0000-0000-0000-000000000302')
     or not exists (select 1 from public.household_members
                     where household_id = '92100000-0000-0000-0000-000000000302'
                       and user_id = '92100000-0000-0000-0000-000000000002')
     or not exists (select 1 from public.household_invitations
                     where code = 'cleanup-surviving-invite' and consumed_by is null) then
    raise exception 'user B household data was damaged';
  end if;
end
$result$;
\echo 'PASS service_role: all 12 steps clear user A, user B and the other household stay intact'

rollback;
