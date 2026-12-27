-- L2-167, L2-175: who the client is, for the approval screen of the app.
-- Runs on a local or throwaway database only; everything is rolled back.
\set ON_ERROR_STOP on
begin;
alter default privileges for role postgres grant execute on functions to public;

insert into auth.users(id, email) values
  ('31111111-1111-1111-1111-111111111111', 'lookup-a@example.test'),
  ('32222222-2222-2222-2222-222222222222', 'lookup-b@example.test');

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;

insert into mcp_private.clients(client_id, name, redirect_uris, disabled_at, country, terms_url, training) values
  ('lookup-client', 'Lookup Client', array['https://client.example/cb', 'http://127.0.0.1:4100/cb'], null,
   'US', 'https://client.example/terms', 'choice'),
  ('lookup-off', 'Switched Off', array['https://off.example/cb'], now(), 'US', 'https://off.example/terms', 'no'),
  -- L2-175: one part missing each; never offered.
  ('no-country', 'No Country', array['https://client.example/cb'], null, null, 'https://client.example/terms', 'no'),
  ('no-terms', 'No Terms', array['https://client.example/cb'], null, 'US', null, 'no'),
  ('no-training', 'No Training', array['https://client.example/cb'], null, 'US', 'https://client.example/terms', null);

-- L2-175: a part that cannot be read as what it is does not get in.
do $$
declare bad text;
begin
  foreach bad in array array[
    $q$update mcp_private.clients set country = 'usa' where client_id = 'lookup-client'$q$,
    $q$update mcp_private.clients set terms_url = 'http://client.example/terms' where client_id = 'lookup-client'$q$,
    $q$update mcp_private.clients set terms_url = 'https://a@client.example/' where client_id = 'lookup-client'$q$,
    $q$update mcp_private.clients set training = 'maybe' where client_id = 'lookup-client'$q$]
  loop
    begin
      execute bad;
      raise exception 'accepted: %', bad;
    exception when check_violation then null;
    end;
  end loop;
end $$;

-- Only a signed-in account may ask; never anon, never the server key.
do $$ begin
  assert has_function_privilege('authenticated', 'public.mcp_client_facts(text,text)', 'EXECUTE');
  assert not has_function_privilege('anon', 'public.mcp_client_facts(text,text)', 'EXECUTE');
  assert not has_function_privilege('service_role', 'public.mcp_client_facts(text,text)', 'EXECUTE');
end $$;

-- Without a session: refused.
do $$ begin
  begin
    perform public.mcp_client_facts('lookup-client', 'https://client.example/cb');
    raise exception 'lookup without a session answered';
  exception when sqlstate '28000' then null;
  end;
end $$;

select pg_temp.as_user('31111111-1111-1111-1111-111111111111');
set local role authenticated;

-- Without a consent for external access: refused, nothing told about the client.
do $$ begin
  begin
    perform public.mcp_client_facts('lookup-client', 'https://client.example/cb');
    raise exception 'lookup without consent answered';
  exception when raise_exception then
    if sqlerrm <> 'consent_required' then raise; end if;
  end;
end $$;

select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object('purpose', 'external_access',
  'granted', true, 'textVersion', 'external-v1', 'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - interval '2 days')));

do $$ begin
  -- The right client and one of its own return addresses: all of it.
  assert public.mcp_client_facts('lookup-client', 'https://client.example/cb') =
    '{"name":"Lookup Client","country":"US","termsUrl":"https://client.example/terms","training":"choice"}'::jsonb;
  assert public.mcp_client_facts('lookup-client', 'http://127.0.0.1:4100/cb') ->> 'name' = 'Lookup Client';
  -- L2-175: a client with a part missing is not offered.
  assert public.mcp_client_facts('no-country', 'https://client.example/cb') is null;
  assert public.mcp_client_facts('no-terms', 'https://client.example/cb') is null;
  assert public.mcp_client_facts('no-training', 'https://client.example/cb') is null;
  -- Every wrong part: the same null.
  assert public.mcp_client_facts('lookup-client', 'https://client.example/cb/') is null;
  assert public.mcp_client_facts('lookup-client', 'https://client.example/cb?x=1') is null;
  assert public.mcp_client_facts('lookup-client', 'https://evil.example/cb') is null;
  assert public.mcp_client_facts('lookup-other', 'https://client.example/cb') is null;
  assert public.mcp_client_facts('lookup-off', 'https://off.example/cb') is null;
  assert public.mcp_client_facts('x', 'https://client.example/cb') is null;
  assert public.mcp_client_facts(null, null) is null;
  assert public.mcp_client_facts('lookup-client', repeat('h', 501)) is null;
end $$;

reset role;

-- A withdrawn consent closes it again.
select pg_temp.as_user('31111111-1111-1111-1111-111111111111');
set local role authenticated;
select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object('purpose', 'external_access',
  'granted', false, 'textVersion', 'external-v1', 'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - interval '1 day')));
do $$ begin
  begin
    perform public.mcp_client_facts('lookup-client', 'https://client.example/cb');
    raise exception 'lookup after a withdrawal answered';
  exception when raise_exception then
    if sqlerrm <> 'consent_required' then raise; end if;
  end;
end $$;

-- Another account's consent counts for nobody else.
select pg_temp.as_user('32222222-2222-2222-2222-222222222222');
set local role authenticated;
do $$ begin
  begin
    perform public.mcp_client_facts('lookup-client', 'https://client.example/cb');
    raise exception 'lookup of an account without consent answered';
  exception when raise_exception then
    if sqlerrm <> 'consent_required' then raise; end if;
  end;
end $$;
reset role;

-- Nothing was written.
do $$ begin
  assert (select count(*) from mcp_private.tokens) = 0;
end $$;

rollback;
