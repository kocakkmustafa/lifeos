-- L2-113: the daily and the monthly budget, the share of trials and store tests,
-- and what counts as one request. Synthetic fixtures only; run on a disposable
-- LOCAL database. Everything is rolled back. Needs 20261223110000.
-- Requests at the same moment: supabase/local/ai_gateway_races.py
\set ON_ERROR_STOP on
\o /dev/null

-- The day (UTC) must not change on the way.
select pg_sleep(case when x.s > 86370 then 86401 - x.s else 0 end)
  from (select extract(epoch from now())::numeric % 86400 as s) x;
begin;
-- 1 to 4 pay, 5 and 6 have the trial of a new account, 7 bought in a store test.
insert into auth.users(id, email, created_at)
  select ('11300000-0000-4000-8000-00000000000' || n)::uuid, 'l2113-' || n || '@example.test', now() - interval '1 hour' from generate_series(1, 7) n;
insert into auth.sessions(id, user_id)
  select ('11300000-0000-4000-8000-0000000000a' || n)::uuid, ('11300000-0000-4000-8000-00000000000' || n)::uuid from generate_series(1, 7) n;
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id, environment, expires_at)
  select ('11300000-0000-4000-8000-00000000000' || n)::uuid, 'apple', 'lifeos.premium.monthly', 'pro', 'monthly', 'active',
         'l2113-' || n, case when n = 7 then 'Sandbox' else 'Production' end, now() + interval '30 days'
    from unnest(array[1, 2, 3, 4, 7]) n;

do $$
begin
  assert (select global_concurrent_requests >= 2 and daily_requests = 20 and trial_requests = 20 and daily_budget_nano_usd = 1000000000
                 and monthly_budget_nano_usd = 10000000000 and total_budget_nano_usd is null
            from ai_gateway_private.policy), 'what the migration sets';
  begin
    update ai_gateway_private.policy set enabled = true, daily_budget_nano_usd = null;
    raise exception 'an open gateway without a daily budget';
  exception when check_violation then null; end;
  begin
    update ai_gateway_private.policy set enabled = true, monthly_budget_nano_usd = null;
    raise exception 'an open gateway without a monthly budget';
  exception when check_violation then null; end;
end $$;

-- One full reserve is R. The budgets below are written in R.
update ai_gateway_private.policy set enabled = true, requests_per_minute = 60, concurrent_requests = 4,
  global_concurrent_requests = 64;
create temp table t_state (r bigint);
insert into t_state select ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)
  from ai_gateway_private.policy p;
grant select on t_state to service_role;
create function pg_temp.clean(p_day_r numeric, p_month_r numeric) returns void language sql as $$
  delete from ai_gateway_private.requests;
  delete from ai_gateway_private.spend_days;
  delete from ai_gateway_private.budget_alerts;
  update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0;
  update ai_gateway_private.policy set daily_budget_nano_usd = p_day_r * (select r from t_state),
    monthly_budget_nano_usd = p_month_r * (select r from t_state);
$$;
-- As the gateway does it: through the role that has no right on the new tables.
create function pg_temp.ask(p_n integer, p_background boolean default false, p_request uuid default gen_random_uuid())
returns text language plpgsql as $$
declare
  who uuid := ('11300000-0000-4000-8000-00000000000' || p_n)::uuid;
  sess uuid := ('11300000-0000-4000-8000-0000000000a' || p_n)::uuid;
  answer jsonb;
begin
  insert into ai_gateway_private.consents (user_id, consent_version, scope)
    values (who, 'ai-text-v2', array['normal']) on conflict do nothing;
  set local role service_role;
  answer := public.ai_gateway_reserve_consented(who, sess, p_request, repeat('a', 64),
    (public.ai_gateway_policy() ->> 'version')::uuid, 'ask', 'ai-text-v2', array['normal'], p_background);
  reset role;
  if answer ->> 'outcome' = 'reserved' then
    perform set_config('t.lease', answer ->> 'lease', true);
    perform set_config('t.request', p_request::text, true);
    return answer ->> 'plan';
  end if;
  return answer ->> 'outcome';
