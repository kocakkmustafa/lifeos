-- L2-114: a request without an answer is charged at most once, closes by itself
-- and never locks an account for longer than the closing time. Synthetic fixtures
-- only; run on a disposable LOCAL database. Everything is rolled back.
-- Needs 20261223120000.
\set ON_ERROR_STOP on
\o /dev/null

begin;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
alter default privileges for role postgres grant execute on functions to public;
insert into auth.users(id, email, created_at)
  select ('11400000-0000-4000-8000-00000000000' || n)::uuid, 'l2114-' || n || '@example.test', now() - interval '1 hour' from generate_series(1, 6) n;
insert into auth.sessions(id, user_id)
  select ('11400000-0000-4000-8000-0000000000a' || n)::uuid, ('11400000-0000-4000-8000-00000000000' || n)::uuid from generate_series(1, 6) n;
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, environment, expires_at)
  select ('11400000-0000-4000-8000-00000000000' || n)::uuid, 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active',
         'l2114-' || n, 'Production', now() + interval '30 days' from generate_series(1, 6) n;
update ai_gateway_private.policy set enabled = true, requests_per_minute = 60, concurrent_requests = 1,
  global_concurrent_requests = 64, daily_budget_nano_usd = 1000000000000, monthly_budget_nano_usd = 10000000000000;

create function pg_temp.who(p_n integer) returns uuid language sql as $$
  select ('11400000-0000-4000-8000-00000000000' || p_n)::uuid $$;
