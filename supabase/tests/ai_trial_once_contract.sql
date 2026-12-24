-- L2-117: the free AI trial is given once per person, also across a removed account.
-- Synthetic fixtures only; run on a disposable LOCAL database. Everything is rolled back.
-- Needs 20261224300000 and 20261224500000 (rows kept at the use: kept() counts those of removed accounts).
\set ON_ERROR_STOP on
\o /dev/null

begin;
update ai_gateway_private.policy set enabled = true, requests_per_minute = 60, concurrent_requests = 4,
  global_concurrent_requests = 64, trial_hours = 24, trial_requests = 20,
  daily_budget_nano_usd = 1000000000000, monthly_budget_nano_usd = 10000000000000;

create function pg_temp.who(p_n integer) returns uuid language sql as $$
  select ('11170000-0000-4000-8000-' || lpad(p_n::text, 12, '0'))::uuid $$;
-- A new account with a session, opened an hour ago.
create function pg_temp.open(p_n integer, p_email text) returns void language sql as $$
  insert into auth.users(id, email, created_at) values (pg_temp.who(p_n), p_email, now() - interval '1 hour');
  insert into auth.sessions(id, user_id) values (pg_temp.who(p_n + 500), pg_temp.who(p_n));
$$;
create function pg_temp.signin(p_n integer, p_provider text, p_subject text) returns void language sql as $$
  insert into auth.identities(provider_id, user_id, provider, identity_data)
    values (p_subject, pg_temp.who(p_n), p_provider, '{}'::jsonb) $$;
create function pg_temp.ask(p_n integer) returns text language plpgsql as $$
-- The ids are made before the role changes: service_role may not run the helpers of this file.
declare answer jsonb; person uuid := pg_temp.who(p_n); sitting uuid := pg_temp.who(p_n + 500);
begin
  set local role service_role;
  answer := public.ai_gateway_reserve(person, sitting, gen_random_uuid(),
    md5(random()::text) || md5(random()::text), (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  reset role;
  return answer ->> 'outcome';
end $$;
create function pg_temp.is(p_got text, p_want text, p_what text) returns void language plpgsql as $$
begin
  if p_got is distinct from p_want then raise exception '%: % instead of %', p_what, p_got, p_want; end if;
end $$;
create function pg_temp.kept() returns bigint language sql as $$
  select count(*) from ai_gateway_private.used_trials where owner_key is null $$;

-- (a) Rights: no API role reads the kept rows or the key, or makes a key; service_role may only ask.
do $$
declare r text;
begin
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    assert not has_table_privilege(r, 'ai_gateway_private.used_trials', 'select,insert,update,delete'), '(a) rows: ' || r;
    assert not has_table_privilege(r, 'ai_gateway_private.trial_key_secret', 'select,insert,update,delete'), '(a) key: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.trial_keys(uuid)', 'execute'), '(a) keys: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.remember_used_trial()', 'execute'), '(a) trigger: ' || r;
  end loop;
  assert not has_function_privilege('anon', 'ai_gateway_private.trial_used_before(uuid, timestamptz)', 'execute'), '(a) anon asks';
  assert not has_function_privilege('authenticated', 'ai_gateway_private.trial_used_before(uuid, timestamptz)', 'execute'), '(a) user asks';
  assert has_function_privilege('service_role', 'ai_gateway_private.trial_used_before(uuid, timestamptz)', 'execute'), '(a) gateway asks';
  -- Only hashes and a time: no address, no account id.
  assert (select array_agg(attname::text order by attnum) from pg_attribute
           where attrelid = 'ai_gateway_private.used_trials'::regclass and attnum > 0 and not attisdropped)
         = array['key_hash', 'gone_at', 'owner_key'], '(a) columns';
  assert (select octet_length(secret) from ai_gateway_private.trial_key_secret) >= 32, '(a) key length';
end $$;

