#!/usr/bin/env python3
"""L2-140: the alarm of server records left past their day (20261223170000 on top of 20261223100000).

A deletion receipt three years and four hours after its end opens `retention_overdue/server-records`
(one three years and two hours after it does not: the hourly job may still be on its way); a run of
public.purge_expired_server_records() ends it. The way back switches the three rules of the job off,
so an open alarm ends by itself; the migration again switches them on. The alarm waits the time of its
rule (three hours) after it began to watch, so that rows overdue before the first run of the job are its
first work: the tests start with a rule that has watched for longer, and one case walks the wait itself.

Throwaway cluster with the stand-ins of tool/tests/test_ops_alarms.py (pg_cron, pg_net, secrets).
usage: python3 -I tool/tests/test_server_record_retention_alarm.py
"""
import importlib.util
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("ops_alarms", ROOT / "tool/tests/test_ops_alarms.py")
ops = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ops)
replay = ops.replay

NAME = "20261223170000_server_record_retention.sql"
RULE = "retention_overdue/server-records"
# WATCHED_LONG: the rule has watched one minute longer than its own time, the job has had its chance.
# WATCHED_NOW: half an hour of its time is left, a margin a slow machine does not use up.
WATCHED_LONG = ("update ops_private.rules set watched_since = now() - limit_time - interval '1 minute'"
                " where kind = 'retention_overdue' and subject = 'server-records'")
WATCHED_NOW = ("update ops_private.rules set watched_since = now() - limit_time + interval '30 minutes'"
               " where kind = 'retention_overdue' and subject = 'server-records'")


class RetentionAlarm(unittest.TestCase):
    # The helpers of the alarm tests, not their tests.
    tearDownClass = classmethod(ops.Alarms.tearDownClass.__func__)
    tearDown = ops.Alarms.tearDown
    command = ops.Alarms.command
    sql = ops.Alarms.sql
    ran = ops.Alarms.ran
    later = ops.Alarms.later
    check = ops.Alarms.check
    open = ops.Alarms.open
    notices = ops.Alarms.notices
    once_and_over = ops.Alarms.once_and_over

    @classmethod
    def setUpClass(cls):
        cls.tools = replay.server_tools()
        if cls.tools is None:
            raise unittest.SkipTest("no Postgres server tools")
        cls.cluster = replay.Replay(cls.tools)
        db = cls.cluster.__enter__()
        try:
            db.migrate()
            db.sql(ops.PLATFORM)
            # Every job a rule watches is there and has run.
            db.sql("select cron.schedule(r.subject, '*/5 * * * *', 'select 1') from"
                   " (select distinct subject from ops_private.rules where kind = 'job_late' and active) r")
            db.sql(f"insert into auth.users (id, email) values ('{ops.USER}', 'person@example.invalid')")
            db.sql("select ops_private.watch_budget(10, 100); select ops_private.accept_rights()")
            db.sql(WATCHED_LONG)
            subprocess.run([str(cls.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "template1",
                            "-c", "create database start template postgres"], env=db.env, check=True, capture_output=True)
        except BaseException:
            cls.cluster.__exit__()
            raise

    def setUp(self):
        self.cluster.sql("create database one template start")
        self.ran(*self.sql("select jobname from cron.job").split("\n"))

    def receipt(self, key, ended_ago):
        self.sql("insert into public.account_deletion_receipts(idempotency_key, user_id, requested_at, completed_at)"
                 f" values ('{key}', gen_random_uuid(), now() - interval '{ended_ago}' - interval '1 hour',"
                 f" now() - interval '{ended_ago}')")

    def test_rows_past_their_day_open_the_alarm_and_the_job_ends_it(self):
        self.assertEqual(self.sql("select count(*) from ops_private.rules where active and"
                                  " subject in ('purge-expired-server-records', 'server-records')"), "3")
        self.check()
        self.assertEqual(self.open(), [], "all is well is silent")
        self.receipt("receipt-on-its-way", "3 years 2 hours")
        self.check()
        self.assertEqual(self.open(), [], "within the three hours the job may be behind")
        self.receipt("receipt-late", "3 years 4 hours")
        self.receipt("receipt-later", "3 years 5 hours")
        self.check()
        self.assertEqual(self.open(), [f"{RULE}=2"])
        self.once_and_over("retention_overdue", lambda: self.sql("select public.purge_expired_server_records()"))
        self.assertEqual(self.sql("select count(*) from public.account_deletion_receipts"), "0")

    def test_the_rows_that_go_with_others_are_not_counted_twice(self):
        # A token 90 days and four hours past its end with a sealed copy: one token, one copy (due on its
        # own), and the copy again as a row that goes with the token. Two rows past their day, not three.
        self.sql(f"""
          insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, created_at, expires_at,
            revoked_at)
          values (repeat('7', 32), '{ops.USER}', repeat('a', 64), array['life'], 'late',
                  now() - interval '100 days', now() - interval '90 days 4 hours', now() - interval '90 days 4 hours');
          insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
          values (repeat('7', 32), repeat('n', 16), 'x', 1)""")
        self.check()
        self.assertEqual(self.open(), [f"{RULE}=2"])

    def test_the_way_back_ends_the_alarm_and_the_migration_watches_again(self):
        self.receipt("receipt-late", "3 years 4 hours")
        self.check()
        self.assertEqual(self.open(), [f"{RULE}=1"])
        self.sql((ROOT / "supabase/rollbacks" / NAME).read_text(encoding="utf-8"))
        self.check()
        self.later(16)
        self.check()
        # The way back drops functions, so the alarm of changed rights is open now; it is not ours.
        self.assertEqual(self.open(), ["access_rights_changed/database=33"])
        self.sql("select ops_private.accept_rights()")
        self.assertEqual(self.sql("select count(*) from ops_private.rules where active and"
                                  " subject in ('purge-expired-server-records', 'server-records')"), "0")
        self.sql((replay.MIGRATIONS / NAME).read_text(encoding="utf-8"))
        self.assertEqual(self.sql("select count(*) from ops_private.rules where active and"
                                  " subject in ('purge-expired-server-records', 'server-records')"), "3")
        # Watched again from now: the job first has its time.
        self.check()
        self.assertNotIn(f"{RULE}=1", self.open())
        self.sql(WATCHED_LONG)
        self.check()
        self.assertIn(f"{RULE}=1", self.open())

    def test_the_alarm_waits_the_time_of_its_rule_after_it_began_to_watch(self):
        self.receipt("receipt-late", "3 years 4 hours")
        self.sql(WATCHED_NOW)
        self.check()
        self.assertEqual(self.open(), [], "rows overdue before the job had its time are its first work")
        self.sql(WATCHED_LONG)
        self.check()
        self.assertEqual(self.open(), [f"{RULE}=1"], "once the time is over the rows open the alarm")


if __name__ == "__main__":
    unittest.main()
