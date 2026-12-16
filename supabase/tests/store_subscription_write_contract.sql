-- LIFE-192 slice 3b: public.store_subscription_write contract.
-- Synthetic LOCAL disposable database only. Never production. Everything is
-- rolled back at the end.
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/store_subscription_write_contract.sql
-- Needs 20261216800000. The Deno test
-- supabase/functions/_shared/store_subscription_write_rpc_test.ts keeps the two
-- callers and the migration text equal.
-- Meaning pinned here (the SQL twin of the PostgREST upsert + update it
-- replaces): insert if absent with column defaults for absent keys; otherwise
-- a present key is written (explicit null writes NULL), an absent key keeps the
-- stored value; user_id only by the first-owner rule.
\set ON_ERROR_STOP on
begin;

-- (a) Catalogue: definer, pinned empty search_path, text answer, no dynamic
-- SQL, EXECUTE only for service_role; the table shape the function copies.
do $catalog$
declare
  fn regprocedure := 'public.store_subscription_write(jsonb)'::regprocedure;
  cols text;
  defaults text;
begin
  if not (select prosecdef from pg_proc where oid = fn) then
    raise exception 'store_subscription_write is not SECURITY DEFINER';
  end if;
  if not (coalesce((select proconfig from pg_proc where oid = fn), array[]::text[])
          @> array['search_path=""']) then
    raise exception 'store_subscription_write has no empty pinned search_path';
  end if;
  if (select prorettype from pg_proc where oid = fn) is distinct from'text'::regtype then
    raise exception 'store_subscription_write must return text';
  end if;
  if has_function_privilege('anon', fn, 'EXECUTE')
     or has_function_privilege('authenticated', fn, 'EXECUTE') then
    raise exception 'a client role can EXECUTE store_subscription_write';
  end if;
  if exists (select 1 from pg_proc p,
               lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
              where p.oid = fn and a.grantee = 0 and a.privilege_type = 'EXECUTE') then
    raise exception 'PUBLIC can EXECUTE store_subscription_write';
  end if;
  if not has_function_privilege('service_role', fn, 'EXECUTE') then
    raise exception 'service_role cannot EXECUTE store_subscription_write';
  end if;
  if (select prosrc from pg_proc where oid = fn) ~* '\mexecute\M' then
    raise exception 'store_subscription_write uses dynamic SQL';
  end if;
  -- The function lists every column. A new column (or a removed one) must be
  -- a reviewed change of the function, not a silent gap.
  select string_agg(column_name, ',' order by column_name) into cols
    from information_schema.columns
   where table_schema = 'public' and table_name = 'subscriptions';
  if cols is distinct from'auto_renew,created_at,environment,expires_at,grace_period_expires_at,id,'
            'last_notification_at,last_notification_subtype,last_notification_type,'
            'latest_transaction_id,original_transaction_id,period,product_id,raw_payload,'
            'status,store,store_event_at,tier,updated_at,user_id' then
    raise exception 'public.subscriptions columns changed (%); update store_subscription_write', cols;
  end if;
  -- An absent key gets NULL in the function's INSERT, except auto_renew (true,
  -- repeated in the function) and id/created_at/updated_at (never written).
  -- This holds only while those are the table's only column defaults.
  select string_agg(column_name || '=' || column_default, ';' order by column_name) into defaults
    from information_schema.columns
   where table_schema = 'public' and table_name = 'subscriptions' and column_default is not null;
  if defaults is distinct from'auto_renew=true;created_at=now();id=gen_random_uuid();updated_at=now()' then
    raise exception 'public.subscriptions column defaults changed (%); update store_subscription_write', defaults;
  end if;
end
$catalog$;
\echo 'PASS catalogue: definer, search_path="", text, no dynamic SQL, EXECUTE only for service_role, column list and defaults as copied'

insert into auth.users(id, email) values
  ('92500000-0000-0000-0000-000000000001', 'write-a@example.test'),
  ('92500000-0000-0000-0000-000000000002', 'write-b@example.test');