end $$;
create function pg_temp.is(p_got text, p_want text, p_what text) returns void language plpgsql as $$
begin
  if p_got is distinct from p_want then
    raise exception '%: % instead of %', p_what, p_got, p_want;
  end if;
end $$;
create function pg_temp.used() returns numeric language sql as $$
  select coalesce(sum(used_nano_usd), 0) / (select r from t_state) from ai_gateway_private.spend_days $$;

-- (a) The day: exactly as many as fit, then none, for nobody.
select pg_temp.clean(3, 100);
select pg_temp.is(pg_temp.ask(1), 'paid', '(a) 1 of 3');
select pg_temp.is(pg_temp.ask(2), 'paid', '(a) 2 of 3');
select pg_temp.is(pg_temp.ask(3), 'paid', '(a) 3 of 3');
select pg_temp.is(pg_temp.ask(4), 'budget_limit', '(a) over the day');
select pg_temp.is(pg_temp.used()::int::text, '3', '(a) used');
select pg_temp.is((select level::text from public.ai_gateway_budget_status() where period = 'day'), '100', '(a) level');
-- A settled request gives back what it did not use, and there is room again.
do $$
begin
  set local role service_role;
  assert public.ai_gateway_settle_usage('11300000-0000-4000-8000-000000000003', current_setting('t.request')::uuid,
    current_setting('t.lease')::uuid, '{"inputTokens":1,"outputTokens":0}'), '(a) settle';
  reset role;
  assert pg_temp.used() < 2.1, '(a) unused reserve still counted';
end $$;
update ai_gateway_private.policy set daily_budget_nano_usd = daily_budget_nano_usd + 100;
select pg_temp.is(pg_temp.ask(4), 'paid', '(a) room again');
-- The next day starts at nothing, the month goes on.
select pg_temp.clean(1, 100);
select pg_temp.is(pg_temp.ask(1), 'paid', '(a) day full');
select pg_temp.is(pg_temp.ask(2), 'budget_limit', '(a) day over');
update ai_gateway_private.requests set created_at = created_at - interval '1 day';
select pg_temp.is(pg_temp.ask(2), 'paid', '(a) next day');

-- (b) The month, with days before today in it and days of other months not.
select pg_temp.clean(100, 3);
insert into ai_gateway_private.spend_days
  select date_trunc('month', now() at time zone 'UTC')::date, 2 * r, 0 from t_state;
insert into ai_gateway_private.spend_days
  select (date_trunc('month', now() at time zone 'UTC') - interval '1 day')::date, 50 * r, 0 from t_state;
select pg_temp.is(pg_temp.ask(1), 'paid', '(b) last of the month');
select pg_temp.is(pg_temp.ask(2), 'budget_limit', '(b) over the month');
select pg_temp.is((select level::text from public.ai_gateway_budget_status() where period = 'month'), '100', '(b) level');

