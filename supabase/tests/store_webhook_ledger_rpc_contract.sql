-- LIFE-192: public.webhook_event_{insert,outcome,release,settle} contract.
-- Synthetic LOCAL disposable database only. Never production. Everything is
-- rolled back at the end.
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/store_webhook_ledger_rpc_contract.sql
-- The Deno test supabase/functions/_shared/store_webhook_ledger_rpc_test.ts
-- keeps the two index.ts callers and the migration text equal.
\set ON_ERROR_STOP on
begin;

-- (a) Catalogue: definer, pinned empty search_path, EXECUTE only for service_role.
do $catalog$
declare
  fn regprocedure;
  names text[] := array[
    'public.webhook_event_insert(text,text,uuid,text,text,text,text,jsonb,jsonb)',
    'public.webhook_event_outcome(text,text)',
    'public.webhook_event_release(text,text)',
    'public.webhook_event_settle(text,text,text)'];
  n text;
begin
  foreach n in array names loop
    fn := n::regprocedure;
    if not (select prosecdef from pg_proc where oid = fn) then
      raise exception '% is not SECURITY DEFINER', n;
    end if;
    if not (coalesce((select proconfig from pg_proc where oid = fn), array[]::text[])
            @> array['search_path=""']) then
      raise exception '% has no empty pinned search_path', n;
    end if;
    if has_function_privilege('anon', fn, 'EXECUTE')
       or has_function_privilege('authenticated', fn, 'EXECUTE') then
      raise exception 'a client role can EXECUTE %', n;
    end if;
    if exists (select 1 from pg_proc p,
                 lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                where p.oid = fn and a.grantee = 0 and a.privilege_type = 'EXECUTE') then
      raise exception 'PUBLIC can EXECUTE %', n;
    end if;
    if not has_function_privilege('service_role', fn, 'EXECUTE') then
      raise exception 'service_role cannot EXECUTE %', n;
    end if;
  end loop;
end
$catalog$;
\echo 'PASS catalogue: definer, search_path="", EXECUTE only for service_role'

insert into auth.users(id, email) values
  ('92200000-0000-0000-0000-000000000001', 'ledger-a@example.test');

-- (b) insert -> outcome -> settle -> release round trip.
select public.webhook_event_insert('apple', 'ledger-ev-1', '92200000-0000-0000-0000-000000000001',
  'ledger-otid-1', 'DID_RENEW', 'received', null, '{"k":1}'::jsonb, null);
do $roundtrip$
begin
  if public.webhook_event_outcome('apple', 'ledger-ev-1') is distinct from 'received' then
    raise exception 'outcome after insert is not received';
  end if;
  perform public.webhook_event_settle('apple', 'ledger-ev-1', 'applied');
  if public.webhook_event_outcome('apple', 'ledger-ev-1') is distinct from 'applied' then
    raise exception 'outcome after settle is not applied';
  end if;
  perform public.webhook_event_release('apple', 'ledger-ev-1');
  if public.webhook_event_outcome('apple', 'ledger-ev-1') is not null then
    raise exception 'outcome after release is not null';
  end if;
  if public.webhook_event_outcome('google', 'ledger-no-such') is not null then
    raise exception 'missing row must give null';
  end if;
end
$roundtrip$;
\echo 'PASS round trip: insert, outcome, settle, release; missing row is null'

-- (c) A duplicate (store, event_id) surfaces 23505, not swallowed.
select public.webhook_event_insert('google', 'ledger-ev-2', null, null, null, 'processing',
  'Production', null, null);
do $dup$
begin
  perform public.webhook_event_insert('google', 'ledger-ev-2', null, null, null, 'processing',
    'Production', null, null);
  raise exception 'duplicate insert did not raise';
exception when unique_violation then
  null;
end
$dup$;
\echo 'PASS duplicate key raises 23505'

-- (d) An unknown owner raises 23503 (the FK on user_id), not swallowed.
do $fk$
begin
  perform public.webhook_event_insert('apple', 'ledger-ev-3', '92200000-0000-0000-0000-0000000000ff',
    null, null, 'received', null, null, null);
  raise exception 'unknown owner did not raise';
exception when foreign_key_violation then
  null;
end
$fk$;
\echo 'PASS unknown owner raises 23503'

-- (e) Bad store or empty event id: 22023 on every function.
do $bad$
declare
  stmts text[] := array[
    $s$select public.webhook_event_insert('stripe', 'x', null, null, null, 'received', null, null, null)$s$,
    $s$select public.webhook_event_insert('apple', '', null, null, null, 'received', null, null, null)$s$,
    $s$select public.webhook_event_outcome('stripe', 'x')$s$,
    $s$select public.webhook_event_outcome('apple', '')$s$,
    $s$select public.webhook_event_release('stripe', 'x')$s$,
    $s$select public.webhook_event_release('apple', '')$s$,
    $s$select public.webhook_event_settle('stripe', 'x', 'applied')$s$,
    $s$select public.webhook_event_settle('apple', '', 'applied')$s$];
  s text;
begin
  foreach s in array stmts loop
    begin
      execute s;
      raise exception 'no error for: %', s;
    exception when invalid_parameter_value then
      null;
    end;
  end loop;
end
$bad$;
\echo 'PASS bad store / empty event id raise 22023'

rollback;
