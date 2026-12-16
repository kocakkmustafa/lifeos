-- LIFE-192 slice 2: public.store_subscription_lookup contract.
-- Synthetic LOCAL disposable database only. Never production. Everything is
-- rolled back at the end.
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/store_subscription_lookup_contract.sql
-- Needs 20261216400000. The Deno test
-- supabase/functions/_shared/store_subscription_lookup_rpc_test.ts keeps the
-- two index.ts callers and the migration text equal.
\set ON_ERROR_STOP on
begin;

-- (a) Catalogue: definer, pinned empty search_path, EXECUTE only for service_role.
do $catalog$
declare
  fn regprocedure := 'public.store_subscription_lookup(text,text)'::regprocedure;
begin
  if not (select prosecdef from pg_proc where oid = fn) then
    raise exception 'store_subscription_lookup is not SECURITY DEFINER';
  end if;
  if not (coalesce((select proconfig from pg_proc where oid = fn), array[]::text[])
          @> array['search_path=""']) then
    raise exception 'store_subscription_lookup has no empty pinned search_path';
  end if;
  if (select provolatile from pg_proc where oid = fn) <> 's' then
    raise exception 'store_subscription_lookup must be STABLE (read only)';
  end if;
  if has_function_privilege('anon', fn, 'EXECUTE')
     or has_function_privilege('authenticated', fn, 'EXECUTE') then
    raise exception 'a client role can EXECUTE store_subscription_lookup';
  end if;
  if exists (select 1 from pg_proc p,
               lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
              where p.oid = fn and a.grantee = 0 and a.privilege_type = 'EXECUTE') then
    raise exception 'PUBLIC can EXECUTE store_subscription_lookup';
  end if;
  if not has_function_privilege('service_role', fn, 'EXECUTE') then
    raise exception 'service_role cannot EXECUTE store_subscription_lookup';
  end if;
end
$catalog$;
\echo 'PASS catalogue: definer, search_path="", stable, EXECUTE only for service_role'

-- (b) Result columns: exactly the nine the two callers read, each with the
-- type of the same column in public.subscriptions (a table type change fails
-- here instead of drifting).
do $columns$
declare
  want text[] := array['user_id', 'store_event_at', 'last_notification_at',
    'last_notification_type', 'status', 'tier', 'period', 'product_id', 'expires_at'];
  got text[];
  r record;
begin
  select array_agg(a.name order by a.ord) into got
    from pg_proc p,
         lateral unnest(p.proargnames, p.proallargtypes, p.proargmodes::text[])
           with ordinality as a(name, typ, mode, ord)
   where p.oid = 'public.store_subscription_lookup(text,text)'::regprocedure
     and a.mode = 't';
  if got is distinct from want then
    raise exception 'result columns are %, expected %', got, want;
  end if;
  for r in
    select a.name, a.typ
      from pg_proc p,
           lateral unnest(p.proargnames, p.proallargtypes, p.proargmodes::text[])
             as a(name, typ, mode)
     where p.oid = 'public.store_subscription_lookup(text,text)'::regprocedure
       and a.mode = 't'
  loop
    if not exists (select 1 from pg_attribute
                    where attrelid = 'public.subscriptions'::regclass
                      and attname = r.name and atttypid = r.typ and not attisdropped) then
      raise exception 'result column % does not match public.subscriptions.% type', r.name, r.name;
    end if;
  end loop;
end
$columns$;
\echo 'PASS result columns: nine, same names and types as public.subscriptions'

insert into auth.users(id, email) values
  ('92300000-0000-0000-0000-000000000001', 'lookup-a@example.test'),
  ('92300000-0000-0000-0000-000000000002', 'lookup-b@example.test');

-- Same otid in both stores, different owners: the store argument must choose.
insert into public.subscriptions (user_id, store, product_id, tier, period, status,
    original_transaction_id, expires_at, last_notification_type,
    last_notification_at, store_event_at)
  values
  ('92300000-0000-0000-0000-000000000001', 'apple', 'lookup.apple.monthly', 'plus',
   'monthly', 'active', 'lookup-otid-1', '2027-01-01T00:00:00Z', 'DID_RENEW',
   '2026-12-01T00:00:00Z', '2026-12-01T00:00:00Z'),
  ('92300000-0000-0000-0000-000000000002', 'google', 'lookup.google.yearly', 'pro',
   'yearly', 'in_grace_period', 'lookup-otid-1', '2027-06-01T00:00:00Z', '2',
   '2026-12-02T00:00:00Z', '2026-12-02T00:00:00Z');

-- (c) Lookup returns exactly the row of the asked store; a missing otid is 0 rows.
do $lookup$
declare
  r record;
  n int;
begin
  select count(*) into n from public.store_subscription_lookup('apple', 'lookup-otid-1');
  if n <> 1 then raise exception 'apple lookup returned % rows', n; end if;
  select * into r from public.store_subscription_lookup('apple', 'lookup-otid-1');
  if r.user_id is distinct from '92300000-0000-0000-0000-000000000001'::uuid
     or r.product_id is distinct from 'lookup.apple.monthly'
     or r.tier is distinct from 'plus' or r.period is distinct from 'monthly'
     or r.status is distinct from 'active'
     or r.expires_at is distinct from '2027-01-01T00:00:00Z'::timestamptz
     or r.last_notification_type is distinct from 'DID_RENEW'
     or r.last_notification_at is distinct from '2026-12-01T00:00:00Z'::timestamptz
     or r.store_event_at is distinct from '2026-12-01T00:00:00Z'::timestamptz then
    raise exception 'apple lookup returned the wrong row: %', r;
  end if;

  select * into r from public.store_subscription_lookup('google', 'lookup-otid-1');
  if r.user_id is distinct from '92300000-0000-0000-0000-000000000002'::uuid
     or r.product_id is distinct from 'lookup.google.yearly'
     or r.status is distinct from 'in_grace_period' then
    raise exception 'google lookup returned the wrong row: %', r;
  end if;

  select count(*) into n from public.store_subscription_lookup('apple', 'lookup-no-such');
  if n <> 0 then raise exception 'missing otid returned % rows', n; end if;
end
$lookup$;
\echo 'PASS lookup: store chooses the row; missing otid is 0 rows'

-- (d) The lookup changes nothing.
do $readonly$
begin
  perform * from public.store_subscription_lookup('google', 'lookup-otid-1');
  if (select count(*) from public.subscriptions
       where original_transaction_id = 'lookup-otid-1') <> 2 then
    raise exception 'lookup changed the row count';
  end if;
end
$readonly$;
\echo 'PASS lookup is read only'

-- (e) Bad store or empty/null otid: 22023, never a silent empty result.
do $bad$
declare
  stmts text[] := array[
    $s$select * from public.store_subscription_lookup('itunes', 'lookup-otid-1')$s$,
    $s$select * from public.store_subscription_lookup(null, 'lookup-otid-1')$s$,
    $s$select * from public.store_subscription_lookup('apple', '')$s$,
    $s$select * from public.store_subscription_lookup('apple', null)$s$];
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
\echo 'PASS bad store / empty or null otid raise 22023'

rollback;
