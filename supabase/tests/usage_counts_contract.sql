-- L2-220a usage counts contract: a mark of the first month is kept only with the
-- account's own current consent, goes at once when it is taken back, with the
-- account and after 90 days; the report shows no number about fewer than 10. Synthetic rows
-- on a disposable LOCAL database only; everything ends in ROLLBACK.
\set ON_ERROR_STOP on
begin;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
alter default privileges for role postgres grant execute on functions to public;

insert into auth.users(id, email, created_at, is_anonymous) values
  ('a2200000-0000-4000-8000-000000000001', 'count-a@example.test', now(), false),
  ('a2200000-0000-4000-8000-000000000002', 'count-b@example.test', now(), false),
  ('a2200000-0000-4000-8000-000000000003', null, now(), true);

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.decide(granted boolean, version text, ago interval) returns void language sql as $$
  select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object(
    'purpose', 'usage_count', 'granted', granted, 'textVersion', version, 'scopeVersion', 1,
    'scope', '[]'::jsonb, 'decidedAt', now() - ago)));
$$;
create function pg_temp.mark(event text, week date) returns text language sql as $$
  select public.usage_mark(auth.uid(), event, week);
$$;
-- The error a call raises, or 'ok'.
create function pg_temp.refused(account uuid, event text, week date) returns text language plpgsql as $$
begin
  perform public.usage_mark(account, event, week);
  return 'ok';
exception when others then return sqlerrm;
end $$;
-- Monday of this week, by the server's day (UTC).
create function pg_temp.monday(weeks_back integer default 0) returns date language sql as $$
  select (date_trunc('week', (now() at time zone 'UTC')::date) - weeks_back * interval '7 days')::date;
$$;
create function pg_temp.marks(uid uuid) returns bigint language sql as $$
  select count(*) from ai_gateway_private.usage_marks where user_id = uid;
$$;

-- (a) Rights: only a signed-in account may send a mark; nobody reads the table or the report.
do $$
declare r text;
begin
  assert has_function_privilege('authenticated', 'public.usage_mark(uuid,text,date)', 'EXECUTE'), '(a) account';
  foreach r in array array['anon', 'service_role'] loop
    assert not has_function_privilege(r, 'public.usage_mark(uuid,text,date)', 'EXECUTE'), '(a) mark: ' || r;
  end loop;
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    assert not has_table_privilege(r, 'ai_gateway_private.usage_marks', 'select,insert,update,delete'), '(a) table: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.usage_first_month(date)', 'EXECUTE'), '(a) report: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.usage_mark_fits(text,date,date)', 'EXECUTE'), '(a) days: ' || r;
    assert not has_function_privilege(r, 'ai_gateway_private.usage_marks_follow_consent()', 'EXECUTE'), '(a) trigger: ' || r;
  end loop;
  -- Only the four marks, nothing besides the account, the week and the arrival.
  assert (select array_agg(attname::text order by attnum) from pg_attribute
           where attrelid = 'ai_gateway_private.usage_marks'::regclass and attnum > 0 and not attisdropped)
         = array['user_id', 'event', 'cohort_week', 'recorded_at'], '(a) columns';
end $$;

-- (b) No consent, another purpose, an old text: nothing is kept.
select pg_temp.as_user('a2200000-0000-4000-8000-000000000001');
set local role authenticated;
do $$ begin
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'consent_required', '(b) without consent';
  perform public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object(
    'purpose', 'crash_report', 'granted', true, 'textVersion', 'crash-v1', 'scopeVersion', 1,
    'scope', '[]'::jsonb, 'decidedAt', now() - interval '3 days')));
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'consent_required', '(b) another purpose opened it';
  perform pg_temp.decide(true, 'usage-v0', '2 days');
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'consent_required', '(b) an older text opened it';
end $$;
reset role;
do $$ begin
  assert pg_temp.marks('a2200000-0000-4000-8000-000000000001') = 0, '(b) a refused mark left a row';
end $$;

