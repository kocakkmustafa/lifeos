-- L2-166, L2-175: what an access and a client entered by an older version
-- become when the later migrations of external access arrive. The other
-- contracts begin on the finished schema; this one goes back to the schema of
-- 20261102000000_mcp_readonly.sql with the rollback files, enters rows as that
-- version did, and applies the later migrations again, one after the other.
-- Runs on a local or throwaway database only; everything is rolled back.
\set ON_ERROR_STOP on
set client_min_messages = warning;
begin;
-- New functions are closed by default (20261223210000): open for the helpers
-- of this transaction only; closed again before a migration is applied.
alter default privileges for role postgres grant execute on functions to public;

insert into auth.users(id, email) values
  ('51111111-1111-1111-1111-111111111111', 'older-client-a@example.test');

create function pg_temp.as_owner() returns void language sql as $$
  select set_config('request.jwt.claims',
    '{"sub":"51111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
$$;
-- The error of a statement run as the signed-in owner, or 'ok'.
create function pg_temp.owner_says(statement text) returns text language plpgsql as $$
begin
  perform pg_temp.as_owner();
  set local role authenticated;
  execute statement;
  reset role;
  return 'ok';
exception when raise_exception then
  reset role;
  return sqlerrm;
end $$;
-- An approval of today's app for the client of this test.
create function pg_temp.approve(token text) returns text language sql as $$
  select pg_temp.owner_says(format(
    $q$select public.mcp_authorize('older-client', 'https://client.example/cb', 'https://project.example/mcp',
      array['life'], repeat('c', 43), 'S256', repeat(%1$L, 64), repeat(%1$L, 32), repeat('0', 64),
      repeat('w', 80), 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy')$q$, token));
$$;
create function pg_temp.redeem(token text) returns jsonb language sql as $$
  select public.mcp_redeem(repeat(token, 64), 'older-client', 'https://client.example/cb',
    'https://project.example/mcp', repeat('c', 43));
$$;
create function pg_temp.resolve(token text) returns jsonb language sql as $$
  select public.mcp_resolve(repeat(token, 32), 'https://project.example/mcp');
$$;
alter default privileges for role postgres revoke execute on functions from public;

do $$ begin
  assert pg_temp.owner_says($q$select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object(
    'purpose', 'external_access', 'granted', true, 'textVersion', 'external-v1', 'scopeVersion', 1,
    'scope', '[]'::jsonb, 'decidedAt', now() - interval '1 day')))$q$) = 'ok', 'consent';
end $$;

-- ── Back to the first version, newest migration first ─────────────────────
\ir ../rollbacks/20261224910000_mcp_client_facts.sql
\ir ../rollbacks/20261224720000_mcp_in_flight.sql
\ir ../rollbacks/20261224710000_mcp_copy_end.sql
\ir ../rollbacks/20261224705000_mcp_client_lookup.sql
\ir ../rollbacks/20261223200000_mcp_token_limit.sql
\ir ../rollbacks/20261223130000_mcp_code_grant.sql

-- (1) A client of the first version: a key valid for days, no code, no return
--     address. It reads and its calls are logged.
do $$
declare said text;
begin
  said := pg_temp.owner_says($q$select public.mcp_register(repeat('1', 32), repeat('a', 64), array['life','finance'],
    'Older Client', now() + interval '30 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy')$q$);
  assert said = 'ok', '(1) register: ' || said;
  assert public.mcp_resolve(repeat('1', 32)) is not null, '(1) the key of the first version does not read';
  perform public.mcp_log(repeat('1', 32), 'get_daily_metrics', 'life', 3, 'ok');
end $$;

-- ── 20261223130000: access only through a code ────────────────────────────
\ir ../migrations/20261223130000_mcp_code_grant.sql

-- (2) The older key reads nothing, its copy is gone, it cannot be renewed; the
--     row and its log stay for the person to see. No older function is left.
do $$
declare said text;
begin
  assert (select revoked_at is not null and client_id is null and redeemed_at is null
            from mcp_private.tokens where token_id = repeat('1', 32)), '(2) the older access is still open';
  assert not exists (select 1 from mcp_private.snapshots where token_id = repeat('1', 32)), '(2) its copy was kept';
  assert pg_temp.resolve('1') is null, '(2) the older key still reads';
  said := pg_temp.owner_says($q$select public.mcp_refresh(repeat('1', 32), array['life'],
    'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy')$q$);
  assert said = 'token_inactive', '(2) renewed: ' || said;
  perform pg_temp.as_owner();
  assert (select count(*) from public.mcp_access_log(repeat('1', 32))) = 1, '(2) its log was lost';
  assert to_regprocedure('public.mcp_register(text,text,text[],text,timestamptz,text,text)') is null
     and to_regprocedure('public.mcp_resolve(text)') is null, '(2) a function of the first version is left';
end $$;

-- (3) It cannot be opened again: an open access needs a client and a code.
do $$
declare rule text;
begin
  update mcp_private.tokens set revoked_at = null where token_id = repeat('1', 32);
  raise exception '(3) the older access was opened again';
exception when check_violation then
  get stacked diagnostics rule = constraint_name;
  assert rule in ('tokens_open_needs_grant', 'tokens_open_is_short'), rule;
end $$;

-- (4) A client as this version enters it: a name and a return address, nothing
--     about who it is. One access is open (2), one code not used yet (3).
insert into mcp_private.clients(client_id, name, redirect_uris)
  values ('older-client', 'Older Client', array['https://client.example/cb']);
do $$ begin
  assert pg_temp.approve('2') = 'ok' and pg_temp.redeem('2') is not null, '(4) first access';
  assert pg_temp.approve('3') = 'ok', '(4) second approval';
end $$;

-- ── 20261223200000 to 20261224720000: nothing open is touched ─────────────
\ir ../migrations/20261223200000_mcp_token_limit.sql
\ir ../migrations/20261224705000_mcp_client_lookup.sql
\ir ../migrations/20261224710000_mcp_copy_end.sql
\ir ../migrations/20261224720000_mcp_in_flight.sql

-- (5) The client keeps its open access and its unused code, and the check
--     before the answer agrees. The clean-up takes only what ended.
do $$ begin
  perform mcp_private.end_ended_copies();
  assert pg_temp.resolve('2') is not null, '(5) the open access was closed';
  assert public.mcp_recheck(repeat('2', 32), 'https://project.example/mcp') = '["life"]'::jsonb, '(5) recheck';
  assert (select revoked_at is null and wrapped_key is not null from mcp_private.tokens
           where token_id = repeat('3', 32)), '(5) the unused code was closed';
  assert public.mcp_recheck(repeat('1', 32), 'https://project.example/mcp') is null, '(5) the older key';
end $$;

-- ── 20261224910000: a client says who it is ───────────────────────────────
\ir ../migrations/20261224910000_mcp_client_facts.sql

-- (6) A client entered before, without its facts, is switched off: it is not
--     named, gets no approval, exchanges no code, and its open access reads
--     nothing.
do $$
declare said text;
begin
  assert (select disabled_at is not null from mcp_private.clients where client_id = 'older-client'),
    '(6) the client without facts is still on';
  assert pg_temp.resolve('2') is null, '(6) its open access still reads';
  assert public.mcp_recheck(repeat('2', 32), 'https://project.example/mcp') is null, '(6) recheck';
  assert pg_temp.redeem('3') is null, '(6) its code was exchanged';
  said := pg_temp.approve('4');
  assert said = 'invalid_request', '(6) approved: ' || said;
  perform pg_temp.as_owner();
  assert public.mcp_client_facts('older-client', 'https://client.example/cb') is null, '(6) it is named';
  assert to_regprocedure('public.mcp_client_lookup(text,text)') is null, '(6) the lookup by name is left';
end $$;

-- (7) Switched on it can only be with all its facts.
do $$
begin
  update mcp_private.clients set disabled_at = null where client_id = 'older-client';
  raise exception '(7) switched on without facts';
exception when check_violation then null;
end $$;
do $$
declare said text;
begin
  update mcp_private.clients set disabled_at = null, country = 'US',
    terms_url = 'https://client.example/terms', training = 'no' where client_id = 'older-client';
  perform pg_temp.as_owner();
  assert public.mcp_client_facts('older-client', 'https://client.example/cb') ->> 'country' = 'US', '(7) its facts';
  said := pg_temp.approve('4');
  assert said = 'ok', '(7) a new approval: ' || said;
  assert pg_temp.redeem('4') is not null and pg_temp.resolve('4') is not null, '(7) a new access';
  assert pg_temp.resolve('1') is null, '(7) the older key reads again';
end $$;

\echo 'PASS mcp_older_client: older accesses are closed, an older client is off until its facts are entered'
rollback;
