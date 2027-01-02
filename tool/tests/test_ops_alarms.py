#!/usr/bin/env python3
"""L2-148: every alarm is tried by making its fault happen, on a throwaway database.

pg_cron, pg_net and the store for secrets are stand-ins with the columns that are used. Time passes by
moving every stored time back (`later`), because now() cannot be set.
"""
import contextlib
import importlib.util
import json
import pathlib
import re
import subprocess
import time
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

VERSION = "20261223100000"
BACK = ROOT / f"supabase/rollbacks/{VERSION}_ops_alarms.sql"
SAMPLE = ROOT / "supabase/functions/ops-alarm/testdata/take.json"
MARK = "MARKED-PERSON"
USER = "a1480000-0000-4000-8000-000000000001"
KEY = "k" * 40
LATER_JOB = "ai-gateway-close-open-requests"
JOBS = ("redrive-failed-subscription-writes", "purge-sync-pairing-sessions", "ops-alarm-check", LATER_JOB)

PLATFORM = """
create schema cron;
create table cron.job (jobid bigint generated always as identity primary key, jobname text unique, schedule text,
  command text, username text default 'postgres', active boolean default true);
create table cron.job_run_details (jobid bigint, runid bigint generated always as identity primary key, command text,
  status text, return_message text, start_time timestamptz, end_time timestamptz);
create function cron.schedule(text, text, text) returns bigint language sql as
  $$ insert into cron.job (jobname, schedule, command) values ($1, $2, $3) returning jobid $$;
create function cron.unschedule(text) returns boolean language sql as
  $$ delete from cron.job where jobname = $1 returning true $$;
create schema vault;
create table vault.decrypted_secrets (name text, decrypted_secret text);
create schema net;
create table net.calls (url text, body jsonb, headers jsonb, timeout int);
create function net.http_post(url text, body jsonb default '{}', params jsonb default '{}',
  headers jsonb default '{}', timeout_milliseconds int default 2000) returns bigint language sql as
  $$ insert into net.calls values (url, body, headers, timeout_milliseconds); select 1::bigint $$;
"""