-- (c) With consent: each mark once, in order, never before its day; only for the own account.
select pg_temp.as_user('a2200000-0000-4000-8000-000000000001');
set local role authenticated;
do $$ begin
  perform pg_temp.decide(true, 'usage-v1', '1 day');
  assert pg_temp.mark('day_1', pg_temp.monday(1)) = 'no_first_entry', '(c) a return without a first entry';
  assert pg_temp.mark('first_entry', pg_temp.monday(1)) = 'counted', '(c) first entry';
  assert pg_temp.mark('first_entry', pg_temp.monday(1)) = 'already', '(c) sent again';
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'already', '(c) another phone';
  assert pg_temp.mark('day_1', pg_temp.monday(1)) = 'counted', '(c) day 1';
  assert pg_temp.mark('day_7', pg_temp.monday(2)) = 'no_first_entry', '(c) another week';
  assert pg_temp.mark('day_30', pg_temp.monday(1)) = 'too_early', '(c) day 30 a week after';
  assert pg_temp.refused('a2200000-0000-4000-8000-000000000002', 'day_7', pg_temp.monday(1)) = 'wrong_account',
    '(c) another account';
  assert pg_temp.refused(auth.uid(), 'day_2', pg_temp.monday(1)) = 'invalid_mark', '(c) unknown mark';
  assert pg_temp.refused(auth.uid(), 'day_7', pg_temp.monday(1) + 1) = 'invalid_mark', '(c) not a Monday';
  assert pg_temp.refused(auth.uid(), 'day_7', pg_temp.monday(11)) = 'invalid_mark', '(c) too old';
  assert pg_temp.refused(auth.uid(), 'day_7', pg_temp.monday(-2)) = 'invalid_mark', '(c) two weeks ahead';
  assert pg_temp.refused(auth.uid(), 'day_7', null) = 'invalid_mark', '(c) no week';
end $$;
-- A sign-in without an address (a guest) sends nothing.
select pg_temp.as_user('a2200000-0000-4000-8000-000000000003');
do $$ begin
  assert pg_temp.refused('a2200000-0000-4000-8000-000000000003', 'first_entry', pg_temp.monday())
    = 'not_authenticated', '(c) guest';
end $$;
reset role;
do $$ begin
  assert pg_temp.marks('a2200000-0000-4000-8000-000000000001') = 2, '(c) two marks';
  assert (select count(*) from ai_gateway_private.usage_marks
           where user_id = 'a2200000-0000-4000-8000-000000000001' and cohort_week = pg_temp.monday(1)) = 2,
    '(c) the week of the first entry';
  assert (select bool_and(recorded_at = date_trunc('day', now(), 'UTC')) from ai_gateway_private.usage_marks),
    '(c) the arrival has a time of day';
end $$;
-- The days, on fixed dates (2027-01-11 is a Monday): a phone a day ahead of us or behind us
-- is taken, one day more is not.
do $$
declare
  c record;
  week constant date := '2027-01-11';
begin
  for c in select * from (values
    ('first_entry', week - 1, 'fits'), ('first_entry', week - 2, 'invalid_mark'),
    ('first_entry', week - 8, 'invalid_mark'), ('first_entry', week + 57, 'fits'),
    ('first_entry', week + 58, 'invalid_mark'), ('day_1', week, 'fits'), ('day_1', week - 1, 'too_early'),
    ('day_7', week + 6, 'fits'), ('day_7', week + 5, 'too_early'),
    ('day_30', week + 29, 'fits'), ('day_30', week + 28, 'too_early')) v(event, today, expected)
  loop
    assert ai_gateway_private.usage_mark_fits(c.event, week, c.today) = c.expected,
      '(c) days: ' || c.event || ' on ' || c.today;
  end loop;
end $$;

-- An account older than the week before its first entry is no new person.
set local timezone = 'UTC';
insert into auth.users(id, email, created_at, is_anonymous) values
  ('a2200000-0000-4000-8000-000000000005', 'count-e@example.test', pg_temp.monday(1) - interval '1 minute', false),
  ('a2200000-0000-4000-8000-000000000006', 'count-f@example.test', pg_temp.monday(1), false);
create function pg_temp.first_of(uid uuid) returns text language plpgsql as $$
begin
  perform pg_temp.as_user(uid);
  perform pg_temp.decide(true, 'usage-v1', '1 hour');
  return pg_temp.mark('first_entry', pg_temp.monday());
end $$;
do $$ begin
  assert pg_temp.first_of('a2200000-0000-4000-8000-000000000005') = 'not_new', '(c) an old account';
  assert pg_temp.first_of('a2200000-0000-4000-8000-000000000006') = 'counted', '(c) an account of the week before';
end $$;
delete from auth.users where id in
  ('a2200000-0000-4000-8000-000000000005', 'a2200000-0000-4000-8000-000000000006');

-- (d) Taken back: the marks go in the same call, and nothing is kept afterwards. A grant of
--     another account changes nothing for this one.
select pg_temp.as_user('a2200000-0000-4000-8000-000000000002');
set local role authenticated;
do $$ begin
  perform pg_temp.decide(true, 'usage-v1', '1 day');
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'counted', '(d) b counted';
end $$;
select pg_temp.as_user('a2200000-0000-4000-8000-000000000001');
do $$ begin
  perform pg_temp.decide(false, 'usage-v1', '1 hour');