-- Stored rows. "full" carries a value in every optional column, so a kept
-- value is distinguishable from a NULL.
insert into public.subscriptions (user_id, store, product_id, tier, period, status,
    original_transaction_id, latest_transaction_id, environment, expires_at,
    grace_period_expires_at, auto_renew, last_notification_type, last_notification_subtype,
    last_notification_at, store_event_at, raw_payload)
  values
  -- owned by A
  ('92500000-0000-0000-0000-000000000001', 'apple', 'w.apple.monthly', 'plus', 'monthly',
   'active', 'w-owned', 'lt-0', 'Production', '2027-01-01T00:00:00Z', '2027-01-05T00:00:00Z',
   false, 'DID_RENEW', 'x', '2026-12-01T00:00:00Z', '2026-12-01T00:00:00Z', '{"k":"owned"}'),
  -- unowned
  (null, 'google', 'w.google.monthly', 'plus', 'monthly', 'active', 'w-unowned', 'lt-0',
   'Production', '2027-01-01T00:00:00Z', '2027-01-05T00:00:00Z', false, 'OLD', 'x',
   '2026-12-01T00:00:00Z', '2026-12-01T00:00:00Z', '{"k":"unowned"}'),
  -- full row owned by A, target of a write that carries only the required keys
  ('92500000-0000-0000-0000-000000000001', 'apple', 'w.apple.monthly', 'plus', 'monthly',
   'active', 'w-sparse-target', 'lt-s', 'Production', '2027-02-01T00:00:00Z', '2027-02-05T00:00:00Z',
   false, 'DID_RENEW', 'sub-s', '2026-12-02T00:00:00Z', '2026-12-02T00:00:00Z', '{"k":"sparse"}'),
  -- same otid in the other store, must never be touched
  (null, 'apple', 'w.apple.monthly', 'plus', 'monthly', 'active', 'w-unowned', 'lt-x',
   'Production', '2027-01-01T00:00:00Z', null, true, 'OTHER', null,
   '2026-12-01T00:00:00Z', '2026-12-01T00:00:00Z', '{"k":"other-store"}');

-- (b) Client roles cannot call it at all (real call, not only the catalogue).
set local role anon;
do $anon$
begin
  perform public.store_subscription_write('{"store":"apple","original_transaction_id":"w-owned"}');
  raise exception 'anon called store_subscription_write';
exception when insufficient_privilege then null;
end
$anon$;
reset role;
set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"92500000-0000-0000-0000-000000000002","role":"authenticated"}', true);
do $authn$
begin
  perform public.store_subscription_write('{"store":"apple","original_transaction_id":"w-owned"}');
  raise exception 'authenticated called store_subscription_write';
exception when insufficient_privilege then null;
end
$authn$;
reset role;
\echo 'PASS anon and authenticated calls are refused (42501)'

-- (c) Behaviour, as the service role. Each call is checked as it runs; the
-- rows are read back afterwards as superuser.
set local role service_role;
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
do $write$
declare
  a text := '92500000-0000-0000-0000-000000000001';
  b text := '92500000-0000-0000-0000-000000000002';
  base jsonb := '{"store":"apple","product_id":"w.apple.yearly","tier":"pro","period":"yearly",
    "status":"active","latest_transaction_id":"lt-1","environment":"Sandbox",
    "expires_at":"2028-01-01T00:00:00Z","grace_period_expires_at":null,"auto_renew":true,
    "last_notification_type":"SUBSCRIBED","last_notification_subtype":null,
    "last_notification_at":"2026-12-10T00:00:00Z","store_event_at":"2026-12-10T00:00:00Z",
    "raw_payload":{"k":"new"}}';
  v text;
