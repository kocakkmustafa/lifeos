-- L2-006: what one account can store through external access is bounded
-- (20261223200000_mcp_token_limit_and_purge.sql). Local, disposable database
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
insert into mcp_private.clients(client_id, name, redirect_uris)
  values ('limit-client', 'Limit', array['https://client.example/cb']);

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
-- now() stands still in a transaction, so a token is aged by moving its times.
create function pg_temp.age(p_token text, p_created interval, p_ended interval) returns void language sql as $$
  update mcp_private.tokens set created_at = now() - p_created, expires_at = now() - p_ended,
         revoked_at = coalesce(revoked_at, now() - p_ended)
   where token_id = p_token;
$$;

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

-- (c) The purge: the copy of an ended token goes at once, token rows and their
--     log 90 days after the end, a token in use keeps everything.
do $$
declare n bigint;
begin
  delete from mcp_private.tokens where user_id = '31111111-1111-1111-1111-111111111111';
  for i in 1..4 loop
    assert pg_temp.authorize('31111111-1111-1111-1111-111111111111', i) = 'ok', '(c) approval';
    insert into mcp_private.access_log(token_id, tool, outcome) values (pg_temp.token(i), 't', 'ok');
  end loop;
  perform pg_temp.age(pg_temp.token(2), interval '100 days', interval '89 days');
  perform pg_temp.age(pg_temp.token(3), interval '120 days', interval '91 days');
  -- expired only 80 days ago, but revoked 91 days ago: the revocation counts
  perform pg_temp.age(pg_temp.token(4), interval '120 days', interval '80 days');
  update mcp_private.tokens set revoked_at = now() - interval '91 days' where token_id = pg_temp.token(4);
  -- each logged call happened while its token was still in use
  update mcp_private.access_log l set at = least(t.revoked_at, t.expires_at) - interval '1 minute'
    from mcp_private.tokens t
   where l.token_id = t.token_id and t.token_id in (pg_temp.token(2), pg_temp.token(3), pg_temp.token(4));
  -- never revoked, ended 91 days ago, but its log shows a call of last week
  assert pg_temp.authorize('31111111-1111-1111-1111-111111111111', 5) = 'ok', '(c) approval 5';
  update mcp_private.tokens set created_at = now() - interval '91 days 5 minutes',
         expires_at = now() - interval '91 days' where token_id = pg_temp.token(5);
  insert into mcp_private.access_log(token_id, tool, outcome, at)
    values (pg_temp.token(5), 't', 'denied', now() - interval '7 days');
  -- never revoked, ended 92 days ago, nothing logged since
  assert pg_temp.authorize('31111111-1111-1111-1111-111111111111', 6) = 'ok', '(c) approval 6';
  update mcp_private.tokens set created_at = now() - interval '92 days 5 minutes',
         expires_at = now() - interval '92 days' where token_id = pg_temp.token(6);

  -- never revoked, ran out two minutes ago, no approval after it: the purge alone
  -- removes its copy, the row stays
  assert pg_temp.authorize('31111111-1111-1111-1111-111111111111', 7) = 'ok', '(c) approval 7';
  update mcp_private.tokens set created_at = now() - interval '7 minutes',
         expires_at = now() - interval '2 minutes' where token_id = pg_temp.token(7);
  -- never revoked: a code that ran out 30 seconds ago keeps its copy a little (after the last
  -- approval, which removes copies of ended codes itself)
  update mcp_private.tokens set created_at = now() - interval '330 seconds',
         expires_at = now() - interval '30 seconds' where token_id = pg_temp.token(1);
  n := mcp_private.purge_ended_tokens();
  assert n = 3, '(c) removed ' || n;
  assert (select array_agg(token_id order by token_id) from mcp_private.tokens
           where user_id = '31111111-1111-1111-1111-111111111111')
    = array[pg_temp.token(1), pg_temp.token(2), pg_temp.token(5), pg_temp.token(7)], '(c) wrong tokens left';
  assert not exists (select 1 from mcp_private.snapshots where token_id = pg_temp.token(7)), '(c) copy of 7 kept';
  assert (select revoked_at from mcp_private.tokens where token_id = pg_temp.token(7)) is null, '(c) 7 was revoked';
  assert not exists (select 1 from mcp_private.snapshots where token_id = pg_temp.token(5)), '(c) copy of 5 kept';
  assert (select count(*) from mcp_private.access_log l join mcp_private.tokens t using (token_id)
           where t.user_id = '31111111-1111-1111-1111-111111111111') = 3, '(c) access log';
  assert exists (select 1 from mcp_private.snapshots where token_id = pg_temp.token(1)), '(c) copy in use removed';
  assert not exists (select 1 from mcp_private.snapshots where token_id = pg_temp.token(2)), '(c) ended copy kept';
  assert exists (select 1 from mcp_private.snapshots where token_id = pg_temp.token(100001)), '(c) foreign copy removed';
end $$;

-- (d) No client may call either function, and the trigger stands.
do $$
begin
  assert not has_function_privilege('anon', 'mcp_private.purge_ended_tokens()', 'execute');
  assert not has_function_privilege('authenticated', 'mcp_private.purge_ended_tokens()', 'execute');
  assert not has_function_privilege('service_role', 'mcp_private.purge_ended_tokens()', 'execute');
  assert not has_function_privilege('authenticated', 'mcp_private.limit_new_tokens()', 'execute');
  assert exists (select 1 from pg_trigger where tgname = 'trg_mcp_tokens_limit_new'
                  and tgrelid = 'mcp_private.tokens'::regclass and tgenabled = 'O'), '(d) trigger';
end $$;

select 'mcp_token_limit_contract PASS' as result;
rollback;
