-- LIFE-192 slice 3a: public.store_subscription_bind_owner contract.
-- Synthetic LOCAL disposable database only. Never production. Everything is
-- rolled back at the end.
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/store_subscription_bind_owner_contract.sql
-- Needs 20261216700000. The Deno test
-- supabase/functions/_shared/store_subscription_bind_owner_rpc_test.ts keeps the
-- apple-asn-v2 caller and the migration text equal.
-- Rule: first verified owner stays. The bind writes user_id on an unowned row
-- (or re-binds the same owner) and nothing else; another owner matches 0 rows.
\set ON_ERROR_STOP on
begin;

-- (a) Catalogue: definer, pinned empty search_path, volatile, EXECUTE only for service_role.
do $catalog$
declare
  fn regprocedure := 'public.store_subscription_bind_owner(text,text,uuid)'::regprocedure;
begin
  if not (select prosecdef from pg_proc where oid = fn) then
    raise exception 'store_subscription_bind_owner is not SECURITY DEFINER';
  end if;
  if not (coalesce((select proconfig from pg_proc where oid = fn), array[]::text[])
          @> array['search_path=""']) then
    raise exception 'store_subscription_bind_owner has no empty pinned search_path';
  end if;
  if (select prorettype from pg_proc where oid = fn) <> 'boolean'::regtype then
    raise exception 'store_subscription_bind_owner must return boolean';
  end if;
  if has_function_privilege('anon', fn, 'EXECUTE')
     or has_function_privilege('authenticated', fn, 'EXECUTE') then
    raise exception 'a client role can EXECUTE store_subscription_bind_owner';
  end if;
  if exists (select 1 from pg_proc p,
               lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
              where p.oid = fn and a.grantee = 0 and a.privilege_type = 'EXECUTE') then
    raise exception 'PUBLIC can EXECUTE store_subscription_bind_owner';
  end if;
  if not has_function_privilege('service_role', fn, 'EXECUTE') then
    raise exception 'service_role cannot EXECUTE store_subscription_bind_owner';
  end if;
  if (select prosrc from pg_proc where oid = fn) ~* '\mexecute\M' then
    raise exception 'store_subscription_bind_owner uses dynamic SQL';
  end if;
end
$catalog$;
\echo 'PASS catalogue: definer, search_path="", boolean, no dynamic SQL, EXECUTE only for service_role'

insert into auth.users(id, email) values
  ('92400000-0000-0000-0000-000000000001', 'bind-a@example.test'),
  ('92400000-0000-0000-0000-000000000002', 'bind-b@example.test');

-- Rows: an unowned apple row; the same otid unowned in google; an apple row
-- owned by A; an unowned apple row whose stored mark is newer than anything
-- /verify would bring (the "stale snapshot" case /verify binds); an unowned
-- apple row whose stored mark is implausibly far in the future.
insert into public.subscriptions (user_id, store, product_id, tier, period, status,
    original_transaction_id, expires_at, last_notification_type, store_event_at, raw_payload)
  values
  (null, 'apple', 'bind.apple.monthly', 'plus', 'monthly', 'active', 'bind-otid-1',
   '2027-01-01T00:00:00Z', 'DID_RENEW', '2026-12-01T00:00:00Z', '{"k":"apple"}'),
  (null, 'google', 'bind.google.monthly', 'plus', 'monthly', 'active', 'bind-otid-1',
   '2027-01-01T00:00:00Z', '2', '2026-12-01T00:00:00Z', '{"k":"google"}'),
  ('92400000-0000-0000-0000-000000000001', 'apple', 'bind.apple.yearly', 'pro', 'yearly',
   'active', 'bind-otid-owned', '2027-06-01T00:00:00Z', 'SUBSCRIBED', '2026-12-01T00:00:00Z', null),
  (null, 'apple', 'bind.apple.monthly', 'plus', 'monthly', 'active', 'bind-otid-stale',
   '2027-01-01T00:00:00Z', 'DID_RENEW', now() + interval '1 hour', null),
  (null, 'apple', 'bind.apple.monthly', 'plus', 'monthly', 'active', 'bind-otid-future',
   '2027-01-01T00:00:00Z', 'DID_RENEW', now() + interval '30 days', null);

-- (b) Client roles cannot call it at all (real call, not only the catalogue).
set local role anon;
do $anon$
begin
  perform public.store_subscription_bind_owner('apple', 'bind-otid-1', '92400000-0000-0000-0000-000000000002');
  raise exception 'anon called store_subscription_bind_owner';
exception when insufficient_privilege then null;
end
$anon$;
reset role;
set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"92400000-0000-0000-0000-000000000002","role":"authenticated"}', true);
do $authn$
begin
  perform public.store_subscription_bind_owner('apple', 'bind-otid-1', '92400000-0000-0000-0000-000000000002');
  raise exception 'authenticated called store_subscription_bind_owner';
exception when insufficient_privilege then null;
end
$authn$;
reset role;
\echo 'PASS anon and authenticated calls are refused (42501)'

-- (c) Behaviour, as the service role.
set local role service_role;
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
do $bind$
declare
  a uuid := '92400000-0000-0000-0000-000000000001';
  b uuid := '92400000-0000-0000-0000-000000000002';