-- (c) 70 %: noted once, nothing stops. 90 %: no background, no trial, no store test; a person goes on.
select pg_temp.clean(10, 1000);
update ai_gateway_private.policy set unpaid_budget_percent = 90;
insert into ai_gateway_private.spend_days select (now() at time zone 'UTC')::date, 5 * r, 0 from t_state;
select pg_temp.is(pg_temp.ask(1, true), 'paid', '(c) background at 60');
select pg_temp.is((select count(*)::text from ai_gateway_private.budget_alerts), '0', '(c) no note before 70');
select pg_temp.is(pg_temp.ask(2), 'paid', '(c) 70');
select pg_temp.is((select string_agg(period || level, ',') from ai_gateway_private.budget_alerts), 'day70', '(c) note at 70');
select pg_temp.is(pg_temp.ask(5), 'trial', '(c) trial at 80');
select pg_temp.is(pg_temp.ask(3, true), 'paid', '(c) background reaches 90');
select pg_temp.is((select count(*)::text from ai_gateway_private.budget_alerts), '1', '(c) one note a level');
select pg_temp.is(pg_temp.ask(4, true), 'background_paused', '(c) background past 90');
select pg_temp.is(pg_temp.ask(4, null), 'background_paused', '(c) an unclear mark is background');
-- The mark tells nothing to somebody who has no right to ask, and a known id keeps its answer.
update public.subscriptions set status = 'expired' where user_id = '11300000-0000-4000-8000-000000000004';
update auth.users set created_at = now() - interval '1 year' where id = '11300000-0000-4000-8000-000000000004';
select pg_temp.is(pg_temp.ask(4, true), 'entitlement_required', '(c) no plan, no news of the budget');
update public.subscriptions set status = 'active' where user_id = '11300000-0000-4000-8000-000000000004';
select pg_temp.is(pg_temp.ask(3, true, current_setting('t.request')::uuid), 'pending', '(c) the same background id again');
select pg_temp.is(pg_temp.ask(6), 'budget_limit', '(c) trial past 90');
select pg_temp.is(pg_temp.ask(7), 'budget_limit', '(c) store test past 90');
select pg_temp.is((select max(level)::text from ai_gateway_private.budget_alerts), '90', '(c) note at 90');
select pg_temp.is(pg_temp.ask(4), 'paid', '(c) a person who pays past 90');
select pg_temp.is(pg_temp.ask(4), 'budget_limit', '(c) full');
update ai_gateway_private.policy set unpaid_budget_percent = 20;

-- (d) Trials and store tests share their fifth; the rest stays for those who pay.
select pg_temp.clean(10, 1000);
select pg_temp.is(pg_temp.ask(5), 'trial', '(d) 1 of 2');
select pg_temp.is(pg_temp.ask(6), 'budget_limit', '(d) the last quarter is not for trials');
select pg_temp.is(pg_temp.ask(7), 'paid_sandbox', '(d) 2 of 2');
select pg_temp.is(pg_temp.ask(7), 'budget_limit', '(d) no third');
select pg_temp.is(pg_temp.ask(1), 'paid', '(d) paid goes on');
select pg_temp.clean(1000, 10);
select pg_temp.is(pg_temp.ask(5), 'trial', '(d) month 1 of 2');
select pg_temp.is(pg_temp.ask(7), 'paid_sandbox', '(d) month 2 of 2');
select pg_temp.is(pg_temp.ask(6), 'budget_limit', '(d) month no third');

-- (e) Trials fill half of the places at most.
select pg_temp.clean(1000, 1000);
update ai_gateway_private.policy set global_concurrent_requests = 2;
select pg_temp.is(pg_temp.ask(5), 'trial', '(e) first trial');
select pg_temp.is(pg_temp.ask(6), 'concurrent_limit', '(e) second trial');
select pg_temp.is(pg_temp.ask(1), 'paid', '(e) the other place');
update ai_gateway_private.policy set global_concurrent_requests = 64;

-- (f) Twenty tried today, then bought: the bought twenty are all there. Then 20 is 20.
select pg_temp.clean(1000, 1000);
create function pg_temp.past(p_n integer, p_count integer, p_plan text, p_state text) returns void language sql as $$
  insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version, task, billing_snapshot,
      state, reserved_nano_usd, cost_nano_usd, settled_at, plan, created_at)
    select ('11300000-0000-4000-8000-00000000000' || p_n)::uuid, gen_random_uuid(), gen_random_uuid(), repeat('b', 64), gen_random_uuid(), 'ask',
           '{}', p_state, 1, case p_state when 'released' then 0 else 1 end, now(), p_plan,
           greatest(date_trunc('day', now() at time zone 'UTC') at time zone 'UTC', now() - interval '2 minutes')
      from generate_series(1, p_count) $$;
