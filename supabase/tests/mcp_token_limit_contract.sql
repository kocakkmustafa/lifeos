-- L2-006: what one account can store through external access is bounded
-- (20261223200000_mcp_token_limit.sql). Local, disposable database
-- only; everything is rolled back.
\set ON_ERROR_STOP on
begin;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
alter default privileges for role postgres grant execute on functions to public;

insert into auth.users(id, email) values
  ('31111111-1111-1111-1111-111111111111', 'mcp-limit-a@example.test'),
  ('32222222-2222-2222-2222-222222222222', 'mcp-limit-b@example.test');
insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training)
  values ('limit-client', 'Limit', array['https://client.example/cb'], 'US', 'https://client.example/terms', 'no');

create function pg_temp.as_user(p_user uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.token(n int) returns text language sql as $$ select lpad(to_hex(n), 32, '0') $$;
-- One approval through the app's own function; returns 'ok' or the error.
create function pg_temp.authorize(p_user uuid, n int) returns text language plpgsql as $$
begin
  perform pg_temp.as_user(p_user);
  set local role authenticated;
  perform public.mcp_authorize('limit-client', 'https://client.example/cb', 'https://project.example/mcp',
    array['life'], repeat('c', 43), 'S256', lpad(to_hex(n), 64, '0'), pg_temp.token(n), repeat('0', 64),
    repeat('w', 80), 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
  reset role;
  return 'ok';
exception when raise_exception then
  reset role;
  return sqlerrm;
end $$;
do $$
declare u uuid;
begin
  foreach u in array array['31111111-1111-1111-1111-111111111111', '32222222-2222-2222-2222-222222222222']::uuid[] loop
    perform pg_temp.as_user(u);
    set local role authenticated;
    perform public.consent_record(u, jsonb_build_array(jsonb_build_object('purpose', 'external_access',
      'granted', true, 'textVersion', 'external-v1', 'scopeVersion', 1, 'scope', '[]'::jsonb,
      'decidedAt', now() - interval '1 day')));
    reset role;
  end loop;
end $$;

-- (a) Approvals one after the other, each ended at once: the 101st within a day
--     is refused, with the error the limit of five already uses.
do $$
declare r text;
begin
  perform pg_temp.authorize('32222222-2222-2222-2222-222222222222', 100000);
  for i in 1..100 loop
    r := pg_temp.authorize('31111111-1111-1111-1111-111111111111', i);
    assert r = 'ok', '(a) approval ' || i || ': ' || r;
    update mcp_private.tokens set revoked_at = now() where token_id = pg_temp.token(i);
  end loop;
  r := pg_temp.authorize('31111111-1111-1111-1111-111111111111', 101);
  assert r = 'too_many_tokens', '(a) the 101st approval of a day: ' || r;
  assert not exists (select 1 from mcp_private.tokens where token_id = pg_temp.token(101)), '(a) row written';
end $$;

-- (b) Another account is not limited by it, and a day later the first one may
--     approve again.
do $$
declare r text;
begin
  r := pg_temp.authorize('32222222-2222-2222-2222-222222222222', 100001);
  assert r = 'ok', '(b) other account: ' || r;
  update mcp_private.tokens set created_at = created_at - interval '1 day'
   where user_id = '31111111-1111-1111-1111-111111111111';
  r := pg_temp.authorize('31111111-1111-1111-1111-111111111111', 101);
  assert r = 'ok', '(b) a day later: ' || r;
end $$;

-- (c) No client may call the trigger function, and the trigger stands. What
--     ended is removed by the retention job (server_record_retention_contract.sql).
do $$
begin
  assert not has_function_privilege('authenticated', 'mcp_private.limit_new_tokens()', 'execute');
  assert exists (select 1 from pg_trigger where tgname = 'trg_mcp_tokens_limit_new'
                  and tgrelid = 'mcp_private.tokens'::regclass and tgenabled = 'O'), '(d) trigger';
end $$;

select 'mcp_token_limit_contract PASS' as result;
rollback;