begin
  -- Unowned apple row → bound (what changed is read back below, as superuser).
  if public.store_subscription_bind_owner('apple', 'bind-otid-1', b) is distinct from true then
    raise exception 'unowned apple row was not bound';
  end if;
  -- Same owner again → true (idempotent). Another owner → false, owner stays.
  if public.store_subscription_bind_owner('apple', 'bind-otid-1', b) is distinct from true then
    raise exception 'same-owner re-bind was not true';
  end if;
  if public.store_subscription_bind_owner('apple', 'bind-otid-owned', b) is distinct from false then
    raise exception 'another owner was not refused';
  end if;
  -- Conflict with a user that does not exist: 0 rows match, so false (no 23503).
  if public.store_subscription_bind_owner('apple', 'bind-otid-owned', '92400000-0000-0000-0000-0000000000ff') is distinct from false then
    raise exception 'conflict with a missing user was not false';
  end if;
  -- Missing otid → false.
  if public.store_subscription_bind_owner('apple', 'bind-no-such', b) is distinct from false then
    raise exception 'missing otid was not false';
  end if;
  -- The google store works the same way.
  if public.store_subscription_bind_owner('google', 'bind-otid-1', a) is distinct from true then
    raise exception 'unowned google row was not bound';
  end if;
  -- An unowned row whose stored mark is newer still binds (the stale-row
  -- trigger compares marks; a bind does not change the mark).
  if public.store_subscription_bind_owner('apple', 'bind-otid-stale', a) is distinct from true then
    raise exception 'row with a newer stored mark was not bound';
  end if;
  -- An implausible stored mark (> now + 1 day): still binds; the live trigger
  -- (20260821120000) rewrites that mark to NULL on ANY update, binding included.
  if public.store_subscription_bind_owner('apple', 'bind-otid-future', a) is distinct from true then
    raise exception 'row with an implausible mark was not bound';
  end if;
end
$bind$;
reset role;

-- Read back as superuser (the table owner), independent of service_role grants.
do $readback$
declare
  a uuid := '92400000-0000-0000-0000-000000000001';
  b uuid := '92400000-0000-0000-0000-000000000002';
  r record;
begin
  -- Only user_id changed on the bound apple row.
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'bind-otid-1';
  if r.user_id is distinct from b or r.product_id <> 'bind.apple.monthly' or r.status <> 'active'
     or r.expires_at <> '2027-01-01T00:00:00Z'::timestamptz or r.last_notification_type <> 'DID_RENEW'
     or r.store_event_at <> '2026-12-01T00:00:00Z'::timestamptz or r.raw_payload <> '{"k":"apple"}'::jsonb then
    raise exception 'bind changed more than user_id: %', r;
  end if;
  if (select user_id from public.subscriptions where store = 'apple' and original_transaction_id = 'bind-otid-owned') is distinct from a then
    raise exception 'first owner was replaced';
  end if;
  if (select user_id from public.subscriptions where store = 'google' and original_transaction_id = 'bind-otid-1') is distinct from a then
    raise exception 'google bind did not write the owner';
  end if;
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'bind-otid-stale';
  if r.user_id is distinct from a or r.store_event_at <= now() then
    raise exception 'stale-mark row: owner % mark %', r.user_id, r.store_event_at;
  end if;
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'bind-otid-future';
  if r.user_id is distinct from a or r.store_event_at is not null then
    raise exception 'implausible-mark row: owner % mark % (expected NULL mark)', r.user_id, r.store_event_at;
  end if;
end
$readback$;
\echo 'PASS bind: unowned → owner, same owner idempotent, other owner refused, missing otid false, store chooses the row, marks as the live trigger decides'

-- (d) A deleted / unknown user on a bindable row: 23503 passes through unchanged.
insert into public.subscriptions (user_id, store, product_id, tier, period, status, original_transaction_id)
  values (null, 'apple', 'bind.apple.monthly', 'plus', 'monthly', 'active', 'bind-otid-fk');
set local role service_role;
do $fk2$
begin
  perform public.store_subscription_bind_owner('apple', 'bind-otid-fk', '92400000-0000-0000-0000-0000000000ff');
  raise exception 'unknown user was bound';
exception when foreign_key_violation then null;
end
$fk2$;
reset role;
\echo 'PASS unknown user on a bindable row raises 23503'

-- (e) Bad input: 22023, never a silent false.
set local role service_role;
do $bad$
declare
  stmts text[] := array[
    $s$select public.store_subscription_bind_owner('itunes', 'bind-otid-1', '92400000-0000-0000-0000-000000000001')$s$,
    $s$select public.store_subscription_bind_owner(null, 'bind-otid-1', '92400000-0000-0000-0000-000000000001')$s$,
    $s$select public.store_subscription_bind_owner('apple', '', '92400000-0000-0000-0000-000000000001')$s$,
    $s$select public.store_subscription_bind_owner('apple', null, '92400000-0000-0000-0000-000000000001')$s$,
    $s$select public.store_subscription_bind_owner('apple', 'bind-otid-1', null)$s$];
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
reset role;
\echo 'PASS bad store / empty or null otid / null user raise 22023'

rollback;
