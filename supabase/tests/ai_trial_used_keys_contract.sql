-- L2-117: the keys of a used trial are kept from its first use, compared with living accounts
-- too, and an address change carries them along. Synthetic fixtures only; run on a disposable
-- LOCAL database. Everything is rolled back. Needs 20261224500000.
\set ON_ERROR_STOP on
\o /dev/null

begin;
update ai_gateway_private.policy set enabled = true, requests_per_minute = 60, concurrent_requests = 4,
  global_concurrent_requests = 64, trial_hours = 24, trial_requests = 20,
  daily_budget_nano_usd = 1000000000000, monthly_budget_nano_usd = 10000000000000;

create function pg_temp.who(p_n integer) returns uuid language sql as $$
  select ('11171000-0000-4000-8000-' || lpad(p_n::text, 12, '0'))::uuid $$;
create function pg_temp.open(p_n integer, p_email text) returns void language sql as $$
  insert into auth.users(id, email, created_at) values (pg_temp.who(p_n), p_email, now() - interval '1 hour');
  insert into auth.sessions(id, user_id) values (pg_temp.who(p_n + 500), pg_temp.who(p_n));
$$;
create function pg_temp.pay(p_n integer) returns void language sql as $$
  insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, environment, expires_at)
    values (pg_temp.who(p_n), 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l2117k-' || p_n, 'Production',
            now() + interval '30 days') $$;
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
create function pg_temp.owned(p_n integer) returns bigint language sql as $$
  select count(*) from ai_gateway_private.used_trials u
   where u.owner_key = ai_gateway_private.trial_owner(pg_temp.who(p_n)) $$;

create function pg_temp.reserve(p_n integer) returns jsonb language plpgsql as $$
declare answer jsonb; person uuid := pg_temp.who(p_n); sitting uuid := pg_temp.who(p_n + 500);
        req uuid := gen_random_uuid();
