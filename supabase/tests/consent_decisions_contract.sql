-- L2-112 consent decisions contract: who may write them, what they open, and
-- that nothing is reserved, stored or handed out without one. Synthetic rows on
-- a disposable LOCAL database only; everything ends in ROLLBACK.
\set ON_ERROR_STOP on
begin;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
alter default privileges for role postgres grant execute on functions to public;

insert into auth.users(id, email, created_at) values
  ('a1120000-0000-4000-8000-000000000001', 'decide-a@example.test', now()),
  ('a1120000-0000-4000-8000-000000000002', 'decide-b@example.test', now());
insert into auth.sessions(id, user_id) values
  ('a1120000-0000-4000-8000-0000000000a1', 'a1120000-0000-4000-8000-000000000001'),
  ('a1120000-0000-4000-8000-0000000000b1', 'a1120000-0000-4000-8000-000000000002');

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;
-- One decision, `ago` before now.
create function pg_temp.decision(purpose text, granted boolean, version text, ago interval)
returns jsonb language sql as $$
  select jsonb_build_array(jsonb_build_object('purpose', purpose, 'granted', granted,
    'textVersion', version, 'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - ago));
$$;
insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training)
  values ('contract-client', 'Contract', array['https://client.example/cb'], 'US', 'https://client.example/terms', 'no');
create function pg_temp.register(token text) returns text language plpgsql as $$
begin
  perform public.mcp_authorize('contract-client', 'https://client.example/cb', 'https://project.example/mcp',
    array['life'], repeat('c', 43), 'S256', repeat(token, 64), repeat(token, 32), repeat('0', 64),
    repeat('w', 80), 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
  return 'ok';
exception when raise_exception then return sqlerrm;
end $$;
create function pg_temp.redeem(token text) returns jsonb language sql as $$
  select public.mcp_redeem(repeat(token, 64), 'contract-client', 'https://client.example/cb',
    'https://project.example/mcp', repeat('c', 43));
$$;
create function pg_temp.resolve(token text) returns jsonb language sql as $$
  select public.mcp_resolve(repeat(token, 32), 'https://project.example/mcp');
$$;

-- 1. The job role and a visitor cannot write a decision; nobody reads the table.
do $$ begin
  assert not has_function_privilege('anon', 'public.consent_record(uuid,jsonb)', 'EXECUTE');
  assert not has_function_privilege('service_role', 'public.consent_record(uuid,jsonb)', 'EXECUTE');
  assert has_function_privilege('authenticated', 'public.consent_record(uuid,jsonb)', 'EXECUTE');
  assert not has_table_privilege('service_role', 'ai_gateway_private.consent_decisions', 'SELECT');
  assert not has_table_privilege('authenticated', 'ai_gateway_private.consent_decisions', 'SELECT');
end $$;

-- 2. External access: closed without a decision, with an older text, with
--    another purpose, with another account's consent; open with its own.
select pg_temp.as_user('a1120000-0000-4000-8000-000000000002');
set local role authenticated;
select public.consent_record(auth.uid(), pg_temp.decision('external_access', true, 'external-v1', '5 days'));
select pg_temp.as_user('a1120000-0000-4000-8000-000000000001');
do $$ begin
  assert pg_temp.register('a') = 'consent_required', 'the consent of another account opened it';
  perform public.consent_record(auth.uid(), pg_temp.decision('ai_transfer', true, 'ai-text-v3', '9 days'));
  assert pg_temp.register('a') = 'consent_required', 'another purpose opened it';
  perform public.consent_record(auth.uid(), pg_temp.decision('external_access', true, 'external-v0', '8 days'));
  assert pg_temp.register('a') = 'consent_required', 'an older text opened it';
  perform public.consent_record(auth.uid(), pg_temp.decision('external_access', true, 'external-v1', '7 days'));
  assert pg_temp.register('a') = 'ok', 'a current consent must open it';
end $$;
reset role;
do $$ begin
  assert (select count(*) from mcp_private.tokens where user_id = 'a1120000-0000-4000-8000-000000000001') = 1,
    'a refused call left a row';
  -- Version and time are kept, for each decision.
  assert (select count(*) from ai_gateway_private.consent_decisions
          where user_id = 'a1120000-0000-4000-8000-000000000001'
            and decided_at < now() - interval '6 days' and recorded_at = now()) = 3;
end $$;
set local role service_role;
do $$ begin
  assert pg_temp.redeem('a') is not null;
  assert pg_temp.resolve('a') is not null;
end $$;

-- A snapshot is not renewed with an outdated consent; closing the token works.
reset role;
create temp table kept on commit drop as select * from ai_gateway_private.consent_decisions
  where user_id = 'a1120000-0000-4000-8000-000000000001';
delete from ai_gateway_private.consent_decisions
  where user_id = 'a1120000-0000-4000-8000-000000000001' and text_version = 'external-v1';
set local role authenticated;
do $$ begin
  begin
    perform public.mcp_refresh(repeat('a', 32), array['life'], 'bm9uY2Vub25jZW5vbmNl', 'bmV1');
    raise exception 'a snapshot was stored without a consent';
  exception when raise_exception then assert sqlerrm = 'consent_required', sqlerrm;
  end;
end $$;
reset role;
do $$ begin
  assert (select ciphertext from mcp_private.snapshots where token_id = repeat('a', 32)) = 'Y2lwaGVy';
end $$;
insert into ai_gateway_private.consent_decisions
    (user_id, purpose, granted, text_version, scope_version, scope, decided_at)
  select user_id, purpose, granted, text_version, scope_version, scope, decided_at
    from kept where text_version = 'external-v1';

-- 3. A withdrawal closes the token, for good: a new consent makes no old token
--    valid again. A grant that an old device sends late opens nothing.
set local role authenticated;
do $$ begin
  perform public.consent_record(auth.uid(), pg_temp.decision('external_access', false, 'external-v1', '3 days'));
  assert pg_temp.register('b') = 'consent_required', 'a withdrawn consent still opens';
  perform public.consent_record(auth.uid(), pg_temp.decision('external_access', true, 'external-v1', '4 days'));
  assert pg_temp.register('b') = 'consent_required', 'a late old grant undid the withdrawal';
  perform public.consent_record(auth.uid(), pg_temp.decision('external_access', true, 'external-v1', '2 days'));
  assert pg_temp.register('b') = 'ok', 'a newer grant must open it';
  assert pg_temp.register('c') = 'ok';
end $$;
set local role service_role;
do $$ begin
  assert pg_temp.resolve('a') is null, 'the old token came back';
  assert pg_temp.redeem('b') is not null;
  assert pg_temp.resolve('b') is not null;
end $$;
-- The server itself refuses as well, even when a token was left open.
reset role;
update ai_gateway_private.consent_decisions set text_version = 'external-v0'
  where user_id = 'a1120000-0000-4000-8000-000000000001' and purpose = 'external_access';
set local role service_role;
do $$ begin
  assert pg_temp.resolve('b') is null, 'an outdated consent hands out data';
  assert pg_temp.redeem('c') is null, 'an outdated consent exchanges a code';
end $$;

-- 4. Sent again: no second row. A bad entry writes nothing at all.
set local role authenticated;
do $$ begin
  perform public.consent_record(auth.uid(), pg_temp.decision('health', true, 'health-v1', '1 day'));
  perform public.consent_record(auth.uid(), pg_temp.decision('health', true, 'health-v1', '1 day'));
  begin
    perform public.consent_record(auth.uid(), pg_temp.decision('crash_report', true, 'crash-v1', '1 day')
      || pg_temp.decision('everything', true, 'x', '1 day'));
    raise exception 'an unknown purpose was stored';
  exception when check_violation then null;
  end;
end $$;
do $$ begin
  begin
    perform public.consent_record('a1120000-0000-4000-8000-000000000002',
      pg_temp.decision('health', true, 'health-v1', '1 day'));
    raise exception 'a decision went into the record of another account';
  exception when insufficient_privilege then null;
  end;
end $$;
-- Health in the app and health in texts to the AI are two decisions: each opens
-- only itself, and an answer to the older health text opens neither (L2-173).
do $$ begin
  perform public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object(
    'purpose', 'health', 'granted', true, 'textVersion', 'health-v2', 'scopeVersion', 2,
    'scope', '[]'::jsonb, 'decidedAt', now() - interval '2 hours')));
