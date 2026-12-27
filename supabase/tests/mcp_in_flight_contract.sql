-- L2-169: mcp_recheck, asked right before an answer leaves, gives the areas an
-- external access has at that moment, and null once it is closed in any way
-- mcp_resolve knows: revoked, time over, not yet exchanged, another target,
-- client disabled, consent withdrawn, copy gone. Only the server key calls it.
-- Runs on a local or throwaway database only; everything is rolled back.
\set ON_ERROR_STOP on
begin;
-- The helper below lives in pg_temp and is called under a client role. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
alter default privileges for role postgres grant execute on functions to public;

do $$ begin
  assert to_regprocedure('public.mcp_recheck(text,text)') is not null, 'mcp_recheck missing';
  assert not has_function_privilege('public', 'public.mcp_recheck(text,text)', 'EXECUTE');
  assert not has_function_privilege('anon', 'public.mcp_recheck(text,text)', 'EXECUTE');
  assert not has_function_privilege('authenticated', 'public.mcp_recheck(text,text)', 'EXECUTE');
  assert has_function_privilege('service_role', 'public.mcp_recheck(text,text)', 'EXECUTE');
end $$;

insert into auth.users(id, email) values
  ('51111111-1111-1111-1111-111111111111', 'in-flight-a@example.test'),
  ('52222222-2222-2222-2222-222222222222', 'in-flight-b@example.test');
insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training) values
  ('in-flight-client', 'In Flight', array['https://client.example/cb'], 'US', 'https://client.example/terms', 'no'),
  ('in-flight-other', 'Other', array['https://client.example/cb'], 'US', 'https://client.example/terms', 'no');

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.consent(granted boolean) returns void language sql as $$
  select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object('purpose', 'external_access',
    'granted', granted, 'textVersion', 'external-v1', 'scopeVersion', 1, 'decidedAt', clock_timestamp())));
$$;
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
set local role authenticated;
select pg_temp.consent(true);
reset role;
select pg_temp.as_user('52222222-2222-2222-2222-222222222222');
set local role authenticated;
select pg_temp.consent(true);
reset role;

-- One open access per id; [p_redeemed] false is a code not exchanged yet.
create function pg_temp.token(p_id text, p_user uuid, p_client text, p_redeemed boolean,
  p_expires interval default interval '10 minutes') returns void language sql as $$
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, created_at,
    expires_at, client_id, redirect_uri, resource, code_challenge, code_sha256, wrapped_key,
    redeemed_at)
  values (repeat(p_id, 32), p_user, repeat('a', 64), '{health,life}', 'In Flight',
    now() - interval '1 minute', now() + p_expires, p_client, 'https://client.example/cb',
    'https://fixture.invalid/mcp', repeat('C', 43), repeat(p_id, 64),
    case when p_redeemed then null else repeat('W', 80) end,
    case when p_redeemed then now() - interval '1 minute' else null end);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
    values (repeat(p_id, 32), repeat('n', 16), 'sealed', 6);
$$;
--  1: open (account A)      2: code not exchanged     3: time over
--  4: client disabled       5: open (account B)       6: copy gone
select pg_temp.token('1', '51111111-1111-1111-1111-111111111111', 'in-flight-client', true);
select pg_temp.token('2', '51111111-1111-1111-1111-111111111111', 'in-flight-client', false);
select pg_temp.token('3', '51111111-1111-1111-1111-111111111111', 'in-flight-client', true, interval '-1 second');
select pg_temp.token('4', '51111111-1111-1111-1111-111111111111', 'in-flight-other', true);
select pg_temp.token('5', '52222222-2222-2222-2222-222222222222', 'in-flight-client', true);
select pg_temp.token('6', '52222222-2222-2222-2222-222222222222', 'in-flight-client', true);
update mcp_private.clients set disabled_at = now() where client_id = 'in-flight-other';
delete from mcp_private.snapshots where token_id = repeat('6', 32);

set local role service_role;
do $$ declare here text := 'https://fixture.invalid/mcp'; begin
  assert public.mcp_recheck(repeat('1', 32), here) = '["health", "life"]'::jsonb,
    format('open: %s', public.mcp_recheck(repeat('1', 32), here));
  assert public.mcp_recheck(repeat('1', 32), 'https://other.invalid/mcp') is null, 'another target';
  assert public.mcp_recheck(repeat('2', 32), here) is null, 'code not exchanged';
  assert public.mcp_recheck(repeat('3', 32), here) is null, 'time over';
  assert public.mcp_recheck(repeat('4', 32), here) is null, 'client disabled';
  assert public.mcp_recheck(repeat('6', 32), here) is null, 'copy gone';
  assert public.mcp_recheck(repeat('f', 32), here) is null, 'unknown';
  -- The same answer mcp_resolve gives at the start of the request.
  assert public.mcp_resolve(repeat('1', 32), here)->'categories' = public.mcp_recheck(repeat('1', 32), here);
end $$;
reset role;

-- A scope narrowed while a call is in flight: the next check gives the new one.
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
set local role authenticated;
select public.mcp_refresh(repeat('1', 32), array['life'], 'bm9uY2Vub25jZW5vbmNl', 'eWVuaQ==');
reset role;
set local role service_role;
do $$ begin
  assert public.mcp_recheck(repeat('1', 32), 'https://fixture.invalid/mcp') = '["life"]'::jsonb, 'narrowed scope';
end $$;
reset role;

-- Revoked while in flight: closed at the check; the other account's stays open.
select pg_temp.as_user('51111111-1111-1111-1111-111111111111');
set local role authenticated;
select public.mcp_revoke(repeat('1', 32));
-- Another account cannot close B's access.
select public.mcp_revoke(repeat('5', 32));
reset role;
set local role service_role;
do $$ begin
  assert public.mcp_recheck(repeat('1', 32), 'https://fixture.invalid/mcp') is null, 'revoked';
  assert public.mcp_recheck(repeat('5', 32), 'https://fixture.invalid/mcp') = '["health", "life"]'::jsonb,
    'another account closed B';
end $$;
reset role;

-- The only mark of a revocation is enough, also while the copy is still there.
select pg_temp.token('7', '52222222-2222-2222-2222-222222222222', 'in-flight-client', true);
update mcp_private.tokens set revoked_at = now() where token_id = repeat('7', 32);
set local role service_role;
do $$ begin
  assert public.mcp_recheck(repeat('7', 32), 'https://fixture.invalid/mcp') is null, 'revoked mark';
end $$;
reset role;

-- Consent withdrawn while in flight: closed for that account.
select pg_temp.as_user('52222222-2222-2222-2222-222222222222');
set local role authenticated;
select pg_temp.consent(false);
reset role;
-- Without the revocation the withdrawal writes, the consent alone closes it.
select pg_temp.token('8', '52222222-2222-2222-2222-222222222222', 'in-flight-client', true);
set local role service_role;
do $$ begin
  assert public.mcp_recheck(repeat('5', 32), 'https://fixture.invalid/mcp') is null, 'consent withdrawn';
  assert public.mcp_recheck(repeat('8', 32), 'https://fixture.invalid/mcp') is null, 'consent withdrawn, row open';
end $$;
reset role;

rollback;