begin
  set local role service_role;
  answer := public.ai_gateway_reserve(person, sitting, req,
    md5(random()::text) || md5(random()::text), (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  reset role;
  return answer || jsonb_build_object('request_id', req);
end $$;
create function pg_temp.put_back(p_n integer, p_answer jsonb) returns boolean language plpgsql as $$
declare done boolean; person uuid := pg_temp.who(p_n);
        req uuid := (p_answer ->> 'request_id')::uuid; lease uuid := (p_answer ->> 'lease')::uuid;
begin
  set local role service_role;
  done := public.ai_gateway_release(person, req, lease);
  reset role;
  return done;
end $$;

-- (b) Several living accounts of one mailbox: only the first gets the trial, and keeps it.
do $$
begin
  perform pg_temp.open(1, 'Some.Body+one@gmail.com');
  perform pg_temp.is(pg_temp.ask(1), 'reserved', '(b) first account, trial');
  perform pg_temp.open(2, 'somebody+two@gmail.com');
  perform pg_temp.is(pg_temp.ask(2), 'entitlement_required', '(b) second living account, tag');
  perform pg_temp.open(3, 'so.me.bo.dy@googlemail.com');
  perform pg_temp.is(pg_temp.ask(3), 'entitlement_required', '(b) third living account, dots');
  perform pg_temp.open(4, 'somebody+four@example.test');
  perform pg_temp.open(5, 'somebody+five@example.test');
  perform pg_temp.is(pg_temp.ask(4), 'reserved', '(b) other mailbox, trial');
  perform pg_temp.is(pg_temp.ask(5), 'entitlement_required', '(b) other mailbox, second account');
  perform pg_temp.is(pg_temp.ask(1), 'reserved', '(b) the first keeps its own trial');
  perform pg_temp.is(pg_temp.ask(4), 'reserved', '(b) and so does the other');
  perform pg_temp.open(6, 'some.body@example.test');
  perform pg_temp.is(pg_temp.ask(6), 'reserved', '(b) dots count outside gmail');
  -- Buying is not touched.
  perform pg_temp.pay(2);
  perform pg_temp.is(pg_temp.ask(2), 'reserved', '(b) the second account buys and uses AI');
  assert pg_temp.owned(2) = 0, '(b) a paid request keeps no key';
end $$;

-- (c) An address change carries the keys along, also into the removal.
do $$
begin
  perform pg_temp.open(11, 'first@example.test');
  perform pg_temp.is(pg_temp.ask(11), 'reserved', '(c) trial');
  update auth.users set email = 'second@example.test' where id = pg_temp.who(11);
  assert (select count(distinct u.gone_at) from ai_gateway_private.used_trials u
           where u.owner_key = ai_gateway_private.trial_owner(pg_temp.who(11))) = 1,
         '(c) the new address counts from the last trial request, not from the change';
  perform pg_temp.is(pg_temp.ask(11), 'reserved', '(c) an honest change keeps the trial');
  assert pg_temp.owned(11) = 2, '(c) old and new address kept: ' || pg_temp.owned(11);
  perform pg_temp.open(12, 'second+x@example.test');
  perform pg_temp.is(pg_temp.ask(12), 'entitlement_required', '(c) the new address while it lives');
  perform pg_temp.open(13, 'FIRST@example.test');
  perform pg_temp.is(pg_temp.ask(13), 'entitlement_required', '(c) the old address while it lives');
  delete from auth.users where id = pg_temp.who(11);
  assert pg_temp.owned(11) = 0, '(c) no owner after the removal';
  perform pg_temp.open(14, 'first+back@example.test');
  perform pg_temp.is(pg_temp.ask(14), 'entitlement_required', '(c) old address after the removal');
  perform pg_temp.open(15, 'second@example.test');
  perform pg_temp.is(pg_temp.ask(15), 'entitlement_required', '(c) new address after the removal');
  -- A paid account that moves to such an address keeps what it bought, and takes no row.
  perform pg_temp.open(16, 'paid-elsewhere@example.test');
  perform pg_temp.pay(16);
  update auth.users set email = 'somebody@gmail.com' where id = pg_temp.who(16);
  perform pg_temp.is(pg_temp.ask(16), 'reserved', '(c) paid right after the change');
  assert pg_temp.owned(16) = 0, '(c) the paid account owns nothing';
  assert pg_temp.owned(1) = 1, '(c) the row of the living first account stays its own';
  perform pg_temp.is(pg_temp.ask(1), 'reserved', '(c) and its trial stays');
end $$;

-- (d) Putting back: the account's rows go at once; a removal after it leaves nothing either.
do $$
declare answer jsonb;
begin
  perform pg_temp.open(21, 'putback@example.test');
  answer := pg_temp.reserve(21);
  perform pg_temp.is(answer ->> 'outcome', 'reserved', '(d) trial');
  assert pg_temp.owned(21) = 1, '(d) kept at the admission';
  assert pg_temp.put_back(21, answer), '(d) put back';
  assert pg_temp.owned(21) = 0, '(d) nothing used, nothing kept: ' || pg_temp.owned(21);
  delete from auth.users where id = pg_temp.who(21);
  assert not exists (select 1 from ai_gateway_private.used_trials u
                      where u.key_hash = any(array(select pg_catalog.sha256(k.secret || convert_to('address:putback@example.test', 'UTF8'))
                                                     from ai_gateway_private.trial_key_secret k))), '(d) nothing left';
  perform pg_temp.open(22, 'putback@example.test');
  perform pg_temp.is(pg_temp.ask(22), 'reserved', '(d) comes back, gets the trial');
  -- Two requests, one put back: the other one still holds the keys.
  perform pg_temp.open(24, 'twice@example.test');
  answer := pg_temp.reserve(24);
  perform pg_temp.is(pg_temp.ask(24), 'reserved', '(d) second request');
  assert pg_temp.put_back(24, answer), '(d) one put back';
  assert pg_temp.owned(24) = 1, '(d) the other request keeps the keys';
  -- A guest keeps nothing at the admission either.
  insert into auth.users(id, email, is_anonymous, created_at) values (pg_temp.who(23), 'guest@example.test', true, now());
  insert into ai_gateway_private.requests(user_id, session_id, request_id, digest, policy_version, task,
      billing_snapshot, reserved_nano_usd, plan)
    select pg_temp.who(23), gen_random_uuid(), gen_random_uuid(), repeat('e', 64), p.version, 'ask', '{}'::jsonb, 1000, 'trial'
      from ai_gateway_private.policy p;
  assert pg_temp.owned(23) = 0, '(d) guest';
end $$;

-- (g) An honest address change onto a key another living account holds: both keep their
--     trial, and the row stays with the one who holds it.
do $$
begin
  perform pg_temp.open(51, 'mover@example.test');
  perform pg_temp.open(52, 'holder@example.test');
  perform pg_temp.is(pg_temp.ask(51), 'reserved', '(g) mover, trial');
  perform pg_temp.is(pg_temp.ask(52), 'reserved', '(g) holder, trial');
  update auth.users set email = 'holder+mover@example.test' where id = pg_temp.who(51);
  perform pg_temp.is(pg_temp.ask(51), 'reserved', '(g) the mover keeps its running trial');
  perform pg_temp.is(pg_temp.ask(52), 'reserved', '(g) the holder keeps its trial');
  assert pg_temp.owned(52) = 1, '(g) the row stays with the holder: ' || pg_temp.owned(52);
  assert pg_temp.owned(51) = 1, '(g) the mover holds only its own: ' || pg_temp.owned(51);
  -- A new account at either address still gets no trial.
  perform pg_temp.open(53, 'holder+new@example.test');
  perform pg_temp.is(pg_temp.ask(53), 'entitlement_required', '(g) a new account at that mailbox');
end $$;

-- (h) An address change onto the key of a removed account: the trial runs on, the row keeps
--     no owner, and putting every request back drops neither it nor the trial.
do $$
declare answer jsonb;
begin
  perform pg_temp.open(61, 'before-move@example.test');
  answer := pg_temp.reserve(61);
  perform pg_temp.is(answer ->> 'outcome', 'reserved', '(h) trial');
  update auth.users set email = 'first@example.test' where id = pg_temp.who(61);
  perform pg_temp.is(pg_temp.ask(61), 'reserved', '(h) the running trial stays');
  assert pg_temp.owned(61) = 1, '(h) the ownerless row is not taken: ' || pg_temp.owned(61);
  -- As the closing of open requests puts them back.
  update ai_gateway_private.requests
     set state = 'released', cost_nano_usd = 0, settled_at = clock_timestamp(), closed_at = clock_timestamp()
   where user_id = pg_temp.who(61) and state <> 'released';
  assert pg_temp.owned(61) = 1, '(h) all put back, its own row stays while its keys meet another';
  perform pg_temp.is(pg_temp.ask(61), 'reserved', '(h) the trial is still there after putting back');
  perform pg_temp.open(62, 'first+later@example.test');
  perform pg_temp.is(pg_temp.ask(62), 'entitlement_required', '(h) the removed account is still remembered');
end $$;

-- (i) A name that begins with "+" is kept whole.
do $$
begin
  assert ai_gateway_private.trial_address('+one@example.test') = '+one@example.test', '(i) whole name';
  assert ai_gateway_private.trial_address('+one@example.test') <> ai_gateway_private.trial_address('+two@example.test'), '(i) apart';
  assert ai_gateway_private.trial_address('One+two@example.test') = 'one@example.test', '(i) tag still cut';
end $$;

-- (e) Twelve months from the last trial request of a living account, then a trial again.
do $$
begin
  update ai_gateway_private.used_trials set gone_at = now() - interval '12 months' - interval '10 minutes'
   where owner_key = ai_gateway_private.trial_owner(pg_temp.who(4));
  perform pg_temp.open(31, 'somebody+again@example.test');
  perform pg_temp.is(pg_temp.ask(31), 'reserved', '(e) after its period');
  assert pg_temp.owned(31) = 1 and pg_temp.owned(4) = 0, '(e) the old row goes to the new account';
end $$;

-- (f) Keeping never stops an admission or an address change.
do $$
begin
  alter table ai_gateway_private.used_trials add constraint refuse_all check (false) not valid;
  perform pg_temp.open(41, 'cannot-keep@example.test');
  perform pg_temp.is(pg_temp.ask(41), 'reserved', '(f) admitted');
  perform pg_temp.is(pg_temp.ask(1), 'reserved', '(f) admitted with a row of its own');
  update auth.users set email = 'moved@example.test' where id = pg_temp.who(1);
  assert (select email from auth.users where id = pg_temp.who(1)) = 'moved@example.test', '(f) address changed';
  alter table ai_gateway_private.used_trials drop constraint refuse_all;
end $$;

-- (a) Rights: the new helpers are callable by no API role; the row holds a hash, a time and an owner hash.
do $$
declare r text;
begin
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    assert not has_function_privilege(r, 'ai_gateway_private.trial_owner(uuid)', 'execute'), '(a) owner: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.keep_trial_keys(uuid, boolean, timestamptz)', 'execute'), '(a) keep: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.keep_trial_on_use()', 'execute'), '(a) use: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.keep_trial_on_address()', 'execute'), '(a) address: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.drop_trial_on_release()', 'execute'), '(a) put back: ' || r;
    assert not has_table_privilege(r, 'ai_gateway_private.used_trials', 'select,insert,update,delete'), '(a) rows: ' || r;
  end loop;
  assert (select array_agg(attname::text order by attnum) from pg_attribute
           where attrelid = 'ai_gateway_private.used_trials'::regclass and attnum > 0 and not attisdropped)
         = array['key_hash', 'gone_at', 'owner_key'], '(a) columns';
  assert not exists (select 1 from ai_gateway_private.used_trials u, auth.users x
                      where u.owner_key = uuid_send(x.id) or position(uuid_send(x.id) in u.owner_key) > 0), '(a) no account id';
end $$;
rollback;
