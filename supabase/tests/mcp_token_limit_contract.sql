-- L2-006: what one account can store through mcp_register is bounded
-- (20261222000000_mcp_token_limit_and_purge.sql). Local, disposable database
-- only; everything is rolled back.
\set ON_ERROR_STOP on
begin;

insert into auth.users(id, email) values
  ('31111111-1111-1111-1111-111111111111', 'mcp-limit-a@example.test'),
  ('32222222-2222-2222-2222-222222222222', 'mcp-limit-b@example.test');

create function pg_temp.register(p_user uuid, p_token text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  set local role authenticated;
  perform public.mcp_register(p_token, repeat('0', 64), array['life'], 'x',
    now() + interval '7 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
  reset role;
end $$;
-- now() stands still in a transaction, so a token is aged by moving its times.
create function pg_temp.age(p_token text, p_created interval, p_expired interval) returns void language sql as $$
  update mcp_private.tokens set created_at = now() - p_created, expires_at = now() - p_expired
   where token_id = p_token;
$$;
create function pg_temp.token(n int) returns text language sql as $$ select lpad(n::text, 32, '0') $$;

-- (a) Short-lived tokens, one after the other: snapshots do not pile up, and
--     the 21st registration within a day is refused.
select pg_temp.register('32222222-2222-2222-2222-222222222222', repeat('b', 32));
do $$
begin
  for i in 1..20 loop
    perform pg_temp.register('31111111-1111-1111-1111-111111111111', pg_temp.token(i));
    assert (select count(*) from mcp_private.snapshots s join mcp_private.tokens t using (token_id)
             where t.user_id = '31111111-1111-1111-1111-111111111111') = 1, '(a) snapshots piled up at ' || i;
    if i % 2 = 0 then
      perform pg_temp.age(pg_temp.token(i), interval '2 hours', interval '1 hour');
    else
      update mcp_private.tokens set revoked_at = now() where token_id = pg_temp.token(i);
    end if;
  end loop;
  begin
    perform pg_temp.register('31111111-1111-1111-1111-111111111111', pg_temp.token(21));
    raise exception '(a) the 21st registration of a day was accepted';
  exception when raise_exception then
    if sqlerrm <> 'too_many_tokens' then raise; end if;
  end;
end $$;

-- (b) Another account is neither limited nor cleaned by it, and a day later the
--     first one may register again.
do $$
begin
  assert exists (select 1 from mcp_private.snapshots where token_id = repeat('b', 32)), '(b) foreign snapshot removed';
  perform pg_temp.register('32222222-2222-2222-2222-222222222222', repeat('c', 32));
  update mcp_private.tokens set created_at = created_at - interval '1 day'
   where user_id = '31111111-1111-1111-1111-111111111111';
  perform pg_temp.register('31111111-1111-1111-1111-111111111111', pg_temp.token(21));
end $$;

-- (c) The purge: ended snapshots go at once, token rows and their log 90 days
--     after the end, a token in use keeps everything.
do $$
declare n bigint;
begin
  delete from mcp_private.tokens where user_id = '31111111-1111-1111-1111-111111111111';
  for i in 1..4 loop
    perform pg_temp.register('31111111-1111-1111-1111-111111111111', pg_temp.token(i));
    insert into mcp_private.access_log(token_id, tool, outcome) values (pg_temp.token(i), 't', 'ok');
  end loop;
  perform pg_temp.age(pg_temp.token(2), interval '100 days', interval '89 days');
  perform pg_temp.age(pg_temp.token(3), interval '120 days', interval '91 days');
  -- revoked long ago, would have expired only 80 days ago: the revocation counts
  perform pg_temp.age(pg_temp.token(4), interval '120 days', interval '80 days');
  update mcp_private.tokens set revoked_at = now() - interval '91 days' where token_id = pg_temp.token(4);

  set local role service_role;
  n := public.purge_mcp_ended_tokens();
  reset role;
  assert n = 2, '(c) removed ' || n;
  assert (select array_agg(token_id order by token_id) from mcp_private.tokens
           where user_id = '31111111-1111-1111-1111-111111111111')
    = array[pg_temp.token(1), pg_temp.token(2)], '(c) wrong tokens left';
  assert (select count(*) from mcp_private.access_log) = 2, '(c) access log';
  assert (select array_agg(token_id order by token_id) from mcp_private.snapshots)
    = array[pg_temp.token(1), repeat('b', 32), repeat('c', 32)], '(c) snapshots';
end $$;

-- (d) No client may call the purge.
do $$
begin
  assert not has_function_privilege('anon', 'public.purge_mcp_ended_tokens()', 'execute');
  assert not has_function_privilege('authenticated', 'public.purge_mcp_ended_tokens()', 'execute');
  assert has_function_privilege('service_role', 'public.purge_mcp_ended_tokens()', 'execute');
end $$;

select 'mcp_token_limit_contract PASS' as result;
rollback;