class Alarms(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tools = replay.server_tools()
        if cls.tools is None:
            raise unittest.SkipTest("no Postgres server tools")
        cls.cluster = replay.Replay(cls.tools)
        db = cls.cluster.__enter__()
        try:
            db.migrate(until=VERSION)
            db.migrate(after="20261223130000", until="20261223140000")  # the rules of LATER_JOB
            db.sql(PLATFORM)
            for job in JOBS:
                db.sql(f"select cron.schedule('{job}', '*/5 * * * *', 'select 1')")
            db.sql(f"insert into auth.users (id, email) values ('{USER}', '{MARK}@example.invalid')")
            db.sql("select ops_private.watch_budget(10, 100); select ops_private.accept_rights()")
            # Each test starts from a copy of this state.
            subprocess.run([str(cls.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "template1",
                            "-c", "create database start template postgres"], env=db.env, check=True, capture_output=True)
        except BaseException:
            cls.cluster.__exit__()
            raise

    @classmethod
    def tearDownClass(cls):
        cls.cluster.__exit__()

    def setUp(self):
        self.cluster.sql("create database one template start")
        self.ran(*JOBS)

    def tearDown(self):
        self.cluster.sql("drop database one with (force)")

    def command(self, text):
        return [str(self.tools / "psql"), "-X", "-q", "-At", "-h", str(self.cluster.dir), "-U", "postgres", "-d", "one",
                "-v", "ON_ERROR_STOP=1", "-c", text]

    def sql(self, text):
        done = subprocess.run(self.command(text), env=self.cluster.env, capture_output=True, text=True)
        if done.returncode:
            raise replay.Failed(done.stderr)
        return done.stdout.strip()

    def ran(self, *jobs):
        for job in jobs:
            self.sql("insert into cron.job_run_details (jobid, status, start_time, end_time)"
                     f" select jobid, 'succeeded', now(), now() from cron.job where jobname = '{job}'")

    def later(self, minutes, healthy=True):
        """`minutes` pass; with `healthy` the jobs and the backup go on as they should."""
        self.sql(f"""set session_replication_role = replica; do $$ declare c record; begin
          for c in select table_schema s, table_name t, string_agg(format('%1$I = %1$I - interval ''{minutes} minutes''',
                          column_name), ', ') as moves
                     from information_schema.columns
                     join information_schema.tables using (table_schema, table_name)
                    where table_type = 'BASE TABLE' and data_type = 'timestamp with time zone'
                      and (table_schema in ('ops_private', 'cron')
                          or (table_schema, table_name) = ('public', 'sync_pairing_sessions'))
                    group by 1, 2 loop
            execute format('update %I.%I set %s', c.s, c.t, c.moves);
          end loop; end $$""")
        if healthy:
            self.ran(*self.sql("select jobname from cron.job where active").split("\n"))
            self.sql("select ops_private.backup_done()")

    def check(self):
        self.sql("select ops_private.check_alarms()")

    def open(self):
        return self.sql("select kind || '/' || subject || '=' || amount from ops_private.alarms where closed_at is null"
                        " order by 1").split()

    def notices(self):
        return self.sql("select a.kind || ':' || n.phase from ops_private.notices n join ops_private.alarms a"
                        " on a.id = n.alarm_id order by n.id").split()

    def once_and_over(self, kind, fix, still=lambda: None):
        """The alarm that was just raised: one notice while it lasts, one when it is over."""
        self.assertEqual(self.notices(), [f"{kind}:start"])
        for _ in range(3):
            self.later(1)
            still()
            self.check()
        self.assertEqual(self.notices(), [f"{kind}:start"], "it fired again")
        fix()
        self.check()
        self.assertEqual(self.notices(), [f"{kind}:start"], "over before it was sure")
        self.later(16)
        self.check()
        self.assertEqual(self.notices(), [f"{kind}:start", f"{kind}:end"])
        self.assertEqual(self.open(), [])
        self.later(5)
        self.check()
        self.assertEqual(len(self.notices()), 2)

    # ── the three from the brief ──

    def test_all_is_well_is_silent(self):
        for _ in range(3):
            self.check()
            self.later(60)
        self.assertEqual((self.open(), self.notices()), ([], []))

    def test_a_job_that_did_not_run(self):
        job = JOBS[0]

        def only_others(minutes):
            self.later(minutes, healthy=False)
            self.ran(*JOBS[1:])
            self.sql("select ops_private.backup_done()")
        only_others(29)
        self.check()
        self.assertEqual(self.open(), [])
        only_others(3)
        # A run that failed is not a run.
        self.sql("insert into cron.job_run_details (jobid, status, start_time, end_time)"
                 f" select jobid, 'failed', now(), now() from cron.job where jobname = '{job}'")
        self.check()
        self.assertEqual(self.open(), [f"job_late/{job}=32"])
        old = "delete from cron.job_run_details where status = 'succeeded' and jobid = " \
              f"(select jobid from cron.job where jobname = '{job}')"
        self.once_and_over("job_late", lambda: self.ran(job), still=lambda: self.sql(old))

    def test_the_job_that_came_later_is_watched_and_its_way_back_ends_the_alarm(self):
        for kind, state in (("late", f"delete from cron.job_run_details where jobid = (select jobid from cron.job"
                                     f" where jobname = '{LATER_JOB}'); update ops_private.rules set watched_since ="
                                     " now() - interval '21 minutes' where kind = 'job_late'"),
                            ("stuck", "insert into cron.job_run_details (jobid, status, start_time) select jobid, 'running',"
                                      f" now() - interval '11 minutes' from cron.job where jobname = '{LATER_JOB}'")):
            with self.subTest(kind):
                self.sql(state)
                self.check()
                self.assertIn(f"job_{kind}/{LATER_JOB}", [a.split("=")[0] for a in self.open()])
        name = "20261223140000_ops_alarm_open_requests_job.sql"
        self.sql((ROOT / "supabase/rollbacks" / name).read_text(encoding="utf-8"))
        self.check()
        self.later(16)
        self.check()
        self.assertEqual(self.open(), [])
        self.sql((replay.MIGRATIONS / name).read_text(encoding="utf-8"))
        self.assertEqual(self.sql(f"select count(*) from ops_private.rules where active and subject = '{LATER_JOB}'"), "2")

    def test_a_job_that_is_gone_or_switched_off_is_late_at_once(self):
        self.sql(f"update cron.job set active = false where jobname = '{JOBS[1]}'")
        self.sql(f"delete from cron.job where jobname = '{JOBS[0]}'")
        self.sql("select ops_private.accept_rights()")
        self.check()
        self.assertEqual([a.split("=")[0] for a in self.open()], [f"job_late/{JOBS[1]}", f"job_late/{JOBS[0]}"])

    def test_a_job_that_is_stuck(self):
        self.sql("insert into cron.job_run_details (jobid, status, start_time) select jobid, 'running',"
                 f" now() - interval '9 minutes' from cron.job where jobname = '{JOBS[1]}'")
        self.check()
        self.assertEqual(self.open(), [])
        self.sql("update cron.job_run_details set start_time = now() - interval '12 minutes' where status = 'running'")
        self.check()
        self.assertEqual(self.open(), [f"job_stuck/{JOBS[1]}=12"])
        # `later` adds newer runs; the stuck one has to stay the newest.
        newest = ("delete from cron.job_run_details d where jobid = (select jobid from cron.job where jobname ="
                  f" '{JOBS[1]}') and runid > (select max(runid) from cron.job_run_details where status = 'running')")
        self.once_and_over("job_stuck", lambda: self.sql(
            "update cron.job_run_details set status = 'succeeded', end_time = now() where status = 'running'"),
            still=lambda: self.sql(newest))

    def test_a_run_that_a_crash_left_open_is_not_stuck_for_ever(self):
        self.sql("insert into cron.job_run_details (jobid, status, start_time) select jobid, 'running',"
                 f" now() - interval '2 days' from cron.job where jobname = '{JOBS[1]}'")
        self.ran(JOBS[1])
        self.check()
        self.assertEqual(self.open(), [])

    def test_the_role_of_the_backup_reports_and_nothing_else(self):
        self.sql("create role backup_job login")
        self.sql("select ops_private.accept_rights()")
        report = "set role backup_job; select ops_private.backup_done()"
        self.sql("grant execute on function ops_private.backup_done(timestamptz) to backup_job")
        with self.assertRaisesRegex(replay.Failed, "permission denied for schema"):
            self.sql(report)
        self.sql("grant usage on schema ops_private to backup_job")
        self.sql(report)
        self.assertEqual(self.sql("select finished_at is not null from ops_private.backup_state"), "t")
        for other in ("select * from ops_private.rules", "select ops_private.accept_rights()"):
            with self.assertRaisesRegex(replay.Failed, "permission denied"):
                self.sql(f"set role backup_job; {other}")
        # The two new rights are a change until they are accepted.
        self.assertEqual(self.sql("select ops_private.accept_rights()"), "2")
        self.assertEqual(self.sql("select count(*) from ops_private.rights_changed()"), "0")
        self.sql("drop owned by backup_job; drop role backup_job")

    def test_a_backup_that_is_late_or_missing(self):
        def without_backup(minutes):
            self.later(minutes, healthy=False)
            self.ran(*JOBS)
        self.assertEqual(self.sql("select finished_at is null from ops_private.backup_state"), "t")
        without_backup(19 * 60)
        self.check()
        self.assertEqual(self.open(), [])
        without_backup(2 * 60)  # never one since the watch began
        self.check()
        self.assertEqual(self.open(), ["backup_late/database=21"])
        self.sql("select ops_private.backup_done(now() - interval '1 hour')")
        self.check()
        self.later(16)
        self.check()
        self.assertEqual((self.open(), self.notices()), ([], ["backup_late:start", "backup_late:end"]))
        without_backup(21 * 60)  # there was one, the next did not come
        self.check()
        self.assertEqual(self.open(), ["backup_late/database=21"])
        with self.assertRaisesRegex(replay.Failed, "in the future"):
            self.sql("select ops_private.backup_done(now() + interval '1 day')")
        self.sql("select ops_private.backup_done(now() - interval '3 days')")  # an older report changes nothing
        self.check()
        self.assertEqual(self.open(), ["backup_late/database=21"])

    def pair(self, age, extra="null, null"):
        columns = self.sql("select string_agg(column_name || ':' || data_type, ',' order by ordinal_position) from"
                           " information_schema.columns where table_schema = 'public' and table_name ="
                           " 'sync_pairing_sessions' and is_nullable = 'NO' and column_default is null").split(",")
        self.sql("do $$ declare c record; begin for c in select conname from pg_constraint where conrelid ="
                 " 'public.sync_pairing_sessions'::regclass and contype = 'c' loop execute format("
                 "'alter table public.sync_pairing_sessions drop constraint %I', c.conname); end loop; end $$")
        values = {"uuid": f"'{USER}'", "text": f"'{MARK}'", "bytea": f"'{MARK}'::bytea", "integer": "1", "bigint": "1",
                  "smallint": "1", "jsonb": f"'\"{MARK}\"'", "timestamp with time zone": "now()", "boolean": "false"}
        named = {n: values[t] for n, t in (c.split(":") for c in columns)}
        named["expires_at"] = f"now() - interval '{age}'"
        named["approved_at"], named["consumed_at"] = extra.split(", ")
        for key in ("id", "session_id"):
            if key in named:
                named[key] = "gen_random_uuid()"
        self.sql(f"set session_replication_role = replica; insert into public.sync_pairing_sessions"
                 f" ({', '.join(named)}) values ({', '.join(named.values())})")

    def test_a_deletion_that_left_rows_past_their_period(self):
        self.pair("7 days 2 hours")      # the hourly job may still be on its way
        self.pair("2 hours", "now(), null")
        self.pair("6 days")
        self.check()
        self.assertEqual(self.open(), [])
        self.pair("7 days 4 hours")
        self.pair("4 hours", "now(), null")
        self.check()
        self.assertEqual(self.open(), ["retention_overdue/sync-pairing-sessions=2"])
        self.once_and_over("retention_overdue", lambda: self.sql("select public.purge_sync_pairing_sessions()"))

    # ── access and budget ──

    def test_a_fault_that_comes_and_goes_is_one_alarm(self):
        for _ in range(3):
            self.pair("8 days")
            self.check()
            self.sql("delete from public.sync_pairing_sessions")
            self.check()
            self.later(14)
            self.check()
            self.assertEqual(self.notices(), ["retention_overdue:start"])
            self.later(5, healthy=True)
            self.pair("8 days")  # back before it was over: the quiet time begins anew
            self.check()
        self.sql("delete from public.sync_pairing_sessions")
        self.check()
        self.later(14)
        self.check()
        self.assertEqual(self.notices(), ["retention_overdue:start"])
        self.later(2)
        self.check()
        self.assertEqual(self.notices(), ["retention_overdue:start", "retention_overdue:end"])

    def test_a_token_that_asked_for_too_much_counts_once(self):
        # The function answers 403 and counts it (ops_call_refused); its line in the log is the same call.
        self.sql("set session_replication_role = replica; do $$ declare c record; begin for c in select conname from"
                 " pg_constraint where conrelid = 'mcp_private.access_log'::regclass and contype = 'c' loop execute format("
                 "'alter table mcp_private.access_log drop constraint %I', c.conname); end loop; end $$")
        columns = self.sql("select string_agg(column_name || ':' || data_type, ',') from information_schema.columns"
                           " where table_schema = 'mcp_private' and table_name = 'access_log' and is_nullable = 'NO'"
                           " and column_default is null and is_identity = 'NO' and column_name not in ('outcome', 'at')")
        kinds = {"uuid": f"'{USER}'::uuid", "text": "'x'", "integer": "1", "bigint": "1", "boolean": "false"}
        more = [c.split(":") for c in (columns or "").split(",") if c]
        names = "".join(f", {n}" for n, _ in more)
        values = "".join(f", {kinds[t]}" for _, t in more)
        for outcome, at in (("denied", "now()"), ("ok", "now()"), ("denied", "now() - interval '61 minutes'")):
            self.sql(f"set session_replication_role = replica; insert into mcp_private.access_log (outcome, at{names})"
                     f" select '{outcome}', {at}{values} from generate_series(1, 30)")
        self.sql("select public.ops_call_refused('mcp', 29)")
        self.check()
        self.assertEqual(self.open(), [])
        self.sql("select public.ops_call_refused('mcp', 1)")
        self.check()
        self.assertEqual(self.open(), ["access_refused/mcp=30"])

    def test_refused_calls_at_a_door(self):
        self.sql("select public.ops_call_refused('mcp', 29)")
        self.sql("select public.ops_call_refused('google-rtdn', 29)")
        self.check()
        self.assertEqual(self.open(), [])
        self.sql("select public.ops_call_refused('mcp', 1)")
        self.check()
        self.assertEqual(self.open(), ["access_refused/mcp=30"])
        self.later(61)
        self.check()
        self.later(16)
        self.check()
        self.assertEqual(self.notices(), ["access_refused:start", "access_refused:end"])
        for bad in ("'someone', 1", "null, 1", "'mcp', 0", "'mcp', null"):
            with self.assertRaisesRegex(replay.Failed, "unknown source or count"):
                self.sql(f"select public.ops_call_refused({bad})")

    def test_changed_rights(self):
        changes = {
            "grant select on public.encrypted_sync_records to anon": "revoke select on public.encrypted_sync_records from anon",
            "grant select (id) on public.encrypted_sync_records to anon":
                "revoke select (id) on public.encrypted_sync_records from anon",
            "alter table public.encrypted_sync_records disable row level security":
                "alter table public.encrypted_sync_records enable row level security",
            "create policy wide on public.encrypted_sync_records for select using (true)":
                "drop policy wide on public.encrypted_sync_records",
            "create role intruder login": "drop role intruder",
            "grant service_role to anon": "revoke service_role from anon",
            "grant usage on schema ops_private to anon": "revoke usage on schema ops_private from anon",
            "grant execute on function public.ops_alarm_take() to anon":
                "revoke execute on function public.ops_alarm_take() from anon",
            "create function public.extra() returns int language sql as 'select 1'": "drop function public.extra()",
            "create trigger spy after insert on auth.users execute function suppress_redundant_updates_trigger()":
                "drop trigger spy on auth.users",
            "select cron.schedule('extra', '* * * * *', 'select 1')": "select cron.unschedule('extra')",
        }
        for change, back in changes.items():
            with self.subTest(change):
                self.sql(change)
                self.check()
                found = self.open()
                self.assertTrue(len(found) == 1 and found[0].startswith("access_rights_changed/database="), found)
                self.sql(back)
                self.check()
                self.later(16)
                self.check()
                self.assertEqual(self.open(), [])
        self.assertEqual(self.notices(), ["access_rights_changed:start", "access_rights_changed:end"] * len(changes))
        # A change on purpose is over once it is accepted.
        self.sql("create policy wide on public.encrypted_sync_records for select using (true)")
        self.assertIn("|new", self.sql("select * from ops_private.rights_changed()"))
        self.assertNotEqual(self.sql("select ops_private.accept_rights()"), "0")
        self.check()
        self.assertEqual(self.open(), [])
        # The sign-in of the platform's command line tool is not news, a powerful role of that name is.
        self.sql("create role cli_login_x login in role postgres; do $$ begin execute format("
                 "'alter role cli_login_x valid until %L', now() + interval '10 minutes'); end $$")
        self.check()
        self.assertEqual(self.open(), [])
        for power, lines in (("bypassrls valid until '2000-01-01'", 2), ("nobypassrls valid until 'infinity'", 2),
                             ("replication valid until '2000-01-01'", 2)):
            self.sql(f"alter role cli_login_x {power}")
            self.assertEqual(self.sql("select count(*) from ops_private.rights_changed()"), str(lines))
        self.check()
        self.assertEqual(self.open(), ["access_rights_changed/database=2"])
        self.sql("drop role cli_login_x")

    def test_a_second_change_does_not_hide_behind_the_first(self):
        self.sql("create policy wide on public.encrypted_sync_records for select using (true)")
        self.check()
        self.check()
        self.assertEqual(self.notices(), ["access_rights_changed:start"])
        self.sql("grant select on public.encrypted_sync_records to anon")
        self.check()
        self.check()
        self.assertEqual(self.notices(), ["access_rights_changed:start", "access_rights_changed:again"])

    def test_a_changed_view_or_body_is_a_changed_right(self):
        self.sql("create view public.shown as select 1 as n; create function public.told() returns int language sql"
                 " begin atomic select 1; end; select ops_private.accept_rights()")
        for change in ("create or replace view public.shown as select 2 as n",
                       "create or replace function public.told() returns int language sql begin atomic select 2; end"):
            self.check()
            self.assertEqual(self.open(), [])
            self.sql(change)
            self.check()
            self.assertEqual([a.split("=")[0] for a in self.open()], ["access_rights_changed/database"])
            self.sql("select ops_private.accept_rights()")
            self.check()
            self.later(16)

    def spent(self, dollars):
        self.sql(f"update ai_gateway_private.totals set held_nano_usd = 1000000000, spent_nano_usd = {dollars - 1} * 1000000000::bigint")

    def test_budget_of_the_day_and_the_month(self):
        left = 86400 - time.time() % 86400
        if left < 60:  # a new day (UTC) in the middle would begin the count anew
            time.sleep(left + 1)
        # As shipped: the gateway has no limit of its own.
        self.assertEqual(self.sql("select total_budget_nano_usd is null from ai_gateway_private.policy"), "t")
        self.spent(500)  # what was spent before the watch began is not today's
        self.sql("select ops_private.watch_budget(10, 1000)")
        self.sql("delete from ops_private.budget_days")
        self.check()
        self.spent(506)
        self.check()
        self.assertEqual(self.open(), [])
        self.spent(507)
        self.check()
        self.assertEqual(self.open(), ["budget_used/day-70=70"])
        self.spent(512)
        self.check()
        self.check()
        self.assertEqual(self.open(), ["budget_used/day-100=120", "budget_used/day-70=120", "budget_used/day-90=120"])
        self.assertEqual(self.notices(), ["budget_used:start"] * 3)
        self.sql("select ops_private.watch_budget(1000, 10)")
        self.check()
        self.assertEqual([a for a in self.open() if "month" in a],
                         ["budget_used/month-100=120", "budget_used/month-70=120", "budget_used/month-90=120"])
        for bad in ("null, 1", "1, null", "0, 1", "1, -1", "'NaN', 1"):
            with self.assertRaisesRegex(replay.Failed, "both amounts are needed"):
                self.sql(f"select ops_private.watch_budget({bad})")

    def test_a_day_and_a_month_begin_anew(self):
        def on(day, dollars):
            self.spent(dollars)
            return self.sql("select day_nano_usd / 1000000000 || ' ' || month_nano_usd / 1000000000"
                            f" from ops_private.budget_spent('{day}')")
        self.sql("delete from ops_private.budget_days")
        self.assertEqual([on("2026-03-30", 100), on("2026-03-30", 104), on("2026-03-31", 104), on("2026-03-31", 109),
                          on("2026-04-01", 109), on("2026-04-01", 112), on("2026-04-03", 115), on("2026-04-03", 116)],
                         ["0 0", "4 4", "0 4", "5 9", "0 0", "3 3", "0 6", "1 7"])
        # A reservation that is given back lowers the start of the day, never below zero spent.
        self.assertEqual([on("2026-04-04", 120), on("2026-04-04", 118), on("2026-04-04", 119)], ["0 11", "0 9", "1 10"])

    def test_a_gateway_that_refuses_because_its_budget_is_used_up(self):
        # The alarms were there first; this budget came later.
        later = replay.MIGRATIONS / "20261223110000_ai_gateway_budget.sql"
        self.sql(later.read_text(encoding="utf-8"))
        self.sql("select ops_private.accept_rights()")
        for period in ("daily", "monthly"):
            with self.subTest(period):
                self.sql(f"update ai_gateway_private.policy set {period}_budget_nano_usd = 1 where singleton")
                self.assertEqual(self.sql("select ai_gateway_private.budget_room('paid', now())"), "f")
                self.check()
                self.assertEqual(self.open(), ["budget_used/stopped=1"])
                # With a higher amount there is room again; the gateway's note of 100 percent stays.
                self.sql(f"update ai_gateway_private.policy set {period}_budget_nano_usd = 1000000000000 where singleton")
                self.assertEqual(self.sql("select ai_gateway_private.budget_room('paid', now())"), "t")
                self.assertIn("100", self.sql("select level from public.ai_gateway_budget_status()").split())
                self.check()
                self.later(16)
                self.check()
                self.assertEqual(self.open(), [])
        # One more request fits exactly, then no more.
        reserve = "(select ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)" \
                  " from ai_gateway_private.policy p where p.singleton)"
        for less, room, found in ((0, "t", []), (1, "f", ["budget_used/stopped=1"])):
            self.sql(f"update ai_gateway_private.policy set daily_budget_nano_usd = {reserve} - {less} where singleton")
            self.assertEqual(self.sql("select ai_gateway_private.budget_room('paid', now())"), room)
            self.check()
            self.assertEqual(self.open(), found)

    def test_a_total_that_has_no_room_for_one_more_request(self):
        reserve = "(select ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)" \
                  " from ai_gateway_private.policy p where p.singleton)"
        for less, found in ((0, []), (1, ["budget_used/stopped=1"])):
            self.sql(f"update ai_gateway_private.policy set total_budget_nano_usd = {reserve} - {less} where singleton")
            self.check()
            self.assertEqual(self.open(), found)

    def test_a_gateway_that_stopped_is_one_alarm(self):
        self.sql("update ai_gateway_private.totals set admission_stopped = true")
        self.check()
        self.assertEqual(self.open(), ["budget_used/stopped=1"])
        self.once_and_over("budget_used", lambda: self.sql(
            "update ai_gateway_private.totals set admission_stopped = false"))
        self.sql("set session_replication_role = replica;"
                 " update ai_gateway_private.policy set total_budget_nano_usd = 1000000;"
                 " update ai_gateway_private.totals set spent_nano_usd = 1000000")
        self.check()
        self.assertEqual(self.open(), ["budget_used/stopped=1"])

    def test_without_an_amount_the_budget_is_not_silently_fine(self):
        self.sql("update ops_private.watcher set ai_day_nano_usd = null")
        self.check()
        self.assertEqual(self.open(), ["check_failed/database=3"])

    # ── the watcher itself ──

    def test_a_rule_that_breaks_does_not_blind_the_others(self):
        self.sql("drop table ops_private.backup_state cascade; select ops_private.accept_rights()")
        self.pair("8 days")
        self.check()
        self.assertEqual(self.open(), ["check_failed/database=1", "retention_overdue/sync-pairing-sessions=1"])
        self.check()
        self.assertEqual(self.notices().count("check_failed:again"), 0)
        # A second broken rule does not hide behind the first.
        self.sql("update ops_private.watcher set ai_day_nano_usd = null")
        self.check()
        self.check()
        self.assertEqual(self.notices().count("check_failed:again"), 1)

    def switch_on(self):
        self.sql(f"insert into vault.decrypted_secrets values ('ops_alarm_url', 'https://alarm.invalid/'),"
                 f" ('ops_alarm_call_key', '{KEY}'); select ops_private.alarm_mail_on()")

    def take(self):
        return json.loads(self.sql("select public.ops_alarm_take()"))

    def status(self):
        return json.loads(self.sql("select public.ops_alarm_status()"))

    def test_switching_on_without_a_value_stops_loudly(self):
        self.assertFalse(self.status()["watching"])
        self.sql("update ops_private.watcher set ai_month_nano_usd = null")
        with self.assertRaisesRegex(replay.Failed, "watch_budget.. was not called"):
            self.sql("select ops_private.alarm_mail_on()")
        self.sql("select ops_private.watch_budget(10, 100)")
        with self.assertRaisesRegex(replay.Failed, "ops_alarm_url is not set"):
            self.sql("select ops_private.alarm_mail_on()")
        self.sql("insert into vault.decrypted_secrets values ('ops_alarm_url', 'https://alarm.invalid/')")
        with self.assertRaisesRegex(replay.Failed, "ops_alarm_call_key is not set"):
            self.sql("select ops_private.alarm_mail_on()")
        self.assertEqual(self.sql("select count(*) from cron.job where jobname = 'ops-alarm-send'"), "0")
        self.assertFalse(self.status()["mailOn"])
        # A value that is lost later makes the job fail.
        self.sql(f"insert into vault.decrypted_secrets values ('ops_alarm_call_key', '{KEY}')")
        self.sql("select ops_private.alarm_mail_on()")
        self.assertEqual(self.sql("select url || ' ' || (headers->>'x-ops-call-key') || ' ' || timeout from net.calls"),
                         f"https://alarm.invalid/ {KEY} 30000")
        self.sql("delete from vault.decrypted_secrets")
        with self.assertRaisesRegex(replay.Failed, "ops_alarm_url is not set"):
            self.sql("select ops_private.call_sender()")

    def test_mail_goes_once_and_every_day(self):
        self.switch_on()
        first = self.take()  # the mail that shows the way works
        self.assertEqual((first["daily"], first["notices"], first["open"], first["more"]), (True, [], [], 0))
        self.assertTrue(self.take()["busy"])  # a second watcher gets nothing
        self.assertEqual(self.sql(f"select public.ops_alarm_sent('{first['lease']}')"), "t")
        self.assertEqual(self.sql(f"select public.ops_alarm_sent('{first['lease']}')"), "f")
        self.assertEqual(self.open(), [], "switching on is not a changed right")
        self.assertTrue(self.status()["watching"])
        # Quiet for the rest of the day.
        self.sql("update ops_private.watcher set last_daily_at = greatest(now(), date_trunc('day', now(), 'UTC')"
                 " + interval '6 hours')")
        self.assertEqual(self.take(), {"lease": None, "busy": False})
        self.sql("select public.ops_call_refused('mcp', 40)")
        raised = self.take()
        self.assertEqual((raised["daily"], [(n["kind"], n["phase"], n["count"]) for n in raised["notices"]]),
                         (False, [("access_refused", "start", 40)]))
        self.sql(f"select public.ops_alarm_sent('{raised['lease']}')")
        self.assertEqual(self.take(), {"lease": None, "busy": False})
        self.sql("update ops_private.watcher set last_daily_at = now() - interval '49 hours'")
        self.assertTrue(self.take()["daily"])

    def test_the_daily_mail_comes_every_day_from_six(self):
        for last, now, due in (("null", "2026-03-01 02:00", "t"),
                               ("'2026-03-01 06:02+00'", "2026-03-01 23:57", "f"),
                               ("'2026-03-01 06:02+00'", "2026-03-02 05:57", "f"),
                               ("'2026-03-01 06:02+00'", "2026-03-02 06:00", "t"),
                               ("'2026-03-02 02:00+00'", "2026-03-02 06:02", "t"),
                               ("'2026-02-28 06:02+00'", "2026-03-02 05:57", "t")):
            for zone in ("UTC", "Asia/Tokyo"):
                self.assertEqual(self.sql(f"set timezone = '{zone}'; select ops_private.daily_due({last}, '{now}+00')"),
                                 due, (last, now, zone))

    def test_a_mail_that_cannot_leave_is_visible(self):
        self.switch_on()
        self.sql(f"select public.ops_alarm_sent('{self.take()['lease']}')")
        self.sql("select public.ops_call_refused('mcp', 40)")
        lost = self.take()
        self.assertEqual(self.sql(f"select public.ops_alarm_failed('{lost['lease']}', 535)"), "t")
        self.assertEqual((self.status()["failedTries"], self.status()["lastFailureCode"]), (1, 535))
        self.later(31)
        again = self.take()  # nothing is lost, and the failure is an alarm of its own
        self.assertEqual([(n["kind"], n["phase"]) for n in again["notices"]],
                         [("access_refused", "start"), ("mail_failing", "start")])
        self.assertFalse(self.status()["watching"])
        self.later(2)  # still in the hand of that caller
        self.assertTrue(self.take()["busy"])
        self.later(2)  # it died
        self.assertEqual(len(self.take()["notices"]), 2)
        self.later(4)
        taken = self.take()
        self.assertEqual(self.sql(f"select public.ops_alarm_sent('{taken['lease']}')"), "t")
        self.assertTrue(self.status()["watching"])
        self.check()
        self.later(16)
        self.check()
        self.assertIn("mail_failing:end", self.notices())

    def test_no_daily_mail_for_more_than_a_day_is_a_failure(self):
        self.switch_on()
        self.sql(f"select public.ops_alarm_sent('{self.take()['lease']}')")
        self.later(24 * 60 + 50)
        self.check()
        self.assertEqual(self.open(), [])
        self.assertTrue(self.status()["watching"])
        self.later(15)
        self.check()
        self.assertEqual(self.open(), ["mail_failing/mail=0"])
        self.assertFalse(self.status()["watching"])

    def test_a_check_that_no_longer_runs_is_not_watching(self):
        self.switch_on()
        self.sql(f"select public.ops_alarm_sent('{self.take()['lease']}')")
        self.later(14)
        self.assertTrue(self.status()["watching"])
        self.later(2)
        self.assertFalse(self.status()["watching"])

    def test_no_daily_mail_is_a_failure_even_without_a_notice(self):
        self.switch_on()
        self.later(29)
        self.check()
        self.assertEqual(self.open(), [])
        self.later(2)
        self.check()
        self.assertEqual(self.open(), ["mail_failing/mail=0"])
        self.assertFalse(self.status()["watching"])

    def test_a_check_that_hangs_is_not_all_is_well(self):
        self.switch_on()
        self.sql(f"select public.ops_alarm_sent('{self.take()['lease']}')")
        with self.held():
            self.take()
            self.assertEqual(self.open(), [])
            self.later(26 * 60)
            taken = self.take()
            self.assertEqual([(n["kind"], n["subject"], n["phase"]) for n in taken["notices"]],
                             [("job_late", "ops-alarm-check", "start")])
            self.assertEqual([a["kind"] for a in taken["open"]], ["job_late"])
            self.assertFalse(self.status()["watching"])
            self.later(4)
            self.assertEqual(len(self.take()["notices"]), 1, "it fired again")
        self.check()
        self.later(16)
        self.check()
        self.assertIn("job_late:end", self.notices())

    @contextlib.contextmanager
    def held(self):
        """Another session holds the place of the check."""
        holder = subprocess.Popen(self.command("begin; select pg_advisory_xact_lock(1480, 1); select pg_sleep(60)"),
                                  env=self.cluster.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            self.sql("do $$ begin for i in 1..200 loop exit when exists (select 1 from pg_locks where locktype ="
                     " 'advisory' and granted); perform pg_sleep(0.05); end loop; end $$")
            yield
        finally:
            self.sql("select pg_terminate_backend(pid) from pg_stat_activity where query like '%pg_sleep(60)%'"
                     " and pid <> pg_backend_pid()")
            holder.wait()

    def test_two_checks_that_meet_write_one_notice(self):
        self.pair("8 days")
        with self.held():
            self.check()
            self.assertEqual(self.notices(), [])
        both = [subprocess.Popen(self.command("select ops_private.check_alarms()"), env=self.cluster.env,
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL) for _ in range(6)]
        self.assertEqual([p.wait() for p in both], [0] * 6)
        self.assertEqual(self.notices(), ["retention_overdue:start"])

    # ── no content ──

    def test_nothing_of_a_person_gets_out(self):
        self.switch_on()
        self.pair("8 days")
        self.sql(f"create role \"{MARK}\"; create policy \"{MARK}\" on public.encrypted_sync_records using (true)")
        self.sql(f"insert into cron.job_run_details (jobid, status, return_message, start_time) select jobid, 'running',"
                 f" '{MARK}', now() - interval '1 hour' from cron.job where jobname = '{JOBS[0]}'")
        self.sql("select public.ops_call_refused('mcp', 50)")
        text = self.sql("select public.ops_alarm_take()")
        taken = json.loads(text)
        self.assertEqual(sorted(n["kind"] for n in taken["notices"]),
                         ["access_refused", "access_rights_changed", "job_stuck", "retention_overdue"])
        out = text + self.sql("select public.ops_alarm_status()")
        self.assertNotIn(MARK, out)
        self.assertNotIn(USER, out)
        self.assertNotIn("@", out)
        self.sql(f"drop policy \"{MARK}\" on public.encrypted_sync_records; drop role \"{MARK}\"")
        # Every text is a code of the fixed list, a time, or the one-time lease.
        known = set(self.sql("select kind from ops_private.rules union select subject from ops_private.rules").split())
        for notice in taken["notices"] + taken["open"]:
            for name, value in notice.items():
                self.assertTrue(value is None or isinstance(value, int) or value in known | {"start", "again", "end"}
                                or re.fullmatch(r"\d{4}-\d\d-\d\dT[\d:.]+\+00:00", value), (name, value))
        # The function's own tests read the sample: same shape as the real answer.
        sample = json.loads(SAMPLE.read_text(encoding="utf-8"))

        def shape(answer):
            return sorted(answer), {k for n in answer["notices"] for k in n}, {k for n in answer["open"] for k in n}
        self.assertEqual(shape(taken), shape(sample))
        listed = {(n["kind"], n["subject"]) for n in sample["notices"]}
        rules = {tuple(r.split("|")) for r in self.sql("select kind, subject from ops_private.rules").split("\n")}
        # News comes without a rule (20270102120000, tried in test_first_paid_notice.py).
        self.assertEqual(listed, rules | {("first_paid", "subscription")}, "the sample has every alarm once")
        self.assertEqual(len(sample["notices"]), len(listed) + 1, "only the changed rights come a second time")

    def test_no_client_and_no_job_role_reaches_the_tables(self):
        for role in ("anon", "authenticated", "service_role"):
            for table in ("alarms", "notices", "accepted_rights", "watcher"):
                with self.assertRaisesRegex(replay.Failed, "permission denied"):
                    self.sql(f"set role {role}; select * from ops_private.{table}")
        for role in ("anon", "authenticated"):
            for call in ("ops_alarm_take()", "ops_alarm_status()", "ops_call_refused('mcp', 1)"):
                with self.assertRaisesRegex(replay.Failed, "permission denied"):
                    self.sql(f"set role {role}; select public.{call}")
        self.sql("set role service_role; select public.ops_call_refused('mcp', 1); select public.ops_alarm_take()")

    def test_the_way_back_and_again(self):
        self.switch_on()
        self.sql(BACK.read_text(encoding="utf-8"))
        self.assertEqual(self.sql("select count(*) from pg_proc where proname like 'ops\\_%'"), "0")
        self.assertEqual(self.sql("select count(*) from cron.job where jobname like 'ops-%'"), "0")
        self.sql(next((ROOT / "supabase/migrations").glob(f"{VERSION}_*.sql")).read_text(encoding="utf-8"))
        self.assertEqual(self.sql("select count(*) from ops_private.rights_changed()"), "0")


if __name__ == "__main__":
    unittest.main()
