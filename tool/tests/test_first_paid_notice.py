#!/usr/bin/env python3
"""L2-231: the first paid subscription is said once (20270102120000 on top of 20261223100000).

Invented rows only. Throwaway cluster with the stand-ins of tool/tests/test_ops_alarms.py.
usage: python3 -I tool/tests/test_first_paid_notice.py
"""
import importlib.util
import json
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("retention", ROOT / "tool/tests/test_server_record_retention_alarm.py")
retention = importlib.util.module_from_spec(spec)
spec.loader.exec_module(retention)
ops, replay = retention.ops, retention.replay

NAME = "20270102120000_first_paid_notice.sql"
SAID = ["first_paid:start"]


class FirstPaid(unittest.TestCase):
    # The cluster and the helpers of the alarm tests, not their tests.
    setUpClass = classmethod(retention.RetentionAlarm.setUpClass.__func__)
    tearDownClass = classmethod(ops.Alarms.tearDownClass.__func__)
    setUp = retention.RetentionAlarm.setUp
    tearDown = ops.Alarms.tearDown
    command = ops.Alarms.command
    sql = ops.Alarms.sql
    ran = ops.Alarms.ran
    later = ops.Alarms.later
    check = ops.Alarms.check
    open = ops.Alarms.open
    notices = ops.Alarms.notices

    def buy(self, number, environment="'Production'", tier="pro", status="active"):
        user = f"a2310000-0000-4000-8000-{number:012d}"
        self.sql(f"insert into auth.users (id, email) values ('{user}', '{ops.MARK}-{number}@example.invalid')")
        self.sql("insert into public.subscriptions (user_id, store, product_id, tier, period, status,"
                 " original_transaction_id, environment) values"
                 f" ('{user}', 'apple', '{ops.MARK}-product', '{tier}', 'monthly', '{status}',"
                 f" '{ops.MARK}-{number}', {environment})")

    def test_what_is_not_paid_says_nothing(self):
        self.check()
        self.buy(1, environment="'Sandbox'")
        self.buy(2, environment="null")
        self.buy(3, status="refunded")
        self.buy(4, status="revoked")
        self.buy(5, tier="free")
        self.check()
        self.assertEqual((self.open(), self.notices()), ([], []))

    def test_the_first_one_is_said_once_and_never_again(self):
        self.buy(1)
        self.check()
        self.check()
        self.buy(2)
        self.check()
        self.assertEqual(self.notices(), SAID)
        self.assertEqual(self.open(), [], "news is never open, so the daily mail does not repeat it")
        # Long after the notice itself was deleted.
        self.later(60 * 24 * 200)
        self.sql("update ops_private.notices set sent_at = now() - interval '200 days'")
        self.check()
        self.assertEqual(self.sql("select count(*) from ops_private.alarms where kind = 'first_paid'"), "0")
        self.buy(3)
        self.check()
        self.assertEqual(self.sql("select count(*) from ops_private.alarms where kind = 'first_paid'"), "0")

    def test_the_mail_gets_the_kind_the_time_and_a_count(self):
        self.buy(1)
        self.check()
        answer = self.sql("select public.ops_alarm_take()")
        self.assertNotIn(ops.MARK, answer)
        notice = [n for n in json.loads(answer)["notices"] if n["kind"] == "first_paid"]
        self.assertEqual(len(notice), 1)
        self.assertEqual(set(notice[0]), {"kind", "subject", "phase", "openedAt", "closedAt", "count"})
        self.assertEqual((notice[0]["subject"], notice[0]["phase"], notice[0]["count"]), ("subscription", "start", 1))

    def test_a_look_that_breaks_stops_neither_the_purchase_nor_the_other_rules(self):
        self.sql("alter table ops_private.first_paid rename to gone")
        self.sql("delete from cron.job where jobname = 'purge-sync-pairing-sessions'")
        self.buy(1)
        self.check()
        self.assertEqual(self.sql("select count(*) from public.subscriptions"), "1")
        kinds = self.sql("select kind || '/' || subject from ops_private.alarms where closed_at is null").split()
        self.assertIn("job_late/purge-sync-pairing-sessions", kinds)
        self.assertTrue([k for k in kinds if k.startswith("check_failed/")], kinds)
        self.assertNotIn("first_paid/subscription", kinds)
        # Repaired, the news is not lost.
        self.sql("alter table ops_private.gone rename to first_paid")
        self.check()
        self.assertIn("first_paid:start", self.notices())

    def test_no_role_of_a_client_reaches_it(self):
        for role in ("anon", "authenticated", "service_role"):
            with self.subTest(role):
                self.assertEqual(self.sql(
                    f"select has_table_privilege('{role}', 'ops_private.first_paid', 'select,insert,update,delete')"
                    f" or has_function_privilege('{role}', 'ops_private.first_paid_notice()', 'execute')"), "f")
        self.assertEqual(self.sql("select relrowsecurity from pg_class where oid = 'ops_private.first_paid'::regclass"),
                         "t")

    def test_the_way_back_and_again(self):
        body = "select md5(prosrc) from pg_proc where oid = 'ops_private.check_alarms()'::regprocedure"
        new = self.sql(body)
        self.sql((ROOT / "supabase/rollbacks" / NAME).read_text(encoding="utf-8"))
        before = (replay.MIGRATIONS / "20261223100000_ops_alarms.sql").read_text(encoding="utf-8")
        start = before.index("create function ops_private.check_alarms()")
        source = before[before.index("$$", start) + 2:before.index("\n$$;", start) + 1]
        self.assertEqual(self.sql("select prosrc from pg_proc where oid = 'ops_private.check_alarms()'::regprocedure"),
                         source.strip("\n"), "the way back leaves the function as it was")
        self.buy(1)
        self.check()
        self.assertNotIn("first_paid:start", self.notices())
        self.sql((replay.MIGRATIONS / NAME).read_text(encoding="utf-8"))
        self.assertEqual(self.sql(body), new)
        self.check()
        self.assertIn("first_paid:start", self.notices())


if __name__ == "__main__":
    unittest.main()
