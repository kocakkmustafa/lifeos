-- L2-140: the periods of the server records and the hourly job that removes them
-- (20261223170000). Synthetic rows, disposable LOCAL database; everything is ROLLED BACK.
-- tool/ci_local_extra.sh finds supabase/tests/*.sql itself.
--
-- Measured:
--   (a) the periods, and who may call the functions (service_role only).
--   (b) each kind on both sides of its limit, ten minutes apart: one row goes, one stays;
--       an AI request that is still open stays at any age; receipt and review rows go
--       with their request. A store purchase without an owner goes one second after the end
--       of the tenth calendar year after it ended and stays one second before; a running one
--       of every running state, a lifetime one that was not refunded, a Google lifetime one
--       even when refunded (until L2-181) and one with an owner stay at any age.
--       Each half of the purchase rules on its own (cancelled, Google, lifetime by period
--       or by product id). A token goes 90 days after its end only when its log shows no
--       call of the last 90 days (both sides ten minutes apart), also when it ran out and
--       was never revoked; its end is the revocation when that came first. A sealed copy
--       goes one minute after the end of its access, not five seconds after it.
--       The run log of pg_cron: server_record_retention_cron_contract.sql.
--   (c) the count of overdue rows sees what the job will take, and nothing after it, and
--       the rows that go with them (receipt and review rows, log rows and snapshots).
--   (d) a second run changes nothing; a batch that is too small leaves the rest for the
--       next run; a run that stops changes nothing and the next one does its work.
--   (e) the money: what deleted AI rows cost stays in the day and month budget and in
--       the totals.
--   (f) p95_ms keeps a slow call that ran into its timeout after the row was closed,
--       and leaves out the time the closing wrote.
\set ON_ERROR_STOP on
begin;
-- The job does its calendar in UTC; a session in another zone must not move a limit.
set local timezone = 'Europe/Istanbul';

-- (a) Periods and rights.
do $$
declare
  f regprocedure;
  r text;
begin
  assert (select array_agg(p.kind || '=' || p.keep::text order by p.kind) from public.server_record_periods() p)
    = array['ai_requests=1 year', 'cron_run_details=30 days', 'deletion_receipts=3 years', 'mcp_access_log=90 days',
            'mcp_snapshots=00:01:00', 'mcp_tokens=90 days', 'ownerless_purchases=10 years',
            'store_events=10 years', 'usage_marks=90 days', 'used_trials=1 year'],
    '(a) periods: ' || (select string_agg(p.kind || '=' || p.keep::text, ', ') from public.server_record_periods() p);
  assert public.server_record_period('ai_requests') = interval '12 months', '(a) AI ledger 12 months';
  assert public.server_record_period('nothing') is null, '(a) unknown kind';
  assert public.server_record_period('ownerless_purchases') = public.server_record_period('store_events'),
    '(a) a purchase without an owner is kept like a store event';
  foreach f in array array['public.purge_expired_server_records(integer)'::regprocedure,
                           'public.server_records_overdue(interval)'::regprocedure,
                           'public.server_record_periods()'::regprocedure,
                           'public.server_record_period(text)'::regprocedure] loop
    assert (select proconfig from pg_proc where oid = f) in (array['search_path=""'], array['search_path=""', 'TimeZone=UTC']),
      '(a) search_path ' || f;
    foreach r in array array['public', 'anon', 'authenticated'] loop
      assert not has_function_privilege(r, f, 'execute'), '(a) ' || r || ' may execute ' || f;
    end loop;
    assert has_function_privilege('service_role', f, 'execute'), '(a) service_role may not execute ' || f;
  end loop;
  -- The job and its count do their calendar in UTC.
  assert (select bool_and(proconfig = array['search_path=""', 'TimeZone=UTC']) from pg_proc
           where oid in ('public.purge_expired_server_records(integer)'::regprocedure,
                         'public.server_records_overdue(interval)'::regprocedure)), '(a) UTC';
end $$;

set local role authenticated;
do $$
begin
  perform public.purge_expired_server_records();
  raise exception '(a) authenticated ran the job';
exception when insufficient_privilege then null;
end $$;
reset role;

-- Synthetic rows. "old" is ten minutes past the limit, "new" ten minutes before it.
delete from ai_gateway_private.requests;
delete from public.account_deletion_receipts;
delete from public.webhook_events;
delete from mcp_private.access_log;
delete from mcp_private.snapshots;
delete from mcp_private.tokens;
delete from public.subscriptions;
-- The run log of pg_cron, where there is one: only the rows of this file count.
do $$ begin
  if pg_catalog.to_regclass('cron.job_run_details') is not null then delete from cron.job_run_details where true; end if;
end $$;
insert into auth.users(id) values ('14000000-0000-4000-8000-000000000001');

create temp table _ids (name text primary key, id uuid not null) on commit drop;
insert into _ids
select n, ('14000000-0000-4000-8000-' || lpad(to_hex(i), 12, '0'))::uuid
  from unnest(array['succeeded_old', 'succeeded_new', 'released_old', 'released_new',
                    'closed_old', 'closed_new', 'receipt_old', 'review_old', 'open_old', 'pending_old'])
       with ordinality as x(n, i);
grant select on _ids to service_role;

-- 12 months back from the start of the transaction; the job reads a later clock, so
-- "new" stays inside for ten minutes of run time.
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at,
  closed_at, terminal_verified_at, quarantined_at)
select '14000000-0000-4000-8000-000000000001', i.id, gen_random_uuid(), repeat('a', 64), gen_random_uuid(),
       'ask', '{}'::jsonb, 1000, v.state, case v.state when 'released' then 0 when 'uncertain' then 1000 else 500 end,
       v.at, v.at + interval '2 seconds',
       v.closed, v.verified, v.quarantined
  from _ids i join (values
    ('succeeded_old', 'succeeded', now() - interval '12 months 10 minutes', null::timestamptz, null::timestamptz, null::timestamptz),
    ('succeeded_new', 'succeeded', now() - interval '12 months' + interval '10 minutes', null, null, null),
    ('released_old', 'released', now() - interval '12 months 10 minutes', now() - interval '12 months', null, null),
    ('released_new', 'released', now() - interval '12 months' + interval '10 minutes', now() - interval '11 months', null, null),
    -- unclear outcome, settled by the closing
    ('closed_old', 'uncertain', now() - interval '12 months 10 minutes', now() - interval '12 months', null, null),
    ('closed_new', 'uncertain', now() - interval '12 months' + interval '10 minutes', now() - interval '11 months', null, null),
    -- unclear outcome, settled by a receipt of the provider or by a review
    ('receipt_old', 'uncertain', now() - interval '12 months 10 minutes', null, now() - interval '12 months', null),
    ('review_old', 'uncertain', now() - interval '12 months 10 minutes', null, null, now() - interval '12 months'),
    -- not settled: stays whatever its age
    ('open_old', 'uncertain', now() - interval '13 months', null, null, null)
  ) as v(name, state, at, closed, verified, quarantined) using (name)
 where i.name = v.name;
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, reserved_nano_usd, state, created_at)
select '14000000-0000-4000-8000-000000000001', i.id, gen_random_uuid(), repeat('b', 64), gen_random_uuid(),
       'ask', '{}'::jsonb, 1000, 'pending', now() - interval '13 months'
  from _ids i where i.name = 'pending_old';
insert into ai_gateway_private.terminal_receipts(user_id, request_id, lease, provider_request_id, message_id, receipt)
select r.user_id, r.request_id, r.lease, 'fixture-req-140', 'fixture-msg-140', '{}'::jsonb
  from ai_gateway_private.requests r join _ids i on i.id = r.request_id where i.name = 'receipt_old';
insert into ai_gateway_private.manual_reviews(user_id, request_id, lease, review_ref, decision)
select r.user_id, r.request_id, r.lease, gen_random_uuid(), 'unknown_charged_no_retry'
  from ai_gateway_private.requests r join _ids i on i.id = r.request_id where i.name = 'review_old';

insert into public.account_deletion_receipts(idempotency_key, user_id, requested_at, completed_at) values
  ('receipt-done-old', gen_random_uuid(), now() - interval '3 years 1 day', now() - interval '3 years 10 minutes'),
  ('receipt-done-new', gen_random_uuid(), now() - interval '3 years 1 day', now() - interval '3 years' + interval '10 minutes'),
  -- requested long ago, finished later: counted from the end
  ('receipt-late-end', gen_random_uuid(), now() - interval '4 years', now() - interval '2 years'),
  ('receipt-open-old', gen_random_uuid(), now() - interval '3 years 10 minutes', null),
  ('receipt-open-new', gen_random_uuid(), now() - interval '3 years' + interval '10 minutes', null);

-- Kept until the end of the tenth calendar year after the event.
insert into public.webhook_events(store, event_id, received_at) values
  ('apple', 'event-old', (date_trunc('year', now() at time zone 'UTC') - interval '10 years') at time zone 'UTC' - interval '1 second'),
  ('google', 'event-new', (date_trunc('year', now() at time zone 'UTC') - interval '10 years') at time zone 'UTC' + interval '1 second');

-- Store purchases, most without an owner. b is the same boundary as above; the end of a
-- purchase is the latest of expires_at, grace_period_expires_at, last_notification_at and
-- updated_at, and each "new" row has a different one of them one second after b.
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id,
  expires_at, grace_period_expires_at, last_notification_at, created_at, updated_at)
select v.owner, 'apple', v.product, 'pro', v.period, v.status, v.otid,
       b.at + v.expires, b.at + v.grace, b.at + v.notified, b.at - interval '3 years', b.at + v.updated
  from (select (date_trunc('year', now() at time zone 'UTC') - interval '10 years') at time zone 'UTC' as at) b,
       (values
    ('ended-old', null::uuid, 'fixture.pro.monthly', 'monthly', 'expired',
     interval '-1 second', null::interval, interval '-1 day', interval '-2 years'),
    ('expiry-new', null, 'fixture.pro.monthly', 'monthly', 'expired', interval '1 second', null, interval '-1 day', interval '-2 years'),
    ('grace-new', null, 'fixture.pro.monthly', 'monthly', 'expired', interval '-1 day', interval '1 second', interval '-1 day', interval '-2 years'),
    ('notified-new', null, 'fixture.pro.yearly', 'yearly', 'cancelled', interval '-1 day', null, interval '1 second', interval '-2 years'),
    ('updated-new', null, 'fixture.pro.monthly', 'monthly', 'expired', interval '-1 day', null, interval '-1 day', interval '1 second'),
    -- running: never removed, whatever its dates
    ('running', null, 'fixture.pro.monthly', 'monthly', 'active', interval '-1 year', null, interval '-1 year', interval '-2 years'),
    -- lifetime, not refunded: running, also when a store called it expired
    ('lifetime', null, 'fixture.pro.lifetime', 'lifetime', 'active', null, null, interval '-1 year', interval '-2 years'),
    ('lifetime-expired', null, 'fixture.pro.lifetime', 'lifetime', 'expired', null, null, interval '-1 year', interval '-2 years'),
    ('in-grace', null, 'fixture.pro.monthly', 'monthly', 'in_grace_period', interval '-2 years', null, interval '-2 years', interval '-2 years'),
    ('on-hold', null, 'fixture.pro.monthly', 'monthly', 'on_hold', interval '-2 years', null, interval '-2 years', interval '-2 years'),
    ('paused', null, 'fixture.pro.monthly', 'monthly', 'paused', interval '-2 years', null, interval '-2 years', interval '-2 years'),
    ('lifetime-cancelled', null, 'fixture.pro.lifetime', 'lifetime', 'cancelled', null, null, interval '-2 years', interval '-2 years'),
    -- lifetime, refunded: ended with the refund
    ('lifetime-refunded', null, 'fixture.pro.lifetime', 'lifetime', 'refunded', null, null,
     interval '-1 year -1 day', interval '-2 years'),
    -- revoked: ended
    ('revoked-old', null, 'fixture.pro.monthly', 'monthly', 'revoked', interval '-2 years', null, interval '-2 years', interval '-2 years'),
    -- with an owner: not this kind; it goes with the account
    ('owned-old', '14000000-0000-4000-8000-000000000001', 'fixture.pro.monthly', 'monthly', 'expired',
     interval '-1 second', null, interval '-1 day', interval '-2 years')
  ) as v(otid, owner, product, period, status, expires, grace, notified, updated);
-- A Google lifetime purchase stays even when refunded: a late restore at Google relies on the
-- stored refund until L2-181.
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id,
  last_notification_at, created_at, updated_at)
select null, 'google', 'fixture.pro.lifetime', 'pro', 'lifetime', 'refunded', 'google-lifetime-refunded',
       b.at - interval '2 years', b.at - interval '3 years', b.at - interval '2 years'
  from (select (date_trunc('year', now() at time zone 'UTC') - interval '10 years') at time zone 'UTC' as at) b;

-- Each half of the rules on its own: a cancelled purchase and a Google monthly one go one
-- second after the end; a lifetime one known by its period only or by its product id only
-- stays, at Apple when not refunded, at Google even when refunded.
insert into public.subscriptions(user_id, store, product_id, tier, period, status, original_transaction_id,
  expires_at, last_notification_at, created_at, updated_at)
select null, v.store, v.product, 'pro', v.period, v.status, v.otid,
       b.at + v.expires, b.at - interval '1 day', b.at - interval '3 years', b.at - interval '2 years'
  from (select (date_trunc('year', now() at time zone 'UTC') - interval '10 years') at time zone 'UTC' as at) b,
       (values
    ('cancelled-old', 'apple', 'fixture.pro.monthly', 'monthly', 'cancelled', interval '-1 second'),
    ('google-monthly-old', 'google', 'fixture.pro.monthly', 'monthly', 'expired', interval '-1 second'),
    ('period-lifetime', 'apple', 'fixture.pro.plain', 'lifetime', 'expired', interval '-2 years'),
    ('product-lifetime', 'apple', 'fixture.pro.lifetime', 'yearly', 'expired', interval '-2 years'),
    ('google-period-lifetime', 'google', 'fixture.pro.plain', 'lifetime', 'refunded', interval '-2 years'),
    ('google-product-lifetime', 'google', 'fixture.pro.lifetime', 'yearly', 'refunded', interval '-2 years')
  ) as v(otid, store, product, period, status, expires);

-- Tokens: "gone" ended 90 days and ten minutes ago, "ended" ended a day ago, "live"
-- ends in an hour (as a revocation in the future, which every version of the token
-- table allows). A token goes only when its log shows no call of the last 90 days.
insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, created_at, expires_at, revoked_at) values
  (repeat('1', 32), '14000000-0000-4000-8000-000000000001', repeat('a', 64), array['life'], 'gone',
   now() - interval '120 days', now() - interval '90 days 10 minutes', now() - interval '90 days 10 minutes'),
  (repeat('2', 32), '14000000-0000-4000-8000-000000000001', repeat('b', 64), array['life'], 'kept',
   now() - interval '100 days', now() - interval '90 days' + interval '10 minutes', now() - interval '90 days' + interval '10 minutes'),
  (repeat('3', 32), '14000000-0000-4000-8000-000000000001', repeat('c', 64), array['life'], 'ended',
   now() - interval '2 days', now() - interval '1 day', now() - interval '1 day'),
  (repeat('4', 32), '14000000-0000-4000-8000-000000000001', repeat('d', 64), array['life'], 'live',
   now() - interval '1 day', now() + interval '60 days', now() + interval '1 hour'),
  -- revoked long before it would have expired: its end is the revocation
  (repeat('5', 32), '14000000-0000-4000-8000-000000000001', repeat('e', 64), array['life'], 'early',
   now() - interval '150 days', now() - interval '60 days', now() - interval '140 days'),
  -- revoked after it had expired: its end is the expiry
  (repeat('6', 32), '14000000-0000-4000-8000-000000000001', repeat('f', 64), array['life'], 'late',
   now() - interval '120 days', now() - interval '100 days', now() - interval '10 days'),
  -- revoked 91 days ago, would have expired 80 days ago: its end is the revocation, it goes
  (repeat('c', 32), '14000000-0000-4000-8000-000000000001', repeat('8', 64), array['life'], 'revoked-early',
   now() - interval '100 days', now() - interval '80 days', now() - interval '91 days'),
  -- revoked five minutes ago, would expire in ten days: its sealed copy goes
  (repeat('d', 32), '14000000-0000-4000-8000-000000000001', repeat('9', 64), array['life'], 'revoked-now',
   now() - interval '1 day', now() + interval '10 days', now() - interval '5 minutes');
-- Tokens that were never revoked: their end is the expiry. Such a token carries its grant
-- (20261223130000) and lives at most 20 minutes; these were redeemed.
insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training)
values ('fixture-client-140', 'Fixture', array['https://client.example.invalid/back'], 'US', 'https://client.example/terms', 'no');
insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, created_at, expires_at, revoked_at,
  client_id, redirect_uri, resource, code_challenge, code_sha256, redeemed_at)
select v.token_id, '14000000-0000-4000-8000-000000000001', v.key, array['life'], v.label,
       now() - v.ended - interval '15 minutes', now() - v.ended, null,
       'fixture-client-140', 'https://client.example.invalid/back', 'https://mcp.example.invalid/mcp',
       repeat('c', 43), repeat(v.code, 64), now() - v.ended - interval '14 minutes'
  from (values
    -- ran out 91 days ago and was never revoked: it goes
    (repeat('7', 32), repeat('1', 64), 'expired', interval '91 days', '1'),
    -- ran out five seconds ago: its sealed copy stays for the first minute
    (repeat('8', 32), repeat('2', 64), 'just-ended', interval '5 seconds', '2'),
    -- ran out 70 seconds ago: its sealed copy goes
    (repeat('9', 32), repeat('3', 64), 'minutes-ago', interval '70 seconds', '3'),
    -- ended 100 days ago; the last call in its log is ten minutes younger than 90 days: it stays
    (repeat('a', 32), repeat('4', 64), 'recent-call', interval '100 days', '4'),
    -- ended 110 days ago, the due token that ended first; the last call in its log is ten
    -- minutes older than 90 days: it goes
    (repeat('b', 32), repeat('5', 64), 'old-call', interval '110 days', '5')
  ) as v(token_id, key, label, ended, code);
insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size) values
  (repeat('3', 32), repeat('n', 16), 'x', 1),
  (repeat('4', 32), repeat('n', 16), 'x', 1),
  -- of a token that ended long ago
  (repeat('5', 32), repeat('n', 16), 'x', 1),
  -- of a token that is due: goes with it at the latest
  (repeat('7', 32), repeat('n', 16), 'x', 1),
  (repeat('8', 32), repeat('n', 16), 'x', 1),
  (repeat('9', 32), repeat('n', 16), 'x', 1),
  (repeat('d', 32), repeat('n', 16), 'x', 1);
insert into mcp_private.access_log(token_id, at, tool, outcome) values
  (repeat('1', 32), now() - interval '100 days', 'read', 'ok'),
  (repeat('2', 32), now() - interval '90 days 10 minutes', 'read', 'ok'),
  (repeat('2', 32), now() - interval '90 days' + interval '10 minutes', 'read', 'ok'),
  -- a refused call after the revocation: young, and it keeps its token
  (repeat('5', 32), now() - interval '30 days', 'read', 'denied'),
  (repeat('6', 32), now() - interval '92 days', 'read', 'ok'),
  (repeat('a', 32), now() - interval '90 days' + interval '10 minutes', 'read', 'denied'),
  (repeat('b', 32), now() - interval '90 days 10 minutes', 'read', 'denied');

create temp table _money on commit drop as
  select (select coalesce(sum(used_nano_usd), 0) from ai_gateway_private.spend_days) as used,
         (select coalesce(sum(unpaid_nano_usd), 0) from ai_gateway_private.spend_days) as unpaid,
         (select (held_nano_usd, spent_nano_usd)::text from ai_gateway_private.totals where singleton) as totals;

-- (c) Before: what the job will take, by kind.
set local role service_role;
do $$
declare
  got text;
begin
  select string_agg(o.kind || '=' || o.overdue, ' ' order by o.kind collate "C") into got
    from public.server_records_overdue(interval '0') o;
  assert got = 'ai_requests=5 ai_requests.receipts=1 ai_requests.reviews=1 cron_run_details=0 deletion_receipts=2 mcp_access_log=4'
               ' mcp_snapshots=5 mcp_tokens=5 mcp_tokens.access_log=3 mcp_tokens.snapshots=1 ownerless_purchases=5 store_events=1 usage_marks=0 used_trials=0',
    '(c) overdue before: ' || got;
  -- Ten minutes late is not late with a grace of an hour.
  select string_agg(o.kind || '=' || o.overdue, ' ' order by o.kind collate "C") into got
    from public.server_records_overdue(interval '1 hour') o;
  -- (store_events, ownerless_purchases: in the first hour of a year the hour of grace reaches
  -- into the year before)
  assert got = 'ai_requests=0 ai_requests.receipts=0 ai_requests.reviews=0 cron_run_details=0 deletion_receipts=0 mcp_access_log=2'
               ' mcp_snapshots=3 mcp_tokens=3 mcp_tokens.access_log=1 mcp_tokens.snapshots=1 ownerless_purchases='
               || 2 + 3 * (date_trunc('year', (now() - interval '1 hour') at time zone 'UTC')
                       = date_trunc('year', now() at time zone 'UTC'))::int
               || ' store_events='
               || (date_trunc('year', (now() - interval '1 hour') at time zone 'UTC')
                   = date_trunc('year', now() at time zone 'UTC'))::int
               || ' usage_marks=0 used_trials=0',
    '(c) overdue with an hour of grace: ' || got;
end $$;

-- (d) A run that stops changes nothing, of any kind.
do $$
declare
  before text;
  after text;
begin
  select string_agg(o.kind || '=' || o.overdue, ' ' order by o.kind) into before
    from public.server_records_overdue(interval '0') o;
  begin
    perform public.purge_expired_server_records();
    raise exception 'stopped';
  exception when raise_exception then null;
  end;
  select string_agg(o.kind || '=' || o.overdue, ' ' order by o.kind) into after
    from public.server_records_overdue(interval '0') o;
  assert before = after, '(d) a stopped run removed rows: ' || after;
  assert (select count(*) from ai_gateway_private.requests) = 10, '(d) a stopped run removed AI rows';
end $$;

-- (d) A batch of one per kind: one row of each, the oldest; the rest is left.
do $$
declare
  got jsonb;
begin
  got := public.purge_expired_server_records(1);
  assert got = '{"ai_requests": 1, "deletion_receipts": 1, "store_events": 1, "ownerless_purchases": 1, "mcp_access_log": 1, "mcp_snapshots": 1, "mcp_tokens": 1, "cron_run_details": 0, "used_trials": 0, "usage_marks": 0}'::jsonb,
    '(d) batch of one: ' || got::text;
  -- The oldest receipt went first (counted from its end).
  assert not exists (select 1 from public.account_deletion_receipts where idempotency_key = 'receipt-done-old'),
    '(d) oldest receipt first';
end $$;
reset role;
do $$
begin
  assert not exists (select 1 from mcp_private.access_log where at < now() - interval '95 days'), '(d) oldest log row first';
  -- The token that ended first went first, although its own log row is still there to be taken.
  assert not exists (select 1 from mcp_private.tokens where label = 'old-call'), '(d) oldest token first';
  -- The purchase that ended first went first.
  assert not exists (select 1 from public.subscriptions where original_transaction_id = 'revoked-old'),
    '(d) oldest purchase first';
end $$;
set local role service_role;

-- (b) The next run takes what is left over the limit, and only that.
do $$
declare
  got jsonb;
begin
  got := public.purge_expired_server_records();
  assert got = '{"ai_requests": 4, "deletion_receipts": 1, "store_events": 0, "ownerless_purchases": 4, "mcp_access_log": 2, "mcp_snapshots": 4, "mcp_tokens": 4, "cron_run_details": 0, "used_trials": 0, "usage_marks": 0}'::jsonb,
    '(b) second run: ' || got::text;
end $$;
-- Read as the owner: the job's role cannot read every one of these tables.
reset role;
do $$
begin
  assert (select array_agg(i.name order by i.name) from ai_gateway_private.requests r join _ids i on i.id = r.request_id)
    = array['closed_new', 'open_old', 'pending_old', 'released_new', 'succeeded_new'],
    '(b) AI rows left: ' || (select string_agg(i.name, ' ' order by i.name) from ai_gateway_private.requests r join _ids i on i.id = r.request_id);
  assert not exists (select 1 from ai_gateway_private.terminal_receipts), '(b) the receipt row stayed';
  assert not exists (select 1 from ai_gateway_private.manual_reviews), '(b) the review row stayed';
  assert (select array_agg(idempotency_key order by idempotency_key) from public.account_deletion_receipts)
    = array['receipt-done-new', 'receipt-late-end', 'receipt-open-new'], '(b) receipts left';
  assert (select array_agg(event_id) from public.webhook_events) = array['event-new'], '(b) store events left';
  assert (select array_agg(original_transaction_id order by original_transaction_id collate "C") from public.subscriptions)
    = array['expiry-new', 'google-lifetime-refunded', 'google-period-lifetime', 'google-product-lifetime', 'grace-new',
            'in-grace', 'lifetime', 'lifetime-cancelled', 'lifetime-expired', 'notified-new', 'on-hold', 'owned-old',
            'paused', 'period-lifetime', 'product-lifetime', 'running', 'updated-new'],
    '(b) purchases left: ' || (select string_agg(original_transaction_id, ' ' order by original_transaction_id collate "C")
                                 from public.subscriptions);
  assert (select array_agg(label order by label collate "C") from mcp_private.tokens)
    = array['early', 'ended', 'just-ended', 'kept', 'live', 'minutes-ago', 'recent-call', 'revoked-now'],
    '(b) tokens left: ' || (select string_agg(label, ' ' order by label collate "C") from mcp_private.tokens);
  assert (select array_agg(token_id order by token_id) from mcp_private.snapshots) = array[repeat('4', 32), repeat('8', 32)],
    '(b) snapshots left';
  assert (select array_agg(token_id order by token_id) from mcp_private.access_log)
         = array[repeat('2', 32), repeat('5', 32), repeat('a', 32)]
     and (select bool_and(at > now() - interval '90 days') from mcp_private.access_log), '(b) access log left';
end $$;
set local role service_role;

-- (d) Again: nothing more. (c) After: nothing overdue.
do $$
declare
  got jsonb;
begin
  got := public.purge_expired_server_records();
  assert got = '{"ai_requests": 0, "deletion_receipts": 0, "store_events": 0, "ownerless_purchases": 0, "mcp_access_log": 0, "mcp_snapshots": 0, "mcp_tokens": 0, "cron_run_details": 0, "used_trials": 0, "usage_marks": 0}'::jsonb,
    '(d) a repeat changed something: ' || got::text;
  assert (select sum(o.overdue) from public.server_records_overdue(interval '0') o) = 0, '(c) still overdue after the run';
end $$;

-- (b) The same with the clock moved on: what stayed by ten minutes goes once it is over.
-- The manual purge with a period ten minutes shorter stands for that.
do $$
begin
  assert public.ai_gateway_purge_expired_requests(interval '12 months' - interval '20 minutes') = 3,
    '(b) the three settled "new" rows go once they are over the limit';
  assert (select array_agg(i.name order by i.name) from ai_gateway_private.requests r join _ids i on i.id = r.request_id)
    = array['open_old', 'pending_old'], '(b) only open requests are left';
end $$;
reset role;

-- (e) The money did not move.
do $$
begin
  assert (select (m.used, m.unpaid, m.totals) =
                 ((select coalesce(sum(used_nano_usd), 0) from ai_gateway_private.spend_days),
                  (select coalesce(sum(unpaid_nano_usd), 0) from ai_gateway_private.spend_days),
                  (select (held_nano_usd, spent_nano_usd)::text from ai_gateway_private.totals where singleton))
            from _money m), '(e) the budget or the totals changed';
end $$;

-- (e) The same inside the running budget: a row of this month removed by the manual purge
-- (8 days) keeps its cost in the day and month of the budget.
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at)
values ('14000000-0000-4000-8000-000000000001', gen_random_uuid(), gen_random_uuid(), repeat('c', 64), gen_random_uuid(),
        'ask', '{}'::jsonb, 1000, 'succeeded', 700, now() - interval '9 days', now() - interval '9 days');
create temp table _budget on commit drop as
  select * from ai_gateway_private.spend_days;
set local role service_role;
do $$
begin
  assert public.ai_gateway_purge_expired_requests(interval '8 days') = 1, '(e) the row of nine days was not removed';
end $$;
reset role;
do $$
begin
  assert not exists (select * from _budget except select * from ai_gateway_private.spend_days)
     and not exists (select * from ai_gateway_private.spend_days except select * from _budget),
    '(e) a removed row took its cost out of the budget';
end $$;

-- (f) p95_ms: a call settled after 100 ms, a slow one that ran into its timeout after
-- 20 s and was closed later, and one that the closing settled: {100, 20000}.
delete from ai_gateway_private.requests;
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at, closed_at)
values
  ('14000000-0000-4000-8000-000000000001', gen_random_uuid(), gen_random_uuid(), repeat('d', 64), gen_random_uuid(),
   'ask', '{}'::jsonb, 1000, 'succeeded', 500, now() - interval '1 hour', now() - interval '1 hour' + interval '100 milliseconds', null),
  ('14000000-0000-4000-8000-000000000001', gen_random_uuid(), gen_random_uuid(), repeat('e', 64), gen_random_uuid(),
   'ask', '{}'::jsonb, 1000, 'uncertain', 1000, now() - interval '1 hour', now() - interval '1 hour' + interval '20 seconds',
   now() - interval '1 hour' + interval '10 minutes'),
  ('14000000-0000-4000-8000-000000000001', gen_random_uuid(), gen_random_uuid(), repeat('f', 64), gen_random_uuid(),
   'ask', '{}'::jsonb, 1000, 'released', 0, now() - interval '1 hour', now() - interval '1 hour' + interval '10 minutes 1 second',
   now() - interval '1 hour' + interval '10 minutes 1 second');
do $$
declare
  p numeric;
begin
  select s.p95_ms into p from public.admin_health_summary s where s.source = 'ai_gateway' and s.window_label = '24h';
  -- 100 + 0.95 * (20000 - 100)
  assert p = 19005.0, '(f) p95_ms: ' || coalesce(p::text, 'null');
end $$;

rollback;
