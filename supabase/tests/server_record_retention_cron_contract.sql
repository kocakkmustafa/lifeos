-- L2-140: the hourly job of 20261223170000 prunes the run log of pg_cron (cron.job_run_details)
-- after 30 days, but never the newest run nor the newest successful run of a job: the job
-- alarms read both (20261223100000). Synthetic rows of job ids no real job has, disposable
-- LOCAL database; everything is ROLLED BACK. Where pg_cron is missing, a stand-in table with
-- the columns the job reads is created inside the transaction.
-- tool/ci_local_extra.sh finds supabase/tests/*.sql itself.
--
-- Measured:
--   (a) both sides of the 30 days, ten minutes apart, counted from the end of a run, else
--       from its start;
--   (b) the newest run of a job stays at any age, also one that is still running, and so
--       does its newest successful run;
--   (c) the count of overdue rows sees what the job will take, and nothing after it;
--   (d) a batch of one takes the oldest; a repeat changes nothing;
--   (e) the overdue alarm waits the time of its rule after watched_since;
--   (f) without the right to delete in the run log the job answers null and goes on.
\set ON_ERROR_STOP on
begin;

do $$
begin
  if pg_catalog.to_regclass('cron.job_run_details') is null then
    create schema if not exists cron;
    create table cron.job_run_details (
      jobid bigint, runid bigserial primary key, command text, status text,
      start_time timestamptz, end_time timestamptz);
  end if;
end $$;
-- Only the rows of this file count (rolled back with the rest).
delete from cron.job_run_details where true;

create temp table _runs (label text primary key, jobid bigint not null, status text not null,
  start_ago interval not null, end_ago interval, ord integer not null) on commit drop;
insert into _runs values
  -- one job that runs: two old runs go, the one ten minutes inside the 30 days stays
  ('j1-old',      9140001, 'succeeded', interval '40 days 1 minute', interval '40 days', 1),
  ('j1-over',     9140001, 'succeeded', interval '30 days 11 minutes', interval '30 days 10 minutes', 2),
  ('j1-inside',   9140001, 'succeeded', interval '30 days' - interval '9 minutes', interval '30 days' - interval '10 minutes', 3),
  ('j1-newest',   9140001, 'succeeded', interval '61 minutes', interval '1 hour', 4),
  -- a job that stopped long ago: its newest run failed, its newest success is older; both stay
  ('j2-success',  9140002, 'succeeded', interval '60 days 1 minute', interval '60 days', 5),
  ('j2-newest',   9140002, 'failed', interval '50 days 1 minute', interval '50 days', 6),
  -- an old run a crash left open (no end, counted from its start) goes; the newest run stays
  ('j3-open',     9140003, 'running', interval '45 days', null, 7),
  ('j3-newest',   9140003, 'failed', interval '35 days 1 minute', interval '35 days', 8),
  -- the only run of a job, still running after 40 days: the stuck alarm reads it, it stays
  ('j4-running',  9140004, 'running', interval '40 days', null, 9);
-- The run ids are given: the default of the real table draws from pg_cron's own sequence
-- (cron.runid_seq), on which the hosted stack grants postgres nothing; neither the job nor its
-- count draws a run id, so the test grants no right the real schema lacks.
insert into cron.job_run_details (jobid, runid, command, status, start_time, end_time)
select r.jobid, 914000000 + r.ord, r.label, r.status, now() - r.start_ago, now() - r.end_ago from _runs r order by r.ord;

-- (e) The alarm on overdue rows waits the time of its rule after it began to watch: rows that
--     were overdue before the first run of the job are its first work, not an alarm.
do $$
declare
  r ops_private.rules;
  m record;
begin
  select * into r from ops_private.rules where kind = 'retention_overdue' and subject = 'server-records';
  assert r.active and r.limit_time = interval '3 hours', '(e) rule: ' || r::text;
  r.watched_since := now() - r.limit_time + interval '1 minute';
  select * into m from ops_private.measure(r);
  assert not m.firing, '(e) alarm before the job had its time';
  r.watched_since := now() - r.limit_time - interval '1 minute';
  select * into m from ops_private.measure(r);
  -- j1-old and j3-open are more than three hours past their 30 days.
  assert m.firing and m.amount >= 2, '(e) no alarm once the time is over: ' || m::text;
end $$;

-- (f) Where the owner of the job may not delete in the run log, the other kinds still go:
--     the answer says null for the log and its rows stay. A trigger raises the error the
--     missing right would raise.
create function public.l2140_refuse_for_test() returns trigger language plpgsql as $f$
begin
  raise exception 'refused for the test' using errcode = 'insufficient_privilege';
end $f$;
create trigger l2140_refuse before delete on cron.job_run_details
  for each row execute function public.l2140_refuse_for_test();
set local role service_role;
do $$
declare
  got jsonb;
begin
  got := public.purge_expired_server_records(1);
  assert got ? 'cron_run_details' and got -> 'cron_run_details' = 'null'::jsonb, '(f) answer: ' || got::text;
  assert jsonb_typeof(got -> 'ai_requests') = 'number', '(f) the other kinds stopped: ' || got::text;
end $$;
reset role;
drop trigger l2140_refuse on cron.job_run_details;
do $$
begin
  assert (select count(*) from cron.job_run_details where jobid between 9140001 and 9140004) = 9, '(f) rows went';
end $$;

set local role service_role;
do $$
declare
  got text;
begin
  select o.overdue::text into got from public.server_records_overdue(interval '0') o where o.kind = 'cron_run_details';
  assert got = '3', '(c) overdue before: ' || got;
  -- ten minutes late is not late with a grace of an hour
  select o.overdue::text into got from public.server_records_overdue(interval '1 hour') o where o.kind = 'cron_run_details';
  assert got = '2', '(c) overdue with an hour of grace: ' || got;
end $$;

do $$
declare
  got jsonb;
begin
  got := public.purge_expired_server_records(1);
  assert got -> 'cron_run_details' = '1'::jsonb, '(d) batch of one: ' || got::text;
end $$;
reset role;
do $$
begin
  assert not exists (select 1 from cron.job_run_details where command = 'j3-open'), '(d) the oldest went first';
end $$;
set local role service_role;

do $$
declare
  got jsonb;
begin
  got := public.purge_expired_server_records();
  assert got -> 'cron_run_details' = '2'::jsonb, '(a) second run: ' || got::text;
  got := public.purge_expired_server_records();
  assert got -> 'cron_run_details' = '0'::jsonb, '(d) a repeat changed something: ' || got::text;
  assert (select o.overdue from public.server_records_overdue(interval '0') o where o.kind = 'cron_run_details') = 0,
    '(c) still overdue after the run';
end $$;
reset role;

do $$
begin
  assert (select array_agg(command order by command collate "C") from cron.job_run_details where jobid between 9140001 and 9140004)
    = array['j1-inside', 'j1-newest', 'j2-newest', 'j2-success', 'j3-newest', 'j4-running'],
    '(a)(b) runs left: ' || (select string_agg(command, ' ' order by command collate "C")
                               from cron.job_run_details where jobid between 9140001 and 9140004);
end $$;

rollback;