begin
  -- 1. New row, every key, an owner: inserted.
  v := public.store_subscription_write(base || jsonb_build_object('user_id', a, 'original_transaction_id', 'w-new-full'));
  if v is distinct from 'written' then raise exception '1: %', v; end if;
  -- 2. New row as google's one-time product sends it: grace_period_expires_at
  --    absent, user_id null. And one with auto_renew absent too.
  v := public.store_subscription_write((base - 'grace_period_expires_at')
         || jsonb_build_object('user_id', null, 'store', 'google', 'original_transaction_id', 'w-new-onetime', 'auto_renew', false));
  if v is distinct from 'written' then raise exception '2: %', v; end if;
  v := public.store_subscription_write((base - 'auto_renew' - 'grace_period_expires_at' - 'user_id')
         || jsonb_build_object('original_transaction_id', 'w-new-sparse'));
  if v is distinct from 'written' then raise exception '2b: %', v; end if;
  -- 3. Existing UNOWNED row, no owner, grace key absent (one-time shape):
  --    fields written, stored grace kept, owner stays NULL.
  v := public.store_subscription_write((base - 'grace_period_expires_at')
         || jsonb_build_object('user_id', null, 'store', 'google', 'original_transaction_id', 'w-unowned'));
  if v is distinct from 'written' then raise exception '3: %', v; end if;
  -- 4. Existing row owned by A, no owner given: fields written, A kept,
  --    explicit nulls (grace, subtype) written as NULL.
  v := public.store_subscription_write(base || jsonb_build_object('user_id', null, 'original_transaction_id', 'w-owned',
         'status', 'expired', 'store_event_at', '2026-12-11T00:00:00Z'));
  if v is distinct from 'written' then raise exception '4: %', v; end if;
  -- 5. Owner B on A's row: owner_conflict, nothing written.
  v := public.store_subscription_write(base || jsonb_build_object('user_id', b, 'original_transaction_id', 'w-owned',
         'status', 'active', 'store_event_at', '2026-12-12T00:00:00Z'));
  if v is distinct from 'owner_conflict' then raise exception '5: %', v; end if;
  -- 6. A user that does not exist on A's row: 0 rows match, owner_conflict (no 23503).
  v := public.store_subscription_write(base || jsonb_build_object('user_id', '92500000-0000-0000-0000-0000000000ff',
         'original_transaction_id', 'w-owned', 'store_event_at', '2026-12-12T00:00:00Z'));
  if v is distinct from 'owner_conflict' then raise exception '6: %', v; end if;
  -- 7. Owner A again on its own row, upper-case: written (same owner).
  v := public.store_subscription_write(base || jsonb_build_object('user_id', upper(a), 'original_transaction_id', 'w-owned',
         'status', 'cancelled', 'store_event_at', '2026-12-12T00:00:00Z'));
  if v is distinct from 'written' then raise exception '7: %', v; end if;
  -- 8. Older store event on A's row: the stale-row trigger keeps the stored
  --    row, and the answer is still 'written' (today's RETURNING returned it).
  v := public.store_subscription_write(base || jsonb_build_object('user_id', a, 'original_transaction_id', 'w-owned',
         'status', 'refunded', 'store_event_at', '2026-01-01T00:00:00Z'));
  if v is distinct from 'written' then raise exception '8: %', v; end if;
  -- 9. raw_payload JSON null is SQL NULL (as PostgREST stores it).
  v := public.store_subscription_write(base || jsonb_build_object('user_id', null, 'original_transaction_id', 'w-new-nullraw',
         'raw_payload', null));
  if v is distinct from 'written' then raise exception '9: %', v; end if;
end
$write$;
reset role;

do $readback$
declare
  a uuid := '92500000-0000-0000-0000-000000000001';
  r record;
begin
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'w-new-full';
  if r.user_id is distinct from a or r.product_id is distinct from'w.apple.yearly' or r.tier is distinct from'pro' or r.period is distinct from'yearly'
     or r.status is distinct from'active' or r.latest_transaction_id is distinct from'lt-1' or r.environment is distinct from'Sandbox'
     or r.expires_at is distinct from'2028-01-01T00:00:00Z'::timestamptz or r.grace_period_expires_at is not null
     or r.auto_renew is distinct from true or r.last_notification_type is distinct from'SUBSCRIBED'
     or r.last_notification_subtype is not null or r.last_notification_at is distinct from'2026-12-10T00:00:00Z'::timestamptz
     or r.store_event_at is distinct from'2026-12-10T00:00:00Z'::timestamptz or r.raw_payload is distinct from'{"k":"new"}'::jsonb
     or r.id is null or r.created_at is null or r.updated_at is null then
    raise exception '1 readback: %', r;
  end if;
  select * into r from public.subscriptions where store = 'google' and original_transaction_id = 'w-new-onetime';
  if r.user_id is not null or r.grace_period_expires_at is not null or r.auto_renew is distinct from false then
    raise exception '2 readback: %', r;
  end if;
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'w-new-sparse';
  if r.user_id is not null or r.auto_renew is distinct from true then
    raise exception '2b readback (absent auto_renew must be the column default true): %', r;
  end if;
  select * into r from public.subscriptions where store = 'google' and original_transaction_id = 'w-unowned';
  if r.user_id is not null or r.product_id is distinct from'w.apple.yearly' or r.status is distinct from'active'
     or r.grace_period_expires_at is distinct from'2027-01-05T00:00:00Z'::timestamptz
     or r.auto_renew is distinct from true or r.last_notification_type is distinct from'SUBSCRIBED'
     or r.last_notification_subtype is not null or r.raw_payload is distinct from'{"k":"new"}'::jsonb then
    raise exception '3 readback (absent grace key must keep the stored value): %', r;
  end if;
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'w-unowned';
  if r.latest_transaction_id is distinct from'lt-x' or r.last_notification_type is distinct from'OTHER' or r.raw_payload is distinct from'{"k":"other-store"}'::jsonb then
    raise exception 'the other store''s row was touched: %', r;
  end if;
  -- w-owned after 4 (no owner: expired, nulls), 5/6 (refused), 7 (A: cancelled), 8 (stale: kept).
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'w-owned';
  if r.user_id is distinct from a or r.status is distinct from'cancelled' or r.grace_period_expires_at is not null
     or r.last_notification_subtype is not null or r.auto_renew is distinct from true
     or r.store_event_at is distinct from'2026-12-12T00:00:00Z'::timestamptz or r.raw_payload is distinct from'{"k":"new"}'::jsonb then
    raise exception 'owned row readback: %', r;
  end if;
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'w-new-nullraw';
  if r.raw_payload is not null then
    raise exception '9 readback: raw_payload is % (expected SQL NULL)', r.raw_payload;
  end if;
end
$readback$;
\echo 'PASS write: insert with column defaults, present key written, explicit null written, absent key kept, owner kept without an owner, other owner refused, same owner any case, stale write kept, other store untouched, JSON null raw_payload is SQL NULL'

-- (c2) Only user_id differs from the PostgREST rule: an owner-less write on a
-- bound row never clears the owner, also when user_id is ABSENT from p_row.
set local role service_role;
do $absent$
begin
  if public.store_subscription_write('{"store":"apple","original_transaction_id":"w-owned","product_id":"w.apple.yearly",
       "tier":"pro","period":"yearly","status":"expired","store_event_at":"2026-12-13T00:00:00Z"}') is distinct from 'written' then
    raise exception 'absent-owner write was not written';
  end if;
end
$absent$;
reset role;
do $absentcheck$
begin
  if (select user_id from public.subscriptions where store = 'apple' and original_transaction_id = 'w-owned')
     is distinct from '92500000-0000-0000-0000-000000000001'::uuid
     or (select status from public.subscriptions where store = 'apple' and original_transaction_id = 'w-owned') is distinct from'expired'
     or (select latest_transaction_id from public.subscriptions where store = 'apple' and original_transaction_id = 'w-owned') is distinct from'lt-1' then
    raise exception 'absent user_id changed the owner or an absent key changed a stored value';
  end if;
end
$absentcheck$;
-- Every optional key absent on a full row: each stored value stays (a NULL
-- here would mean an absent key was written as NULL). Not observable, so not
-- asserted: an absent product_id/tier/period/status never reaches the UPDATE
-- (the INSERT raises 23502 first, see (d)), and an absent store_event_at is
-- kept by the stale-row trigger (coalesce with the stored mark) as well.
set local role service_role;
do $sparse$
begin
  if public.store_subscription_write('{"store":"apple","original_transaction_id":"w-sparse-target",
       "product_id":"w.apple.yearly","tier":"pro","period":"yearly","status":"expired"}') is distinct from 'written' then
    raise exception 'sparse write was not written';
  end if;
end
$sparse$;
reset role;
do $sparsecheck$
declare
  r record;
begin
  select * into r from public.subscriptions where store = 'apple' and original_transaction_id = 'w-sparse-target';
  if r.user_id is distinct from '92500000-0000-0000-0000-000000000001'::uuid
     or r.product_id is distinct from 'w.apple.yearly' or r.tier is distinct from 'pro'
     or r.period is distinct from 'yearly' or r.status is distinct from 'expired'
     or r.latest_transaction_id is distinct from 'lt-s' or r.environment is distinct from 'Production'
     or r.expires_at is distinct from '2027-02-01T00:00:00Z'::timestamptz
     or r.grace_period_expires_at is distinct from '2027-02-05T00:00:00Z'::timestamptz
     or r.auto_renew is distinct from false or r.last_notification_type is distinct from 'DID_RENEW'
     or r.last_notification_subtype is distinct from 'sub-s'
     or r.last_notification_at is distinct from '2026-12-02T00:00:00Z'::timestamptz
     or r.store_event_at is distinct from '2026-12-02T00:00:00Z'::timestamptz
     or r.raw_payload is distinct from '{"k":"sparse"}'::jsonb then
    raise exception 'sparse write changed a stored value it did not carry: %', r;
  end if;
end
$sparsecheck$;
\echo 'PASS absent user_id keeps the owner; absent keys keep stored values (every optional column)'

-- (d) Errors pass through with their SQLSTATE (the handlers map 23503).
set local role service_role;
do $errors$
declare
  base jsonb := '{"store":"apple","product_id":"w.apple.yearly","tier":"pro","period":"yearly","status":"active"}';
begin
  -- Unknown owner on a NEW row and on an UNOWNED row: 23503.
  begin
    perform public.store_subscription_write(base || '{"original_transaction_id":"w-fk-new","user_id":"92500000-0000-0000-0000-0000000000ff"}');
    raise exception 'unknown owner inserted';
  exception when foreign_key_violation then null;
  end;
  begin
    perform public.store_subscription_write(base || '{"store":"google","original_transaction_id":"w-unowned","user_id":"92500000-0000-0000-0000-0000000000ff"}');
    raise exception 'unknown owner bound';
  exception when foreign_key_violation then null;
  end;
  -- A required column absent or null: 23502, also when the row exists (the
  -- INSERT is checked first, as the PostgREST upsert was).
  begin
    perform public.store_subscription_write((base - 'product_id') || '{"original_transaction_id":"w-owned"}');
    raise exception 'absent product_id accepted';
  exception when not_null_violation then null;
  end;
  begin
    perform public.store_subscription_write(base || '{"original_transaction_id":"w-owned","status":null}');
    raise exception 'null status accepted';
  exception when not_null_violation then null;
  end;
  begin
    perform public.store_subscription_write(base || '{"original_transaction_id":"w-owned","auto_renew":null}');
    raise exception 'null auto_renew accepted';
  exception when not_null_violation then null;
  end;
  begin
    perform public.store_subscription_write(base - 'store' || '{"original_transaction_id":"w-x"}');
    raise exception 'absent store accepted';
  exception when not_null_violation then null;
  end;
  -- CHECKs: 23514.
  begin
    perform public.store_subscription_write(base || '{"original_transaction_id":"w-owned","tier":"gold"}');
    raise exception 'bad tier accepted';
  exception when check_violation then null;
  end;
  begin
    perform public.store_subscription_write(base || '{"store":"itunes","original_transaction_id":"w-x"}');
    raise exception 'bad store accepted';
  exception when check_violation then null;
  end;
  -- Wrong type: 22P02 / 22007.
  begin
    perform public.store_subscription_write(base || '{"original_transaction_id":"w-x","user_id":"not-a-uuid"}');
    raise exception 'bad uuid accepted';
  exception when invalid_text_representation then null;
  end;
end
$errors$;
reset role;
\echo 'PASS errors pass through: 23503 unknown owner, 23502 absent/null required column, 23514 CHECK, 22P02 bad uuid'

-- (e) Bad input: 22023, nothing written.
set local role service_role;
do $bad$
declare
  rows jsonb[] := array[
    null,
    '[]'::jsonb,
    '"x"'::jsonb,
    '{"store":"apple","original_transaction_id":"w-bad","product_id":"p","tier":"pro","period":"yearly","status":"active","id":"92500000-0000-0000-0000-0000000000aa"}'::jsonb,
    '{"store":"apple","original_transaction_id":"w-bad","product_id":"p","tier":"pro","period":"yearly","status":"active","created_at":"2020-01-01T00:00:00Z"}'::jsonb,
    '{"store":"apple","original_transaction_id":"w-bad","product_id":"p","tier":"pro","period":"yearly","status":"active","updated_at":"2020-01-01T00:00:00Z"}'::jsonb,
    '{"store":"apple","original_transaction_id":"w-bad","product_id":"p","tier":"pro","period":"yearly","status":"active","owner":"x"}'::jsonb];
  i int;
begin
  for i in 1 .. array_length(rows, 1) loop
    begin
      perform public.store_subscription_write(rows[i]);
      raise exception 'no 22023 for row %', i;
    exception when invalid_parameter_value then
      null;
    end;
  end loop;
end
$bad$;
reset role;
do $badcheck$
begin
  if exists (select 1 from public.subscriptions where original_transaction_id in ('w-bad', 'w-x', 'w-fk-new')) then
    raise exception 'a refused call wrote a row';
  end if;
end
$badcheck$;
\echo 'PASS non-object / unknown key / id / created_at / updated_at raise 22023 and write nothing'

rollback;