-- (b) Used the trial, removed the account, came back with the same address written another way: no second trial.
do $$
begin
  perform pg_temp.open(1, 'Some.One+lifeos@GMail.com');
  perform pg_temp.is(pg_temp.ask(1), 'reserved', '(b) first account, trial');
  delete from auth.users where id = pg_temp.who(1);
  assert pg_temp.kept() = 1, '(b) one key kept, got ' || pg_temp.kept();
  assert not exists (select 1 from ai_gateway_private.used_trials u
                      where position(convert_to('someone', 'UTF8') in u.key_hash) > 0), '(b) no address in the row';
  perform pg_temp.open(2, 'someone@gmail.com');
  perform pg_temp.is(pg_temp.ask(2), 'entitlement_required', '(b) same person again');
  -- A paid plan is not touched.
  insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, environment, expires_at)
    values (pg_temp.who(2), 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l2117-2', 'Production',
            now() + interval '30 days');
  perform pg_temp.is(pg_temp.ask(2), 'reserved', '(b) buys and uses AI');
  -- Somebody else still gets the trial.
  perform pg_temp.open(3, 'someone.else@gmail.com');
  perform pg_temp.is(pg_temp.ask(3), 'reserved', '(b) another person');
  perform pg_temp.open(4, 'someone@example.test');
  perform pg_temp.is(pg_temp.ask(4), 'reserved', '(b) same name, other domain');
end $$;

-- (c) Apple or Google sign-in: the same subject with a new hidden address is the same person.
do $$
begin
  perform pg_temp.open(11, 'abc123@privaterelay.appleid.com');
  perform pg_temp.signin(11, 'apple', 'apple-subject-11');
  perform pg_temp.signin(11, 'email', pg_temp.who(11)::text);
  perform pg_temp.is(pg_temp.ask(11), 'reserved', '(c) first account, trial');
  delete from auth.users where id = pg_temp.who(11);
  assert pg_temp.kept() = 3, '(c) address and Apple, not the address sign-in: ' || pg_temp.kept();
  perform pg_temp.open(12, 'xyz789@privaterelay.appleid.com');
  perform pg_temp.signin(12, 'apple', 'apple-subject-11');
  perform pg_temp.is(pg_temp.ask(12), 'entitlement_required', '(c) same Apple sign-in');
  perform pg_temp.open(13, 'other@example.test');
  perform pg_temp.signin(13, 'google', 'apple-subject-11');
  perform pg_temp.is(pg_temp.ask(13), 'reserved', '(c) the provider is part of the key');
end $$;