end $$;
reset role;
do $$
declare who uuid := 'a1120000-0000-4000-8000-000000000001';
begin
  assert ai_gateway_private.consent_active(who, 'health'), 'the current health text opens health';
  assert not ai_gateway_private.consent_active(who, 'ai_health'), 'health opened the AI part';
  delete from ai_gateway_private.consent_decisions where user_id = who and text_version = 'health-v2';
  assert not ai_gateway_private.consent_active(who, 'health'), 'the older health text still opens';
end $$;
set local role authenticated;
select public.consent_record(auth.uid(), pg_temp.decision('ai_health', true, 'ai-health-v1', '1 hour'));
reset role;
do $$
declare who uuid := 'a1120000-0000-4000-8000-000000000001';
begin
  assert ai_gateway_private.consent_active(who, 'ai_health'), 'its own consent opens the AI part';
  assert not ai_gateway_private.consent_active(who, 'health'), 'the AI part opened health';
end $$;
-- The AI text: an answer to an older text opens nothing, one to today's does.
set local role authenticated;
select public.consent_record(auth.uid(), pg_temp.decision('ai_transfer', true, 'ai-text-v2', '50 minutes'));
reset role;
do $$
declare who uuid := 'a1120000-0000-4000-8000-000000000001';
begin
  delete from ai_gateway_private.consent_decisions
   where user_id = who and purpose = 'ai_transfer' and text_version <> 'ai-text-v2';
  assert exists (select 1 from ai_gateway_private.consent_decisions
    where user_id = who and purpose = 'ai_transfer' and granted), 'the older answer stays as proof';
  assert not ai_gateway_private.consent_active(who, 'ai_transfer'), 'the older AI text still opens';
