-- L2-115: an account whose own place is held is told how long to wait: a few seconds
-- while a call can still be running, else until its oldest open request closes.
-- Synthetic fixtures only; run on a disposable LOCAL database. Everything is rolled back.
-- Needs 20261224310000.
\set ON_ERROR_STOP on
\o /dev/null

begin;
insert into auth.users(id, email, created_at)
  select ('11500000-0000-4000-8000-00000000000' || n)::uuid, 'l2115-' || n || '@example.test', now() - interval '1 hour'
    from generate_series(1, 3) n;
insert into auth.sessions(id, user_id)
  select ('11500000-0000-4000-8000-0000000000a' || n)::uuid, ('11500000-0000-4000-8000-00000000000' || n)::uuid
    from generate_series(1, 3) n;
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, environment, expires_at)
  select ('11500000-0000-4000-8000-00000000000' || n)::uuid, 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active',
         'l2115-' || n, 'Production', now() + interval '30 days' from generate_series(1, 3) n;
update ai_gateway_private.policy set enabled = true, requests_per_minute = 60, concurrent_requests = 1,
  global_concurrent_requests = 64, daily_budget_nano_usd = 1000000000000, monthly_budget_nano_usd = 10000000000000;

create function pg_temp.ask(p_n integer) returns jsonb language plpgsql as $$
declare answer jsonb;
begin
  set local role service_role;
  answer := public.ai_gateway_reserve(('11500000-0000-4000-8000-00000000000' || p_n)::uuid,
    ('11500000-0000-4000-8000-0000000000a' || p_n)::uuid, gen_random_uuid(),
    md5(random()::text) || md5(random()::text), (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  reset role;
  return answer;
end $$;
create function pg_temp.age(p_n integer, p_age interval) returns void language sql as $$
  update ai_gateway_private.requests set created_at = clock_timestamp() - p_age
   where user_id = ('11500000-0000-4000-8000-00000000000' || p_n)::uuid $$;

-- (a) The own place: three seconds while the call can run, then the time until it closes.
do $$
declare a jsonb; wait integer;
begin
  assert pg_temp.ask(1) ->> 'outcome' = 'reserved', '(a) first';
  a := pg_temp.ask(1);
  assert a ->> 'outcome' = 'concurrent_limit' and (a ->> 'retry_after')::int = 3, '(a) running: ' || a::text;
  perform pg_temp.age(1, interval '29 seconds');
  assert (pg_temp.ask(1) ->> 'retry_after')::int = 3, '(a) still young';
  perform pg_temp.age(1, interval '31 seconds');
  wait := (pg_temp.ask(1) ->> 'retry_after')::int;
  assert wait between 567 and 570, '(a) after a dead call, until it closes: ' || wait;
  perform pg_temp.age(1, interval '5 minutes');
  wait := (pg_temp.ask(1) ->> 'retry_after')::int;
  assert wait between 299 and 300, '(a) five minutes later: ' || wait;
  perform pg_temp.age(1, interval '9 minutes 59 seconds');
  assert (pg_temp.ask(1) ->> 'retry_after')::int = 3, '(a) never below three seconds';
  perform pg_temp.age(1, interval '10 minutes 1 second');
  assert pg_temp.ask(1) ->> 'outcome' = 'reserved', '(a) closed: a new request goes';
end $$;

-- (b) Two places: a young open row keeps the short wait even next to an old one; with
-- both dead the wait follows the oldest.
do $$
declare a jsonb;
begin
  update ai_gateway_private.policy set concurrent_requests = 2;
  assert pg_temp.ask(2) ->> 'outcome' = 'reserved', '(b) first';
  perform pg_temp.age(2, interval '4 minutes');
  assert pg_temp.ask(2) ->> 'outcome' = 'reserved', '(b) second';
  a := pg_temp.ask(2);
  assert a ->> 'outcome' = 'concurrent_limit' and (a ->> 'retry_after')::int = 3, '(b) one runs: ' || a::text;
  -- Both dead, four and two minutes old: the wait ends when the OLDER one closes.
  update ai_gateway_private.requests set created_at = clock_timestamp() - interval '2 minutes'
   where user_id = '11500000-0000-4000-8000-000000000002' and created_at > clock_timestamp() - interval '1 minute';
  a := pg_temp.ask(2);
  assert a ->> 'outcome' = 'concurrent_limit' and (a ->> 'retry_after')::int between 357 and 360,
    '(b) both dead, the oldest closes first: ' || a::text;
  update ai_gateway_private.policy set concurrent_requests = 1;
end $$;

-- (c) The full limit of all accounts keeps the bare answer.
do $$
declare a jsonb;
begin
  update ai_gateway_private.policy set global_concurrent_requests = 1;
  delete from ai_gateway_private.requests; delete from ai_gateway_private.spend_days;
  update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0;
  assert pg_temp.ask(2) ->> 'outcome' = 'reserved', '(c) another account holds the only place';
  a := pg_temp.ask(3);
  assert a ->> 'outcome' = 'concurrent_limit' and not (a ? 'retry_after'), '(c) global: ' || a::text;
end $$;
rollback;
