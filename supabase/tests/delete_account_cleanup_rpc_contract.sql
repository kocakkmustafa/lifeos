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

-- (c) service_role runs the 11 steps in cleanupSteps order.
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
    'device-health-kit'] loop
    perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', s);
  end loop;
  -- Idempotent: a retry after success finds nothing and still succeeds.
  perform public.delete_account_cleanup_step('92100000-0000-0000-0000-000000000001', 'profile');
end
$steps$;
reset role;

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
\echo 'PASS service_role: all 11 steps clear user A, user B and the other household stay intact'

rollback;