end $$;
set local role authenticated;
select public.consent_record(auth.uid(), pg_temp.decision('ai_transfer', true, 'ai-text-v3', '40 minutes'));
reset role;
do $$ begin
  assert ai_gateway_private.consent_active('a1120000-0000-4000-8000-000000000001', 'ai_transfer'),
    'the current AI text opens it';
end $$;
set local role authenticated;
select set_config('request.jwt.claims', '', true);
do $$ begin
  begin
    perform public.consent_record(auth.uid(), pg_temp.decision('health', true, 'health-v1', '1 day'));
    raise exception 'a visitor wrote a decision';
  exception when invalid_authorization_specification then null;
  end;
end $$;
reset role;
update auth.users set is_anonymous = true where id = 'a1120000-0000-4000-8000-000000000002';
select pg_temp.as_user('a1120000-0000-4000-8000-000000000002');
set local role authenticated;
do $$ begin
  begin
    perform public.consent_record(auth.uid(), pg_temp.decision('health', true, 'health-v1', '1 day'));
    raise exception 'a guest wrote a decision';
  exception when invalid_authorization_specification then null;
  end;
end $$;
reset role;
do $$ begin
  assert (select count(*) from ai_gateway_private.consent_decisions where purpose = 'health') = 1;
  assert not exists (select 1 from ai_gateway_private.consent_decisions where purpose = 'crash_report');
end $$;

-- 5. The reservation: no row, no held money without a covering consent.
update ai_gateway_private.policy set enabled = true;
set local role service_role;
do $$
declare
  who uuid := 'a1120000-0000-4000-8000-000000000001';
  sess uuid := 'a1120000-0000-4000-8000-0000000000a1';
  held bigint := (select held_nano_usd from ai_gateway_private.totals);
  answer jsonb;
  c record;
begin
  for c in select * from (values
    ('no record', null, 'ai-text-v3', array['normal']),
    ('older text', array['normal'], 'ai-text-v3', array['normal']),
    ('class not given', array['normal'], 'ai-text-v3', array['normal', 'health']),
    ('no class named', array['normal'], 'ai-text-v3', '{}'),
    ('null class', array['normal'], 'ai-text-v3', array['normal', null]),
    ('null classes', array['normal'], 'ai-text-v3', null),
    ('withdrawn', array['normal'], 'ai-text-v3', array['normal'])
  ) as v(label, scope, version, classes) loop
    if c.scope is not null then
      perform public.ai_gateway_consent_grant(who, sess,
        case c.label when 'older text' then 'ai-text-v2' else 'ai-text-v3' end, c.scope);
    end if;
    if c.label = 'withdrawn' then perform public.ai_gateway_consent_withdraw(who); end if;
    answer := public.ai_gateway_reserve_consented(who, sess, gen_random_uuid(), repeat('a', 64),
      (public.ai_gateway_policy() ->> 'version')::uuid, 'ask', c.version, c.classes);
    assert answer = '{"outcome": "consent_required"}'::jsonb, c.label || ': ' || answer;
  end loop;
  assert not exists (select 1 from ai_gateway_private.requests where user_id = who), 'a row was written';
  assert (select held_nano_usd from ai_gateway_private.totals) = held, 'money was held';
  perform public.ai_gateway_consent_grant(who, sess, 'ai-text-v3', array['normal']);
  answer := public.ai_gateway_reserve_consented(who, sess, gen_random_uuid(), repeat('a', 64),
    (public.ai_gateway_policy() ->> 'version')::uuid, 'ask', 'ai-text-v3', array['normal']);
  assert answer ->> 'outcome' = 'reserved', 'a covering consent must reserve: ' || answer;
end $$;
reset role;

-- 6. The decisions go with the account.
delete from auth.users where id = 'a1120000-0000-4000-8000-000000000001';
do $$ begin
  assert not exists (select 1 from ai_gateway_private.consent_decisions
    where user_id = 'a1120000-0000-4000-8000-000000000001');
end $$;

rollback;