end $$;
reset role;
do $$ begin
  assert pg_temp.marks('a2200000-0000-4000-8000-000000000001') = 0, '(d) withdrawal kept marks';
  assert pg_temp.marks('a2200000-0000-4000-8000-000000000002') = 1, '(d) another account lost its mark';
end $$;
select pg_temp.as_user('a2200000-0000-4000-8000-000000000001');
set local role authenticated;
do $$ begin
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'consent_required', '(d) after the withdrawal';
  -- A grant an old phone sends late does not undo the newer withdrawal.
  perform pg_temp.decide(true, 'usage-v1', '2 hours');
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'consent_required', '(d) late grant';
  -- Nor does a new consent afterwards: this account is not counted again.
  perform pg_temp.decide(true, 'usage-v1', '1 minute');
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'consent_required', '(d) a new consent after it';
end $$;
reset role;

-- A withdrawal and a new consent that reach us in one call: the marks go all the same.
insert into auth.users(id, email, created_at, is_anonymous) values
  ('a2200000-0000-4000-8000-000000000007', 'count-g@example.test', now(), false);
select pg_temp.as_user('a2200000-0000-4000-8000-000000000007');
set local role authenticated;
do $$ begin
  perform pg_temp.decide(true, 'usage-v1', '3 hours');
  assert pg_temp.mark('first_entry', pg_temp.monday()) = 'counted', '(d) g counted';
  perform public.consent_record(auth.uid(), jsonb_build_array(
    jsonb_build_object('purpose', 'usage_count', 'granted', false, 'textVersion', 'usage-v1',
      'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - interval '2 hours'),
    jsonb_build_object('purpose', 'usage_count', 'granted', true, 'textVersion', 'usage-v1',
      'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - interval '1 hour')));
end $$;
reset role;
do $$ begin
  assert pg_temp.marks('a2200000-0000-4000-8000-000000000007') = 0, '(d) off and on in one call kept marks';
end $$;
delete from auth.users where id in
  ('a2200000-0000-4000-8000-000000000001', 'a2200000-0000-4000-8000-000000000007');

-- (e) The account removed: its marks go with it.
delete from auth.users where id = 'a2200000-0000-4000-8000-000000000002';
do $$ begin
  assert pg_temp.marks('a2200000-0000-4000-8000-000000000002') = 0, '(e) removal kept marks';
end $$;

-- (f) 90 days from arrival, removed by the hourly job, not a day before.
insert into auth.users(id, email, created_at, is_anonymous) values
  ('a2200000-0000-4000-8000-000000000004', 'count-d@example.test', now(), false);
insert into ai_gateway_private.usage_marks(user_id, event, cohort_week, recorded_at) values
  ('a2200000-0000-4000-8000-000000000004', 'first_entry', pg_temp.monday(14), date_trunc('day', now(), 'UTC') - interval '89 days'),
  ('a2200000-0000-4000-8000-000000000004', 'day_1', pg_temp.monday(14), date_trunc('day', now(), 'UTC') - interval '91 days');
do $$
declare got jsonb;
begin
  assert (select o.overdue from public.server_records_overdue(interval '0') o where o.kind = 'usage_marks') = 1,
    '(f) overdue';
  got := public.purge_expired_server_records();
  assert (got ->> 'usage_marks')::int = 1, '(f) the job: ' || got::text;
  assert (select array_agg(event) from ai_gateway_private.usage_marks
           where user_id = 'a2200000-0000-4000-8000-000000000004') = array['first_entry'], '(f) the younger one stays';
  assert (select o.overdue from public.server_records_overdue(interval '0') o where o.kind = 'usage_marks') = 0,
    '(f) overdue after the job';
end $$;
delete from ai_gateway_private.usage_marks;

-- (g) The report on invented data (people in the week, then day 1 / 7 / 30):
--   nine weeks back:  30, then 20 / 9 (too few came) / 21 (too few did not)
--   ten weeks back:   9 people, one under the limit: nothing of it is shown
--   this week:        12 people, still open
--   agreed: 51 accounts with consent on, 1 that took it back
insert into auth.users(id, email, created_at, is_anonymous)
select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, null, now(), false
  from generate_series(1, 52) n;
insert into ai_gateway_private.consent_decisions(user_id, purpose, granted, text_version, scope_version, decided_at)
select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, 'usage_count', true, 'usage-v1', 1,
       now() - interval '80 days'
  from generate_series(1, 52) n;
insert into ai_gateway_private.consent_decisions(user_id, purpose, granted, text_version, scope_version, decided_at)
values ('a2200000-0000-4000-8001-000000000052', 'usage_count', false, 'usage-v1', 1, now() - interval '1 day');
insert into ai_gateway_private.usage_marks(user_id, event, cohort_week)
select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, e.event, pg_temp.monday(9)
  from generate_series(1, 30) n
  cross join (values ('first_entry', 30), ('day_1', 20), ('day_7', 9), ('day_30', 21)) e(event, upto)
 where n <= e.upto;
insert into ai_gateway_private.usage_marks(user_id, event, cohort_week)
select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, 'first_entry', pg_temp.monday(10)
  from generate_series(31, 39) n;
insert into ai_gateway_private.usage_marks(user_id, event, cohort_week)
select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, 'first_entry', pg_temp.monday()
  from generate_series(40, 51) n;
do $$
declare
  got text;
  whole constant text := '30|20|day 7 small group; day 30 small group';
begin
  select string_agg(concat_ws('|', r.line, (r.cohort_week - pg_temp.monday()) / 7, r.people, r.day_1, r.day_7,
                              r.day_30, r.note), E'\n' order by r.line, r.cohort_week)
    into got from ai_gateway_private.usage_first_month() r;
  assert got = concat_ws(E'\n',
    'agreed|51|asked is not counted; includes phones that never count',
    'cohort|-10|small group',
    'cohort|-9|' || whole,
    'cohort|0|week still open'), E'(g) report:\n' || got;
  -- Final from day 58 after its Monday, over from day 89; not a day before or after.
  select string_agg(concat_ws('|', d.day, r.people, r.day_1, r.day_7, r.day_30, r.note), E'\n' order by d.day)
    into got from (values (57), (58), (88), (89)) d(day)
    cross join lateral ai_gateway_private.usage_first_month(pg_temp.monday(9) + d.day) r
   where r.cohort_week = pg_temp.monday(9);
  assert got = concat_ws(E'\n', '57|week still open', '58|' || whole, '88|' || whole, '89|over'),
    E'(g) days:\n' || got;
  -- The earliest arrival (a phone a day ahead of us) is still there on day 88, gone on day 89.
  assert (pg_temp.monday(9) - 1) + public.server_record_period('usage_marks') > pg_temp.monday(9) + 88,
    '(g) a shown week has lost marks';
  assert (pg_temp.monday(9) - 1) + public.server_record_period('usage_marks') = pg_temp.monday(9) + 89, '(g) over too late';
end $$;
-- The other limits of a return, on the same 30 people: 9 on day 1, 21 on day 7, 9 on day 30; then 21 on day 1.
delete from ai_gateway_private.usage_marks where event <> 'first_entry';
insert into ai_gateway_private.usage_marks(user_id, event, cohort_week)
select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, e.event, pg_temp.monday(9)
  from generate_series(1, 30) n
  cross join (values ('day_1', 9), ('day_7', 21), ('day_30', 9)) e(event, upto)
 where n <= e.upto;
create function pg_temp.week_line() returns text language sql as $$
  select concat_ws('|', r.people, r.day_1, r.day_7, r.day_30, r.note)
    from ai_gateway_private.usage_first_month() r where r.cohort_week = pg_temp.monday(9);
$$;
create function pg_temp.agreed_line() returns text language sql as $$
  select concat_ws('|', r.people, r.note) from ai_gateway_private.usage_first_month() r where r.line = 'agreed';
$$;
do $$
declare
  none constant text := '30|day 1 small group; day 7 small group; day 30 small group';
begin
  assert pg_temp.week_line() = none, '(g) limits: ' || pg_temp.week_line();
  insert into ai_gateway_private.usage_marks(user_id, event, cohort_week)
  select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, 'day_1', pg_temp.monday(9)
    from generate_series(10, 21) n;
  assert pg_temp.week_line() = none, '(g) too few did not come back: ' || pg_temp.week_line();
  -- Agreed less the week shown (30) would tell of 9 people: left out; of 10: said.
  insert into ai_gateway_private.consent_decisions(user_id, purpose, granted, text_version, scope_version, decided_at)
  select ('a2200000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid, 'usage_count', false, 'usage-v1', 1,
         now() - interval '1 day' from generate_series(41, 51) n;
  assert pg_temp.agreed_line() = '40|asked is not counted; includes phones that never count',
    '(g) agreed 40: ' || pg_temp.agreed_line();
  insert into ai_gateway_private.consent_decisions(user_id, purpose, granted, text_version, scope_version, decided_at)
  values ('a2200000-0000-4000-8001-000000000040', 'usage_count', false, 'usage-v1', 1, now() - interval '1 day');
  assert pg_temp.agreed_line() = 'small group; asked is not counted; includes phones that never count',
    '(g) agreed 39: ' || pg_temp.agreed_line();
end $$;

rollback;
