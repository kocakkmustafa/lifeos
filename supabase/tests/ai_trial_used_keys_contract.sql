-- L2-117: the keys of a used trial are kept from its first use, also against living accounts,
-- and an address change carries them along. Synthetic fixtures only; run on a disposable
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

-- (d) A removal: put back only leaves nothing; a used trial leaves rows without an owner.
do $$
declare req uuid; answer jsonb; person uuid := pg_temp.who(21); sitting uuid := pg_temp.who(521);
begin
  perform pg_temp.open(21, 'putback@example.test');
  req := gen_random_uuid();
  set local role service_role;
  answer := public.ai_gateway_reserve(person, sitting, req, repeat('d', 64),
    (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  assert public.ai_gateway_release(person, req, (answer ->> 'lease')::uuid), '(d) put back';
  reset role;
  assert pg_temp.owned(21) = 1, '(d) kept at the admission';
  delete from auth.users where id = pg_temp.who(21);
  assert not exists (select 1 from ai_gateway_private.used_trials u
                      where u.key_hash = any(array(select pg_catalog.sha256(k.secret || convert_to('address:putback@example.test', 'UTF8'))
                                                     from ai_gateway_private.trial_key_secret k))), '(d) nothing left';
  perform pg_temp.open(22, 'putback@example.test');
  perform pg_temp.is(pg_temp.ask(22), 'reserved', '(d) comes back, gets the trial');
  -- A guest keeps nothing at the admission either.
  insert into auth.users(id, email, is_anonymous, created_at) values (pg_temp.who(23), 'guest@example.test', true, now());
  insert into ai_gateway_private.requests(user_id, session_id, request_id, digest, policy_version, task,
      billing_snapshot, reserved_nano_usd, plan)
    select pg_temp.who(23), gen_random_uuid(), gen_random_uuid(), repeat('e', 64), p.version, 'ask', '{}'::jsonb, 1000, 'trial'
      from ai_gateway_private.policy p;
  assert pg_temp.owned(23) = 0, '(d) guest';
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
    assert not has_table_privilege(r, 'ai_gateway_private.used_trials', 'select,insert,update,delete'), '(a) rows: ' || r;
  end loop;
  assert (select array_agg(attname::text order by attnum) from pg_attribute
           where attrelid = 'ai_gateway_private.used_trials'::regclass and attnum > 0 and not attisdropped)
         = array['key_hash', 'gone_at', 'owner_key'], '(a) columns';
  assert not exists (select 1 from ai_gateway_private.used_trials u, auth.users x
                      where u.owner_key = uuid_send(x.id) or position(uuid_send(x.id) in u.owner_key) > 0), '(a) no account id';
end $$;
rollback;
