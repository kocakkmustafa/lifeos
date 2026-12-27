-- L2-168: when an external access ends, its sealed copy and the wrapped key of
-- a code nobody redeemed go at once (mcp_private.end_ended_copies, every
-- minute), not with the hourly purge; what is still open is not touched, and
-- the token row stays for its log. Only the owner runs it.
-- Runs on a local or throwaway database only; everything is rolled back.
\set ON_ERROR_STOP on
begin;

-- Nobody but the owner (the job) may run it.
do $$ begin
  assert not has_function_privilege('public', 'mcp_private.end_ended_copies()', 'EXECUTE');
  assert not has_function_privilege('anon', 'mcp_private.end_ended_copies()', 'EXECUTE');
  assert not has_function_privilege('authenticated', 'mcp_private.end_ended_copies()', 'EXECUTE');
  assert not has_function_privilege('service_role', 'mcp_private.end_ended_copies()', 'EXECUTE');
end $$;

insert into auth.users(id, email) values
  ('41111111-1111-1111-1111-111111111111', 'copy-end-a@example.test'),
  ('42222222-2222-2222-2222-222222222222', 'copy-end-b@example.test');
insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training)
  values ('copy-end-client', 'Copy End', array['https://client.example/cb'], 'US', 'https://client.example/terms', 'no');

create function pg_temp.token(p_id text, p_user uuid, p_created interval, p_expires interval,
  p_redeemed boolean, p_revoked boolean) returns void language sql as $$
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, created_at,
    expires_at, client_id, redirect_uri, resource, code_challenge, code_sha256, wrapped_key,
    redeemed_at, revoked_at)
  values (repeat(p_id, 32), p_user, repeat('a', 64), '{life}', 'Copy End', now() + p_created,
    now() + p_expires, 'copy-end-client', 'https://client.example/cb', 'https://fixture.invalid/mcp',
    repeat('C', 43), repeat(p_id, 64),
    case when p_redeemed then null else repeat('W', 80) end,
    case when p_redeemed then now() + p_created else null end,
    case when p_revoked then now() - interval '10 seconds' else null end);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
    values (repeat(p_id, 32), repeat('n', 16), 'sealed', 6);
$$;

--  1: code never redeemed, its five minutes ran out (key and copy still there)
--  2: redeemed, its fifteen minutes ran out
--  3: revoked while open (a copy written back after the revocation stands in)
--  4: code not redeemed yet, still in time (another account)
--  5: redeemed, still open
--  6: code not redeemed, revoked while in time (consent withdrawn, or revoked)
select pg_temp.token('1', '41111111-1111-1111-1111-111111111111', interval '-6 minutes', interval '-1 minute', false, false);
select pg_temp.token('2', '41111111-1111-1111-1111-111111111111', interval '-16 minutes', interval '-10 seconds', true, false);
select pg_temp.token('3', '41111111-1111-1111-1111-111111111111', interval '-5 minutes', interval '10 minutes', true, true);
select pg_temp.token('4', '42222222-2222-2222-2222-222222222222', interval '-1 minute', interval '4 minutes', false, false);
select pg_temp.token('5', '42222222-2222-2222-2222-222222222222', interval '-2 minutes', interval '13 minutes', true, false);
select pg_temp.token('6', '41111111-1111-1111-1111-111111111111', interval '-1 minute', interval '4 minutes', false, true);

do $$
declare r record;
begin
  select * into r from mcp_private.end_ended_copies();
  assert r.keys = 2, format('keys taken: %s', r.keys);
  assert r.copies = 4, format('copies taken: %s', r.copies);

  -- 1: the key is gone and the code is closed; 1 to 3: no copy left.
  assert (select wrapped_key is null and revoked_at is not null
            from mcp_private.tokens where token_id = repeat('1', 32)), 'key of an ended code kept';
  assert (select wrapped_key is null from mcp_private.tokens where token_id = repeat('6', 32)),
    'key of a revoked code kept';
  assert not exists (select 1 from mcp_private.snapshots
                      where token_id in (repeat('1', 32), repeat('2', 32), repeat('3', 32), repeat('6', 32))),
    'a copy of an ended access kept';
  -- The token rows stay for their log.
  assert (select count(*) from mcp_private.tokens) = 6, 'a token row was removed';
  -- 4 and 5 are open: key, copy and times as they were.
  assert (select wrapped_key is not null and revoked_at is null
            from mcp_private.tokens where token_id = repeat('4', 32)), 'key of an open code taken';
  assert (select revoked_at is null from mcp_private.tokens where token_id = repeat('5', 32)),
    'an open access was closed';
  assert (select count(*) from mcp_private.snapshots
           where token_id in (repeat('4', 32), repeat('5', 32))) = 2, 'a copy of an open access taken';

  -- A second run finds nothing more.
  select * into r from mcp_private.end_ended_copies();
  assert r.keys = 0 and r.copies = 0, 'a second run changed something';
end $$;

-- The server refuses the ended accesses too (as before this change).
do $$ begin
  assert public.mcp_resolve(repeat('2', 32), 'https://fixture.invalid/mcp') is null, 'ended access resolved';
end $$;

-- Every minute where pg_cron is (CI); watched for late and stuck runs.
do $$ begin
  assert (select count(*) from ops_private.rules where subject = 'mcp-end-ended-copies' and active
           and kind in ('job_late', 'job_stuck')) = 2, 'job not watched';
end $$;
do $$
declare ok boolean;
begin
  if pg_catalog.to_regclass('cron.job') is not null then
    -- EXECUTE does not set FOUND: the answer is read into a variable.
    execute $q$select exists (select 1 from cron.job where jobname = 'mcp-end-ended-copies'
                and schedule = '* * * * *' and btrim(command) = 'select mcp_private.end_ended_copies();')$q$
      into ok;
    if not ok then raise exception 'job mcp-end-ended-copies not scheduled every minute'; end if;
  end if;
end $$;

\echo 'PASS mcp_copy_end: ended copies and unredeemed keys go at once, open ones stay, owner only'
rollback;