update ai_gateway_private.policy set requests_per_minute = 60;
select pg_temp.past(1, 20, 'trial', 'succeeded');
select pg_temp.past(1, 5, 'paid_sandbox', 'succeeded');
select pg_temp.past(1, 19, 'paid', 'succeeded');
select pg_temp.is(pg_temp.ask(1), 'paid', '(f) the twentieth bought one');
select pg_temp.is(pg_temp.ask(1), 'daily_limit', '(f) the twenty-first');
-- Rows from before the plan was written count as bought.
select pg_temp.past(2, 20, null, 'succeeded');
select pg_temp.is(pg_temp.ask(2), 'daily_limit', '(f) without a plan');
-- A trial stays at twenty whatever the rows are called.
select pg_temp.past(5, 20, 'trial', 'succeeded');
select pg_temp.is(pg_temp.ask(5), 'entitlement_required', '(f) trial used up');

-- (g) Given back: only before the paid call, only once, and then it does not count.
select pg_temp.clean(1000, 1000);
select pg_temp.past(3, 19, 'paid', 'succeeded');
select pg_temp.past(6, 19, 'trial', 'succeeded');
do $$
declare
  who constant uuid := '11300000-0000-4000-8000-000000000003';
  req uuid; lea uuid; before numeric := pg_temp.used();
begin
  perform pg_temp.is(pg_temp.ask(3), 'paid', '(g) twentieth');
  req := current_setting('t.request')::uuid; lea := current_setting('t.lease')::uuid;
  set local role service_role;
  assert not public.ai_gateway_release(who, req, gen_random_uuid()), '(g) foreign lease';
  assert not public.ai_gateway_release('11300000-0000-4000-8000-000000000001', req, lea), '(g) foreign account';
  assert public.ai_gateway_release(who, req, lea), '(g) released';
  assert public.ai_gateway_release(who, req, lea), '(g) said again';
  assert not public.ai_gateway_estimate_reservation(who, req, lea, 10), '(g) a late count starts nothing';
  assert not public.ai_gateway_settle_usage(who, req, lea, '{"inputTokens":1,"outputTokens":0}'), '(g) no late cost';
  assert not public.ai_gateway_mark_uncertain(who, req, lea), '(g) not open again';
  reset role;
  assert pg_temp.used() = before and (select held_nano_usd = 0 and spent_nano_usd = 0 from ai_gateway_private.totals),
    '(g) the hold is back, once';
  perform pg_temp.is(pg_temp.ask(3, false, req), 'released', '(g) the id is used up');
  perform pg_temp.is(pg_temp.ask(3), 'paid', '(g) still the twentieth');
  -- From the confirmed count on the paid call may have been made.
  req := current_setting('t.request')::uuid; lea := current_setting('t.lease')::uuid;
  set local role service_role;
  assert public.ai_gateway_estimate_reservation(who, req, lea, 10), '(g) count';
  assert not public.ai_gateway_release(who, req, lea), '(g) not after the count';
  reset role;
  perform pg_temp.is(pg_temp.ask(3), 'daily_limit', '(g) twenty');
  -- The same for the trial.
  perform pg_temp.is(pg_temp.ask(6), 'trial', '(g) last of the trial');
  set local role service_role;
  assert public.ai_gateway_release('11300000-0000-4000-8000-000000000006', current_setting('t.request')::uuid,
    current_setting('t.lease')::uuid), '(g) trial released';
  reset role;
  perform pg_temp.is(pg_temp.ask(6), 'trial', '(g) trial not eaten');
  -- An adapter that does not confirm a count first cannot give back.
  update ai_gateway_private.requests set billing_snapshot = billing_snapshot || '{"provider":"other"}'
    where request_id = current_setting('t.request')::uuid;
  set local role service_role;
  assert not public.ai_gateway_release('11300000-0000-4000-8000-000000000006', current_setting('t.request')::uuid,
    current_setting('t.lease')::uuid), '(g) other provider';
  reset role;
