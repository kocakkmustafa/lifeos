-- LIFE-169 (SEC-03) AI consent record contract. Synthetic fixtures only: run on a
-- disposable LOCAL database, never production. Discovered by
-- tool/rls_contract_check.sh. Everything is ROLLBACKed.
-- Out of scope here: the gateway HTTP behaviour (Deno tests,
-- supabase/functions/ai-gateway/handler_test.ts).
\set ON_ERROR_STOP on
begin;

insert into auth.users(id, email) values
  ('c1690000-0000-4000-8000-000000000001', 'consent-a@example.test'),
  ('c1690000-0000-4000-8000-000000000002', 'consent-b@example.test');
insert into auth.sessions(id, user_id) values
  ('c1690000-0000-4000-8000-0000000000a1', 'c1690000-0000-4000-8000-000000000001'),
  ('c1690000-0000-4000-8000-0000000000b1', 'c1690000-0000-4000-8000-000000000002');

-- 1. Client roles cannot see, write or call anything of the consent record;
--    service_role has exactly the privileges the code needs (no DELETE/TRUNCATE).
do $$
declare
  tbl oid := 'ai_gateway_private.consents'::regclass;
  fn text;
  client_role text;
  priv text;
begin
  foreach client_role in array array['anon', 'authenticated'] loop
    assert not has_schema_privilege(client_role, 'ai_gateway_private', 'USAGE'),
      'client schema usage: ' || client_role;
    foreach priv in array array['SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER'] loop
      assert not has_table_privilege(client_role, tbl, priv),
        'client table privilege: ' || client_role || ' ' || priv;
    end loop;
    foreach priv in array array['SELECT', 'INSERT', 'UPDATE', 'REFERENCES'] loop
      assert not has_any_column_privilege(client_role, tbl, priv),
        'client column privilege: ' || client_role || ' ' || priv;
    end loop;
  end loop;
  foreach priv in array array['SELECT', 'INSERT', 'UPDATE'] loop
    assert has_table_privilege('service_role', tbl, priv), 'service_role needs ' || priv;
  end loop;
  foreach priv in array array['DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER'] loop
    assert not has_table_privilege('service_role', tbl, priv),
      'service_role must not hold ' || priv || ' (least privilege)';
  end loop;
  foreach fn in array array[
    'public.ai_gateway_consent_status(uuid,text)',
    'public.ai_gateway_consent_grant(uuid,uuid,text,text[])',
    'public.ai_gateway_consent_withdraw(uuid)'
  ] loop
    foreach client_role in array array['anon', 'authenticated'] loop
      assert not has_function_privilege(client_role, fn::regprocedure, 'EXECUTE'),
        fn || ' must not be executable by ' || client_role;
    end loop;
    assert not exists (
      select 1 from pg_proc p,
        lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
      where p.oid = fn::regprocedure and a.grantee = 0 and a.privilege_type = 'EXECUTE'
    ), fn || ' must not grant PUBLIC EXECUTE';
    assert has_function_privilege('service_role', fn::regprocedure, 'EXECUTE'),
      fn || ' must stay executable by service_role';
    assert not (select prosecdef from pg_proc where oid = fn::regprocedure),
      fn || ' is security invoker: the table grant, not definer rights, is the gate';
  end loop;
  assert (select relrowsecurity from pg_class where oid = tbl), 'RLS must stay on';
  assert (select count(*) from pg_policy where polrelid = tbl) = 1
    and exists (select 1 from pg_policy where polrelid = tbl and polname = 'backend_only'),
    'only the service_role backend_only policy may exist';
end $$;

-- 2. The record is content-free: version, scope class names, timestamps only.
do $$
begin
  assert (
    select array_agg(column_name::text order by column_name)
    from information_schema.columns
    where table_schema = 'ai_gateway_private' and table_name = 'consents'
  ) = array['consent_version', 'first_granted_at', 'granted_at', 'scope', 'user_id', 'withdrawn_at'],
    'consent record may hold nothing but version, scope and times';
end $$;

-- 3. Behaviour, exactly as the gateway calls it (service_role).
set local role service_role;
do $$
declare
  a uuid := 'c1690000-0000-4000-8000-000000000001';
  sa uuid := 'c1690000-0000-4000-8000-0000000000a1';
  b uuid := 'c1690000-0000-4000-8000-000000000002';
  s jsonb;
