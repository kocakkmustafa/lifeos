-- L2-181: public.store_account_gone contract, and the bind of a deleted
-- account's purchase that depends on it.
-- Synthetic LOCAL disposable database only. Never production. Everything is
-- rolled back at the end.
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/store_account_gone_contract.sql
-- Needs 20261223180000.
\set ON_ERROR_STOP on
begin;

-- (a) Catalogue: definer, pinned empty search_path, boolean, only service_role.
do $catalog$
declare
  fn regprocedure := 'public.store_account_gone(uuid,uuid)'::regprocedure;
begin
  if not (select prosecdef from pg_proc where oid = fn)
     or not (coalesce((select proconfig from pg_proc where oid = fn), array[]::text[])
             @> array['search_path=""']) then
    raise exception 'store_account_gone is not a definer with an empty search_path';
  end if;
  if (select prorettype from pg_proc where oid = fn) <> 'boolean'::regtype then
    raise exception 'store_account_gone must return boolean';
  end if;
  if has_function_privilege('anon', fn, 'EXECUTE')
     or has_function_privilege('authenticated', fn, 'EXECUTE')
     or not has_function_privilege('service_role', fn, 'EXECUTE') then
    raise exception 'store_account_gone must be for service_role only';
  end if;
end
$catalog$;
\echo 'PASS catalogue: definer, search_path="", boolean, EXECUTE only for service_role'

insert into auth.users(id, email) values
  ('92500000-0000-0000-0000-000000000001', 'gone-old@example.test'),
  ('92500000-0000-0000-0000-000000000002', 'gone-new@example.test'),
  ('92500000-0000-0000-0000-000000000003', 'gone-second@example.test');
insert into public.subscriptions (user_id, store, product_id, tier, period, status,
    original_transaction_id, last_notification_type, store_event_at)
  values ('92500000-0000-0000-0000-000000000001', 'google', 'gone.lifetime', 'pro',
   'lifetime', 'refunded', 'gone-otid', 'VOIDED', '2026-12-01T00:00:00Z');

-- (b) Client roles cannot call it at all.
do $clients$
declare
  r text;
begin
  foreach r in array array['anon', 'authenticated'] loop
    execute format('set local role %I', r);
    begin
      perform public.store_account_gone('92500000-0000-0000-0000-000000000001',
        '92500000-0000-0000-0000-000000000002');
      raise exception '% called store_account_gone', r;
    exception when insufficient_privilege then null;
    end;
    reset role;
  end loop;
end
$clients$;
\echo 'PASS anon and authenticated calls are refused (42501)'

-- (c) A living account is never gone; a missing witness or argument is an error.
set local role service_role;
do $living$
declare
  a uuid := '92500000-0000-0000-0000-000000000001';
  b uuid := '92500000-0000-0000-0000-000000000002';
  nobody uuid := '92500000-0000-0000-0000-0000000000ff';
begin
  if public.store_account_gone(a, b) is distinct from false then
    raise exception 'a living account was called gone';
  end if;
  if public.store_account_gone(nobody, b) is distinct from true then
    raise exception 'an unknown account was not called gone';
  end if;
  begin
    perform public.store_account_gone(a, nobody);
    raise exception 'an unseen witness was accepted';
  exception when object_not_in_prerequisite_state then null;
  end;
  begin
    perform public.store_account_gone(null, b);
    raise exception 'a null account was accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.store_account_gone(a, null);
    raise exception 'a null witness was accepted';
  exception when invalid_parameter_value then null;
  end;
end
$living$;
reset role;
\echo 'PASS living false, unknown true, unseen witness 55000, null 22023'

-- (d) The deletion in its real order: the rows go first, the account last. In
-- between the account still lives and keeps its purchase.
delete from public.subscriptions where user_id = '92500000-0000-0000-0000-000000000001';
do $between$
begin
  if public.store_account_gone('92500000-0000-0000-0000-000000000001',
       '92500000-0000-0000-0000-000000000002') is distinct from false then
    raise exception 'an account whose deletion is running was called gone';
  end if;
end
$between$;
-- Only marked as deleted: still an account.
update auth.users set deleted_at = now() where id = '92500000-0000-0000-0000-000000000001';
do $marked$
begin
  if public.store_account_gone('92500000-0000-0000-0000-000000000001',
       '92500000-0000-0000-0000-000000000002') is distinct from false then
    raise exception 'an account that is only marked as deleted was called gone';
  end if;
end
$marked$;
delete from auth.users where id = '92500000-0000-0000-0000-000000000001';
\echo 'PASS a running or marked deletion keeps the purchase'

-- (e) After the deletion: the refund is no longer known here, and of two new
-- accounts exactly one gets the purchase. A renewal that names the deleted id
-- cannot take it away and is written once the claim is left out.
do $after$
declare
  old uuid := '92500000-0000-0000-0000-000000000001';
  b uuid := '92500000-0000-0000-0000-000000000002';
  c uuid := '92500000-0000-0000-0000-000000000003';
  written jsonb := jsonb_build_object('store', 'google', 'product_id', 'gone.monthly',
    'tier', 'pro', 'period', 'monthly', 'status', 'active',
    'original_transaction_id', 'gone-otid', 'store_event_at', '2026-12-02T00:00:00Z');
begin
  if public.store_account_gone(old, b) is distinct from true then
    raise exception 'a deleted account was not called gone';
  end if;
  if exists (select 1 from public.store_subscription_lookup('google', 'gone-otid')) then
    raise exception 'the refund survived the deletion; ask the store no longer';
  end if;
  if public.store_subscription_write(written || jsonb_build_object('user_id', b)) <> 'written' then
    raise exception 'the first new account could not write';
  end if;
  if public.store_subscription_write(written || jsonb_build_object('user_id', c)) <> 'owner_conflict'
     or public.store_subscription_bind_owner('google', 'gone-otid', c) is distinct from false
     or public.store_subscription_bind_owner('google', 'gone-otid', b) is distinct from true then
    raise exception 'the second new account was not refused';
  end if;
  if public.store_subscription_write(written || jsonb_build_object('user_id', old)) <> 'owner_conflict' then
    raise exception 'the deleted id was not answered as a conflict';
  end if;
  if public.store_subscription_write(written || jsonb_build_object('user_id', null,
       'expires_at', '2027-02-01T00:00:00Z', 'store_event_at', '2026-12-03T00:00:00Z')) <> 'written' then
    raise exception 'the renewal was not written';
  end if;
end
$after$;
do $readback$
declare
  r record;
begin
  select * into r from public.subscriptions
   where store = 'google' and original_transaction_id = 'gone-otid';
  if r.user_id is distinct from '92500000-0000-0000-0000-000000000002'::uuid
     or r.expires_at is distinct from '2027-02-01T00:00:00Z'::timestamptz then
    raise exception 'owner % expires %', r.user_id, r.expires_at;
  end if;
end
$readback$;
\echo 'PASS deleted: one of two new accounts gets it, renewals reach the new owner'

rollback;