end $$;

-- Ended before the paid call: not endless either, and the health view shows it.
select pg_temp.clean(1000, 1000);
select pg_temp.past(4, 59, 'paid', 'released');
select pg_temp.past(5, 59, 'trial', 'released');
update public.subscriptions set status = 'active' where user_id = '11300000-0000-4000-8000-000000000004';
update ai_gateway_private.requests set created_at = greatest(date_trunc('day', now() at time zone 'UTC') at time zone 'UTC', created_at);
do $$ begin
  assert (select server_error_5xx = 118 and error_rate = 1 from public.admin_health_summary
           where source = 'ai_gateway' and window_label = '24h'), '(g) an outage is an error';
end $$;
select pg_temp.is(pg_temp.ask(4), 'paid', '(g) after 59');
select pg_temp.past(4, 1, 'paid', 'released');
select pg_temp.past(5, 1, 'trial', 'released');
select pg_temp.is(pg_temp.ask(4), 'daily_limit', '(g) after 60');
select pg_temp.is(pg_temp.ask(5), 'daily_limit', '(g) after 60, trial');
select pg_temp.past(2, 60, 'trial', 'released');
select pg_temp.is(pg_temp.ask(2), 'paid', '(g) what failed before buying');

-- (h) Every way to settle keeps the day right: it is the sum of what the rows say.
--     A deleted account takes its rows along, not what they cost.
do $$
declare sum_rows numeric;
begin
  perform pg_temp.is(pg_temp.ask(1), 'paid', '(h) open');
  set local role service_role;
  assert public.ai_gateway_mark_uncertain('11300000-0000-4000-8000-000000000001', current_setting('t.request')::uuid,
    current_setting('t.lease')::uuid), '(h) uncertain';
  reset role;
  select sum(coalesce(cost_nano_usd, reserved_nano_usd)) into sum_rows from ai_gateway_private.requests;
  assert sum_rows = (select sum(used_nano_usd) from ai_gateway_private.spend_days), '(h) day = rows';
  assert (select sum(coalesce(cost_nano_usd, reserved_nano_usd)) from ai_gateway_private.requests where plan = 'trial')
    = (select sum(unpaid_nano_usd) from ai_gateway_private.spend_days), '(h) unpaid = rows';
  delete from auth.users where id = '11300000-0000-4000-8000-000000000001';
  assert (select count(*) from ai_gateway_private.requests
           where user_id = '11300000-0000-4000-8000-000000000001') = 0, '(h) rows gone';
  assert sum_rows = (select sum(used_nano_usd) from ai_gateway_private.spend_days), '(h) cost stays';
end $$;

-- (i) Nobody writes the budget books or asks them, except the job role for the status.
do $$
declare r text; s text;
begin
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    foreach s in array array['select 1 from ai_gateway_private.spend_days', 'select 1 from ai_gateway_private.budget_alerts',
      'update ai_gateway_private.spend_days set used_nano_usd = 0', 'delete from ai_gateway_private.budget_alerts',
      'update ai_gateway_private.policy set daily_budget_nano_usd = 1'] loop
      begin
        execute format('set local role %I', r);
        execute s;
        raise exception '% may: %', r, s;
      exception when insufficient_privilege then null; end;
      reset role;
    end loop;
    continue when r = 'service_role';
    foreach s in array array['select * from public.ai_gateway_budget_status()',
      'select public.ai_gateway_release(gen_random_uuid(), gen_random_uuid(), gen_random_uuid())'] loop
      begin
        execute format('set local role %I', r);
        execute s;
        raise exception '% may: %', r, s;
      exception when insufficient_privilege then null; end;
      reset role;
    end loop;
  end loop;
end $$;
rollback;