begin
  -- No record = not granted. Another user's grant never counts.
  assert public.ai_gateway_consent_status(a, 'ai-text-v2') = '{"granted": false, "scope": []}'::jsonb,
    'no record must mean not granted';

  s := public.ai_gateway_consent_grant(a, sa, 'ai-text-v2', array['health', 'normal', 'health']);
  assert s = '{"granted": true, "scope": ["health", "normal"]}'::jsonb, 'scope is de-duplicated and sorted';
  assert public.ai_gateway_consent_status(a, 'ai-text-v2') = s, 'status echoes the grant';
  assert public.ai_gateway_consent_status(b, 'ai-text-v2') = '{"granted": false, "scope": []}'::jsonb,
    'consent of A must not leak to B';

  -- A different consent text version is not covered by the old record.
  assert public.ai_gateway_consent_status(a, 'ai-text-v3') = '{"granted": false, "scope": []}'::jsonb,
    'new text version needs a new grant';
  s := public.ai_gateway_consent_grant(a, sa, 'ai-text-v3', array['normal']);
  assert public.ai_gateway_consent_status(a, 'ai-text-v3') = '{"granted": true, "scope": ["normal"]}'::jsonb;
  assert public.ai_gateway_consent_status(a, 'ai-text-v2') = '{"granted": false, "scope": []}'::jsonb,
    'a re-grant replaces the old version, it does not add to it';
  assert (select count(*) from ai_gateway_private.consents where user_id = a) = 1, 'one row per user';

  -- Withdrawal: state flips, repeating is harmless, a re-grant restores.
  assert public.ai_gateway_consent_withdraw(a) = true, 'active consent withdrawn';
  assert public.ai_gateway_consent_status(a, 'ai-text-v3') = '{"granted": false, "scope": []}'::jsonb,
    'withdrawn consent is not granted';
  assert (select withdrawn_at is not null from ai_gateway_private.consents where user_id = a);
  assert public.ai_gateway_consent_withdraw(a) = false, 'second withdrawal changes nothing';
  assert public.ai_gateway_consent_withdraw(b) = false, 'withdrawing without a record is a no-op';
  perform public.ai_gateway_consent_grant(a, sa, 'ai-text-v3', array['normal', 'finance']);
  assert public.ai_gateway_consent_status(a, 'ai-text-v3') = '{"granted": true, "scope": ["finance", "normal"]}'::jsonb;
  assert (select withdrawn_at is null and first_granted_at <= granted_at
          from ai_gateway_private.consents where user_id = a), 're-grant clears the withdrawal';
end $$;

-- 4. A grant needs a LIVE non-anonymous session of that very account.
do $$
declare
  a uuid := 'c1690000-0000-4000-8000-000000000001';
  sa uuid := 'c1690000-0000-4000-8000-0000000000a1';
  sb uuid := 'c1690000-0000-4000-8000-0000000000b1';
  b uuid := 'c1690000-0000-4000-8000-000000000002';
  unauthorized constant jsonb := '{"granted": false, "scope": [], "reason": "unauthorized"}'::jsonb;
begin
  -- B's session cannot consent for B's neighbour; an unknown session cannot either.
  assert public.ai_gateway_consent_grant(a, sb, 'ai-text-v2', array['normal']) = unauthorized,
    'another account''s session must not grant';
  assert public.ai_gateway_consent_grant(b, 'c1690000-0000-4000-8000-0000000000ff', 'ai-text-v2', array['normal']) = unauthorized,
    'unknown session must not grant';
  assert not exists (select 1 from ai_gateway_private.consents where user_id = b),
    'a refused grant writes nothing';
  assert public.ai_gateway_consent_status(a, 'ai-text-v3') = '{"granted": true, "scope": ["finance", "normal"]}'::jsonb,
    'a refused grant leaves the existing record untouched';
end $$;
reset role;
-- An anonymous account can never hold a grant, even with a live session row.
update auth.users set is_anonymous = true where id = 'c1690000-0000-4000-8000-000000000002';
set local role service_role;
do $$
begin
  assert public.ai_gateway_consent_grant(
    'c1690000-0000-4000-8000-000000000002', 'c1690000-0000-4000-8000-0000000000b1',
    'ai-text-v2', array['normal']
  ) = '{"granted": false, "scope": [], "reason": "unauthorized"}'::jsonb,
    'an anonymous account must not grant';
end $$;

-- 5. Invalid input is refused by the table, not just by the gateway.
do $$
declare
  a uuid := 'c1690000-0000-4000-8000-000000000001';
  sa uuid := 'c1690000-0000-4000-8000-0000000000a1';
begin
  begin
    perform public.ai_gateway_consent_grant(a, sa, 'ai-text-v2', array['health']);
    assert false, 'scope without the base class must be refused';
  exception when check_violation then null; end;
  begin
    perform public.ai_gateway_consent_grant(a, sa, 'ai-text-v2', array['normal', 'admin']);
    assert false, 'unknown scope class must be refused';
  exception when check_violation then null; end;
  begin
    perform public.ai_gateway_consent_grant(a, sa, 'ai-text-v2', '{}');
    assert false, 'empty scope must be refused';
  exception when check_violation then null; end;
  begin
    perform public.ai_gateway_consent_grant(a, sa, repeat('v', 65), array['normal']);
    assert false, 'oversized version must be refused';
  exception when check_violation then null; end;
  begin
    perform public.ai_gateway_consent_grant(a, sa, null, array['normal']);
    assert false, 'null version must be refused';
  exception when invalid_parameter_value then null; end;
  begin
    perform public.ai_gateway_consent_grant(a, sa, 'ai-text-v2', null);
    assert false, 'null scope must be refused';
  exception when invalid_parameter_value then null; end;
  begin
    perform public.ai_gateway_consent_grant(a, null, 'ai-text-v2', array['normal']);
    assert false, 'null session must be refused';
  exception when invalid_parameter_value then null; end;
  -- Refused calls left the good record untouched.
  assert public.ai_gateway_consent_status(a, 'ai-text-v3') = '{"granted": true, "scope": ["finance", "normal"]}'::jsonb;
end $$;
reset role;

-- 6. Account deletion removes the record by itself (no extra delete step).
do $$
declare
  a uuid := 'c1690000-0000-4000-8000-000000000001';
begin
  assert exists (select 1 from ai_gateway_private.consents where user_id = a);
  delete from auth.users where id = a;
  assert not exists (select 1 from ai_gateway_private.consents where user_id = a),
    'consent record must go with the account';
end $$;

rollback;