-- (d) An account that never used its trial, or only had requests that were put back, leaves nothing.
do $$
declare req uuid; answer jsonb; person uuid := pg_temp.who(22); sitting uuid := pg_temp.who(522);
begin
  perform pg_temp.open(21, 'never@example.test');
  perform pg_temp.open(22, 'putback@example.test');
  req := gen_random_uuid();
  set local role service_role;
  answer := public.ai_gateway_reserve(person, sitting, req, repeat('d', 64),
    (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  assert public.ai_gateway_release(person, req, (answer ->> 'lease')::uuid), '(d) put back';
  reset role;
  delete from auth.users where id in (pg_temp.who(21), pg_temp.who(22));
  assert pg_temp.kept() = 3, '(d) nothing new kept: ' || pg_temp.kept();
  perform pg_temp.open(23, 'never@example.test');
  perform pg_temp.is(pg_temp.ask(23), 'reserved', '(d) comes back, gets the trial');
  -- A guest account leaves nothing either, also with an outside sign-in.
  insert into auth.users(id, email, is_anonymous, created_at) values (pg_temp.who(24), 'guest@example.test', true, now());
  perform pg_temp.signin(24, 'google', 'google-subject-24');
  insert into ai_gateway_private.requests(user_id, session_id, request_id, digest, policy_version, task,
      billing_snapshot, reserved_nano_usd, plan)
    select pg_temp.who(24), gen_random_uuid(), gen_random_uuid(), repeat('e', 64), p.version, 'ask', '{}'::jsonb, 1000, 'trial'
      from ai_gateway_private.policy p;
  delete from auth.users where id = pg_temp.who(24);
  assert pg_temp.kept() = 3, '(d) guest';
  -- Rows from before the plan column count inside the trial time of the account, not after it.
  perform pg_temp.open(25, 'older-inside@example.test');
  perform pg_temp.open(26, 'older-after@example.test');
  insert into ai_gateway_private.requests(user_id, session_id, request_id, digest, policy_version, task,
      billing_snapshot, reserved_nano_usd, created_at, plan)
    select pg_temp.who(v.n), gen_random_uuid(), gen_random_uuid(), repeat('f', 64), p.version, 'ask', '{}'::jsonb, 1000,
           now() - interval '1 hour' + v.later, null
      from ai_gateway_private.policy p,
           (values (25, interval '23 hours'), (26, interval '25 hours')) v(n, later);
  delete from auth.users where id = pg_temp.who(26);
  assert pg_temp.kept() = 3, '(d) old row after the trial time';
  delete from auth.users where id = pg_temp.who(25);
  assert pg_temp.kept() = 4, '(d) old row inside the trial time';
  delete from ai_gateway_private.used_trials
   where key_hash = any(array(select pg_catalog.sha256(k.secret || convert_to('address:older-inside@example.test', 'UTF8'))
                                from ai_gateway_private.trial_key_secret k));
  assert pg_temp.kept() = 3, '(d) the key is the keyed hash of the address';
end $$;
delete from ai_gateway_private.requests; delete from ai_gateway_private.spend_days;
update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0;

-- (e) Twelve months: a row older than its period blocks nothing, and the hourly job removes it then, not before.
do $$
declare got jsonb;
begin
  update ai_gateway_private.used_trials set gone_at = now() - interval '12 months' + interval '10 minutes' where owner_key is null;
  perform pg_temp.is(pg_temp.ask(2), 'reserved', '(e) paid account is untouched');
  perform pg_temp.open(31, 'some.one@googlemail.com');
  perform pg_temp.is(pg_temp.ask(31), 'entitlement_required', '(e) ten minutes before its day');
  assert (select o.overdue from public.server_records_overdue(interval '0') o where o.kind = 'used_trials') = 0, '(e) not yet due';
  got := public.purge_expired_server_records(5000);
  assert (got ->> 'used_trials')::int = 0, '(e) nothing taken before its day: ' || got::text;
  update ai_gateway_private.used_trials set gone_at = now() - interval '12 months' - interval '10 minutes' where owner_key is null;
  assert (select o.overdue from public.server_records_overdue(interval '0') o where o.kind = 'used_trials') = 3, '(e) due';
  perform pg_temp.open(32, 'someone+again@gmail.com');
  perform pg_temp.is(pg_temp.ask(32), 'reserved', '(e) after its day, a trial again');
  -- The row of the address used again went to that account with a new time; the other two go.
  got := public.purge_expired_server_records(5000);
  assert (got ->> 'used_trials')::int = 2, '(e) taken on its day: ' || got::text;
  assert pg_temp.kept() = 0, '(e) gone';
  assert (select count(*) from ai_gateway_private.used_trials
           where owner_key = ai_gateway_private.trial_owner(pg_temp.who(32)) and gone_at > now() - interval '1 minute') = 1,
         '(e) the address used again counts from its new use';
end $$;
delete from ai_gateway_private.requests; delete from ai_gateway_private.spend_days;
update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0;

-- (f) The removal of an account never fails here, also when keeping the row fails.
do $$
begin
  perform pg_temp.open(41, 'cannot-keep@example.test');
  perform pg_temp.is(pg_temp.ask(41), 'reserved', '(f) trial');
  alter table ai_gateway_private.used_trials add constraint refuse_all check (false) not valid;
  delete from auth.users where id = pg_temp.who(41);
  assert not exists (select 1 from auth.users where id = pg_temp.who(41)), '(f) account gone';
  alter table ai_gateway_private.used_trials drop constraint refuse_all;
  assert pg_temp.kept() = 0, '(f) nothing kept';
  -- Without the key nothing is kept either, and the account goes.
  perform pg_temp.open(42, 'nokey@example.test');
  perform pg_temp.is(pg_temp.ask(42), 'reserved', '(f) trial without key');
  delete from ai_gateway_private.trial_key_secret;
  delete from auth.users where id = pg_temp.who(42);
  assert not exists (select 1 from auth.users where id = pg_temp.who(42)), '(f) account gone without key';
  assert pg_temp.kept() = 0, '(f) nothing kept without key';
end $$;

-- (g) The address form: one key per mailbox, others stay apart.
do $$
begin
  assert ai_gateway_private.trial_address(' A.B+x@GoogleMail.com ') = 'ab@gmail.com', '(g) gmail';
  assert ai_gateway_private.trial_address('A.B+x@example.test') = 'a.b@example.test', '(g) dots stay elsewhere';
  assert ai_gateway_private.trial_address('a.b@example.test') <> ai_gateway_private.trial_address('ab@example.test'), '(g) apart';
end $$;
rollback;