create function pg_temp.ask(p_n integer, p_text text, p_request uuid default gen_random_uuid()) returns text language plpgsql as $$
declare answer jsonb;
begin
  set local role service_role;
  answer := public.ai_gateway_reserve(pg_temp.who(p_n), ('11400000-0000-4000-8000-0000000000a' || p_n)::uuid,
    p_request, repeat(p_text, 64), (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  reset role;
  if answer ->> 'outcome' = 'reserved' then
    perform set_config('t.lease', answer ->> 'lease', true), set_config('t.request', p_request::text, true);
  end if;
  return answer ->> 'outcome';
end $$;
create function pg_temp.is(p_got text, p_want text, p_what text) returns void language plpgsql as $$
begin
  if p_got is distinct from p_want then raise exception '%: % instead of %', p_what, p_got, p_want; end if;
end $$;
-- The books: what is held, what is spent, and the day equals the rows.
create function pg_temp.money(p_held bigint, p_spent bigint, p_what text) returns void language plpgsql as $$
declare t record;
begin
  select held_nano_usd as held, spent_nano_usd as spent into t from ai_gateway_private.totals;
  if t.held <> p_held or t.spent <> p_spent then
    raise exception '%: held % spent %, wanted % and %', p_what, t.held, t.spent, p_held, p_spent;
  end if;
  if (select coalesce(sum(coalesce(cost_nano_usd, reserved_nano_usd)), 0) from ai_gateway_private.requests)
     <> (select coalesce(sum(used_nano_usd), 0) from ai_gateway_private.spend_days) then
    raise exception '%: the day differs from the rows', p_what;
  end if;
end $$;
create function pg_temp.older(p_request uuid, p_age interval) returns void language sql as $$
  update ai_gateway_private.requests set created_at = clock_timestamp() - p_age where request_id = p_request $$;
create function pg_temp.receipt(p_name text, p_input integer) returns jsonb language sql as $$
  select jsonb_build_object('providerRequestId', 'req_' || p_name, 'messageId', 'msg_' || p_name, 'model', p.model,
    'inputTokens', p_input, 'outputTokens', 1, 'responseSha256', repeat('0', 64), 'stopReason', 'end_turn')
    from ai_gateway_private.policy p $$;

-- (a) The function died before the paid call. The hold is back after ten minutes, not after nine; nothing is charged,
--     nothing is counted, the id stays used up and late steps of the dead call do nothing.
do $$
declare req uuid; lea uuid; full_hold bigint;
begin
  perform pg_temp.is(pg_temp.ask(1, 'a'), 'reserved', '(a) first');
  req := current_setting('t.request')::uuid; lea := current_setting('t.lease')::uuid;
  select held_nano_usd into full_hold from ai_gateway_private.totals;
  perform pg_temp.is(pg_temp.ask(1, 'a', req), 'pending', '(a) repeat while it runs');
  perform pg_temp.older(req, interval '9 minutes 50 seconds');
  perform pg_temp.is(pg_temp.ask(1, 'b'), 'concurrent_limit', '(a) still open at nine');
  perform pg_temp.money(full_hold, 0, '(a) held');
  perform pg_temp.older(req, interval '10 minutes');
  perform pg_temp.is(pg_temp.ask(1, 'a', req), 'released', '(a) repeat after ten');
  perform pg_temp.money(0, 0, '(a) hold is back');
  assert (select closed_at is not null and settled_at is not null from ai_gateway_private.requests where request_id = req), '(a) time stamps';
  set local role service_role;
  assert not public.ai_gateway_estimate_reservation(pg_temp.who(1), req, lea, 10), '(a) a late count starts nothing';
  assert not public.ai_gateway_settle_usage(pg_temp.who(1), req, lea, '{"inputTokens":1,"outputTokens":1}'), '(a) no late cost';
  reset role;
  perform pg_temp.is(pg_temp.ask(1, 'a'), 'reserved', '(a) the same text again, asked by the person');
  perform pg_temp.money(full_hold, 0, '(a) one hold');
end $$;
delete from ai_gateway_private.requests; delete from ai_gateway_private.spend_days;
update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0;

-- (b) The function died after the count: the provider may have been paid. Charged once, whatever comes later.
do $$
declare req uuid; lea uuid; estimate bigint; actual bigint; again uuid;
begin
  perform pg_temp.is(pg_temp.ask(2, 'a'), 'reserved', '(b) first');
  req := current_setting('t.request')::uuid; lea := current_setting('t.lease')::uuid;
  set local role service_role;
  assert public.ai_gateway_estimate_reservation(pg_temp.who(2), req, lea, 10), '(b) count';
  reset role;
  select reserved_nano_usd into estimate from ai_gateway_private.requests where request_id = req;
  perform pg_temp.older(req, interval '11 minutes');
  assert ai_gateway_private.close_open_requests() = 1, '(b) closed by the job';
  assert ai_gateway_private.close_open_requests() = 0, '(b) once';
  perform pg_temp.money(0, estimate, '(b) charged once, nothing held');
  perform pg_temp.is(pg_temp.ask(2, 'a', req), 'uncertain', '(b) repeat with the same id');
  perform pg_temp.money(0, estimate, '(b) the repeat costs nothing');
  -- The person goes on, also with the same text.
  perform pg_temp.is(pg_temp.ask(2, 'a'), 'reserved', '(b) not locked out');
  again := current_setting('t.request')::uuid;
  set local role service_role;
  assert public.ai_gateway_release(pg_temp.who(2), again, current_setting('t.lease')::uuid), '(b) put back';
  -- The late answer: a settlement is refused, a receipt never adds a second charge.
  assert not public.ai_gateway_settle_usage(pg_temp.who(2), req, lea, '{"inputTokens":10,"outputTokens":1}'), '(b) late settlement';
  assert public.ai_gateway_mark_uncertain(pg_temp.who(2), req, lea), '(b) late mark is answered';
  assert public.ai_gateway_reconcile(pg_temp.who(2), req, lea, pg_temp.receipt('lateanswer1', 10)), '(b) late receipt';
  assert public.ai_gateway_reconcile(pg_temp.who(2), req, lea, pg_temp.receipt('lateanswer1', 10)), '(b) the same receipt again';
  reset role;
  perform pg_temp.money(0, estimate, '(b) still charged once');
  assert ai_gateway_private.close_open_requests() = 0, '(b) nothing left to close';
end $$;
-- The late receipt says more than the estimate: the charge is the real cost, not both.
do $$
declare req uuid; lea uuid; before bigint; actual bigint;
begin
  select spent_nano_usd into before from ai_gateway_private.totals;
  perform pg_temp.is(pg_temp.ask(3, 'c'), 'reserved', '(b) third');
  req := current_setting('t.request')::uuid; lea := current_setting('t.lease')::uuid;
  set local role service_role;
  assert public.ai_gateway_estimate_reservation(pg_temp.who(3), req, lea, 1), '(b) low count';
  reset role;
  perform pg_temp.older(req, interval '1 day');
  assert ai_gateway_private.close_open_requests() = 1, '(b) third closed';
  set local role service_role;
  assert public.ai_gateway_reconcile(pg_temp.who(3), req, lea, pg_temp.receipt('lateanswer2', 90000)), '(b) dear receipt';
  reset role;
  select actual_cost_nano_usd into actual from ai_gateway_private.requests where request_id = req;
  assert actual > (select reserved_nano_usd from ai_gateway_private.requests where request_id = req), '(b) dearer than held';
  perform pg_temp.money(0, before + actual, '(b) the real cost once');
end $$;
delete from ai_gateway_private.requests; delete from ai_gateway_private.spend_days;
update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0, admission_stopped = false;

-- (c) An open review stops its account for ten minutes and not longer, even if nothing ever runs in between.
do $$
declare req uuid; estimate bigint;
begin
  perform pg_temp.is(pg_temp.ask(4, 'a'), 'reserved', '(c) first');
  req := current_setting('t.request')::uuid;
  set local role service_role;
  assert public.ai_gateway_mark_uncertain(pg_temp.who(4), req, current_setting('t.lease')::uuid), '(c) uncertain';
  reset role;
  select cost_nano_usd into estimate from ai_gateway_private.requests where request_id = req;
  assert public.ai_gateway_review_status(pg_temp.who(4)), '(c) open';
  perform pg_temp.is(pg_temp.ask(4, 'b'), 'review_required', '(c) stopped');
  perform pg_temp.is(pg_temp.ask(5, 'a'), 'reserved', '(c) others are not');
  perform pg_temp.older(req, interval '10 minutes');
  assert not public.ai_gateway_review_status(pg_temp.who(4)), '(c) over by time alone';
  assert (select count(*) from public.ai_gateway_uncertain_review_queue() where request_id = req) = 1, '(c) listed until closed';
  perform pg_temp.is(pg_temp.ask(4, 'a'), 'reserved', '(c) goes on');
  assert (select closed_at is not null and cost_nano_usd = estimate from ai_gateway_private.requests where request_id = req), '(c) closed, same charge';
  assert (select count(*) from public.ai_gateway_uncertain_review_queue()) = 0, '(c) queue empty';
end $$;

-- What somebody tried before buying does not stop the bought plan for longer either.
delete from public.subscriptions where user_id = pg_temp.who(5);
delete from ai_gateway_private.requests where user_id = pg_temp.who(5);
update ai_gateway_private.totals set held_nano_usd = (select coalesce(sum(reserved_nano_usd), 0) from ai_gateway_private.requests where state = 'pending');
do $$
declare req uuid;
begin
  perform pg_temp.is(pg_temp.ask(5, 'b'), 'reserved', '(c) trial');
  req := current_setting('t.request')::uuid;
  insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, environment, expires_at)
    values (pg_temp.who(5), 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active', 'l2114-bought', 'Production', now() + interval '30 days');
  perform pg_temp.is(pg_temp.ask(5, 'c'), 'concurrent_limit', '(c) bought while it runs');
  perform pg_temp.older(req, interval '10 minutes');
  perform pg_temp.is(pg_temp.ask(5, 'c'), 'reserved', '(c) bought, then free');
end $$;

-- (d) A quarantine by an operator stays an answer for the money; the same text is free after the closing time.
do $$
declare req uuid; lea uuid;
begin
  perform pg_temp.is(pg_temp.ask(6, 'a'), 'reserved', '(d) first');
  req := current_setting('t.request')::uuid; lea := current_setting('t.lease')::uuid;
  set local role service_role;
  assert public.ai_gateway_quarantine(pg_temp.who(6), req, lea, gen_random_uuid()), '(d) quarantine';
  reset role;
  perform pg_temp.is(pg_temp.ask(6, 'a'), 'request_not_retryable', '(d) the same text at once');
  perform pg_temp.older(req, interval '10 minutes');
  perform pg_temp.is(pg_temp.ask(6, 'a'), 'reserved', '(d) the same text later');
end $$;

-- (e) A deleted account does not leave its hold behind, and wrong books stop nobody.
do $$
declare hold bigint; spent bigint; others bigint;
begin
  select reserved_nano_usd into hold from ai_gateway_private.requests where user_id = pg_temp.who(6) and state = 'pending';
  select spent_nano_usd into spent from ai_gateway_private.totals;
  assert hold > 0, '(e) open';
  delete from auth.users where id = pg_temp.who(6);
  perform ai_gateway_private.close_open_requests();
  select sum(reserved_nano_usd) into others from ai_gateway_private.requests where state = 'pending';
  assert (select held_nano_usd = others and spent_nano_usd = spent + hold from ai_gateway_private.totals), '(e) charged, not held';
  update ai_gateway_private.totals set held_nano_usd = 0;
  perform pg_temp.older(request_id, interval '1 hour') from ai_gateway_private.requests where state = 'pending';
  perform pg_temp.is(pg_temp.ask(1, 'e'), 'reserved', '(e) goes on');
end $$;

-- (f) Not a tool for app users.
do $$
declare r text;
begin
  foreach r in array array['anon', 'authenticated'] loop
    begin
      execute format('set local role %I', r);
      perform ai_gateway_private.close_open_requests();
      raise exception '% may close', r;
    exception when insufficient_privilege then null; end;
    reset role;
  end loop;
end $$;
rollback;
