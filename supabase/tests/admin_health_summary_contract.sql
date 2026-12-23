-- LIFE-029: public.admin_health_summary sozlesmesi. Sentetik veri, tek kullanimlik
-- YEREL veritabani; her sey ROLLBACK edilir. 20261214000000 gerekir.
-- tool/rls_contract_check.sh ve tool/ci_local_extra.sh supabase/tests/*.sql'i kendisi bulur.
\set ON_ERROR_STOP on
begin;

-- (a) Ayricaliklar: anon/authenticated hicbir sey; service_role yalniz select.
do $$
declare r text; p text;
begin
  foreach r in array array['anon','authenticated'] loop
    foreach p in array array['select','insert','update','delete','truncate','references','trigger'] loop
      assert not has_table_privilege(r, 'public.admin_health_summary', p),
        '(a) ' || r || ' must not hold ' || p;
    end loop;
    assert not has_any_column_privilege(r, 'public.admin_health_summary', 'select'),
      '(a) ' || r || ' must not hold any column select';
  end loop;
  assert has_table_privilege('service_role', 'public.admin_health_summary', 'select'),
    '(a) service_role must select';
  foreach p in array array['insert','update','delete','truncate','references','trigger'] loop
    assert not has_table_privilege('service_role', 'public.admin_health_summary', p),
      '(a) service_role must hold only select, not ' || p;
  end loop;
end $$;

-- (b) anon ve authenticated okuyamaz: 42501.
set local role anon;
do $$
begin
  begin
    perform * from public.admin_health_summary;
    raise exception '(b) anon read accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

set local role authenticated;
do $$
begin
  begin
    perform * from public.admin_health_summary;
    raise exception '(b) authenticated read accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;

-- (d) Kisisel veri kolonu yok.
do $$
begin
  assert not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'admin_health_summary'
      and column_name in ('user_id','token_id','request_id','digest','session_id','lease')),
    '(d) personal/identifying column exposed';
  assert (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name = 'admin_health_summary') = 10,
    '(d) unexpected column set';
end $$;

-- (c) Sentetik veri.
delete from ai_gateway_private.requests;
delete from mcp_private.access_log;
insert into auth.users(id, email) values
  ('02900000-0000-4000-8000-000000000001', 'l029@example.test');
update ai_gateway_private.policy set total_budget_nano_usd = 1000000 where singleton;
update ai_gateway_private.totals set spent_nano_usd = 300000, held_nano_usd = 100000 where singleton;

-- ai_gateway (olusturma = now() - x; sure = settled_at - created_at):
--  A succeeded 100 ms -10 dk · B succeeded 200 ms -2 sa · C succeeded 300 ms -3 sa
--  D uncertain 400 ms -4 sa (5xx) · E pending -90 dk · F succeeded 9999 ms -30 sa (disarida)
insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
  task, billing_snapshot, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at) values
  ('02900000-0000-4000-8000-000000000001','02900000-0000-4000-8000-0000000000a1','02900000-0000-4000-8000-0000000000b1',
    repeat('a',64), gen_random_uuid(), 'ask', '{}'::jsonb, 1000, 'succeeded', 500,
    now() - interval '10 minutes', now() - interval '10 minutes' + interval '100 milliseconds'),
  ('02900000-0000-4000-8000-000000000001','02900000-0000-4000-8000-0000000000a2','02900000-0000-4000-8000-0000000000b1',
    repeat('b',64), gen_random_uuid(), 'ask', '{}'::jsonb, 1000, 'succeeded', 500,
    now() - interval '2 hours', now() - interval '2 hours' + interval '200 milliseconds'),
  ('02900000-0000-4000-8000-000000000001','02900000-0000-4000-8000-0000000000a3','02900000-0000-4000-8000-0000000000b1',
    repeat('c',64), gen_random_uuid(), 'ask', '{}'::jsonb, 1000, 'succeeded', 500,
    now() - interval '3 hours', now() - interval '3 hours' + interval '300 milliseconds'),
  ('02900000-0000-4000-8000-000000000001','02900000-0000-4000-8000-0000000000a4','02900000-0000-4000-8000-0000000000b1',
    repeat('d',64), gen_random_uuid(), 'ask', '{}'::jsonb, 1000, 'uncertain', 1000,
    now() - interval '4 hours', now() - interval '4 hours' + interval '400 milliseconds'),
  ('02900000-0000-4000-8000-000000000001','02900000-0000-4000-8000-0000000000a5','02900000-0000-4000-8000-0000000000b1',
    repeat('e',64), gen_random_uuid(), 'ask', '{}'::jsonb, 1000, 'pending', null,
    now() - interval '90 minutes', null),
  ('02900000-0000-4000-8000-000000000001','02900000-0000-4000-8000-0000000000a6','02900000-0000-4000-8000-0000000000b1',
    repeat('f',64), gen_random_uuid(), 'ask', '{}'::jsonb, 1000, 'succeeded', 500,
    now() - interval '30 hours', now() - interval '30 hours' + interval '9999 milliseconds');

-- mcp: 3 ok (2 son 1 saatte, 1 -5 sa) + 1 denied + 1 rate_limited + 1 error (24 saat icinde)
-- + 1 ok -30 sa (disarida).
-- Kapali kayit: acik olani onay ister (L2-166), burada yalniz gunluk sayilir.
insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at, revoked_at) values
  (repeat('a',32), '02900000-0000-4000-8000-000000000001', repeat('0',64), array['life'], 'l029',
   now() + interval '7 days', now());
insert into mcp_private.access_log(token_id, at, tool, outcome) values
  (repeat('a',32), now() - interval '10 minutes', 't', 'ok'),
  (repeat('a',32), now() - interval '20 minutes', 't', 'ok'),
  (repeat('a',32), now() - interval '5 hours', 't', 'ok'),
  (repeat('a',32), now() - interval '2 hours', 't', 'denied'),
  (repeat('a',32), now() - interval '3 hours', 't', 'rate_limited'),
  (repeat('a',32), now() - interval '4 hours', 't', 'error'),
  (repeat('a',32), now() - interval '30 hours', 't', 'ok');

set local role service_role;
do $$
declare s record;
begin
  assert (select count(*) from public.admin_health_summary) = 4, '(c) expect 4 rows (2 sources x 2 windows)';

  -- mcp 24h: total 6, ok 3, 403=1, 429=1, 5xx=1; hata = denied+rate_limited+error -> 3/6 = 0.5
  select * into s from public.admin_health_summary where source = 'mcp' and window_label = '24h';
  assert s.total = 6 and s.ok_count = 3, '(c) mcp 24h total/ok: ' || s::text;
  assert s.denied_403 = 1 and s.rate_limited_429 = 1 and s.server_error_5xx = 1, '(c) mcp 24h breakdown: ' || s::text;
  assert s.error_rate = 0.5, '(c) mcp 24h error_rate: ' || s::text;
  assert s.p95_ms is null and s.remaining_budget_nano_usd is null, '(c) mcp p95/budget must be NULL: ' || s::text;

  -- mcp 1h: yalniz 2 ok
  select * into s from public.admin_health_summary where source = 'mcp' and window_label = '1h';
  assert s.total = 2 and s.ok_count = 2 and s.denied_403 = 0 and s.rate_limited_429 = 0
    and s.server_error_5xx = 0 and s.error_rate = 0, '(c) mcp 1h: ' || s::text;

  -- ai_gateway 24h: total 5 (pending dahil, 30 sa'lik disarida), ok 3, 5xx 1 (uncertain);
  -- 403/429 NULL (0 degil); error_rate 1/5 = 0.2;
  -- p95 {100,200,300,400}: konum 0.95*3 = 2.85 -> 300 + 0.85*100 = 385.0 ms (pending sure disi);
  -- kalan butce 1000000 - 300000 - 100000 = 600000.
  select * into s from public.admin_health_summary where source = 'ai_gateway' and window_label = '24h';
  assert s.total = 5 and s.ok_count = 3 and s.server_error_5xx = 1, '(c) ai 24h counts: ' || s::text;
  assert s.denied_403 is null and s.rate_limited_429 is null, '(c) ai 403/429 must be NULL: ' || s::text;
  assert s.error_rate = 0.2, '(c) ai 24h error_rate: ' || s::text;
  assert s.p95_ms = 385.0, '(c) ai 24h p95: ' || s::text;
  assert s.remaining_budget_nano_usd = 600000, '(c) ai budget: ' || s::text;

  -- ai_gateway 1h: yalniz A (100 ms)
  select * into s from public.admin_health_summary where source = 'ai_gateway' and window_label = '1h';
  assert s.total = 1 and s.ok_count = 1 and s.server_error_5xx = 0 and s.error_rate = 0
    and s.p95_ms = 100.0 and s.remaining_budget_nano_usd = 600000, '(c) ai 1h: ' || s::text;
end $$;
reset role;

-- Bos pencere: total = 0 -> error_rate NULL; butce NULL ise kalan NULL.
delete from mcp_private.access_log;
delete from ai_gateway_private.requests;
update ai_gateway_private.policy set total_budget_nano_usd = null, enabled = false where singleton;
set local role service_role;
do $$
declare s record;
begin
  select * into s from public.admin_health_summary where source = 'mcp' and window_label = '24h';
  assert s.total = 0 and s.error_rate is null, '(c) empty mcp: ' || s::text;
  select * into s from public.admin_health_summary where source = 'ai_gateway' and window_label = '24h';
  assert s.total = 0 and s.error_rate is null and s.p95_ms is null
    and s.remaining_budget_nano_usd is null, '(c) empty ai / null budget: ' || s::text;
end $$;
reset role;

rollback;
