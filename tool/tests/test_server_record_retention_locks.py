#!/usr/bin/env python3
"""L2-140: the hourly job of 20261223170000 with a second session that holds due rows locked.

While another transaction holds a due deletion receipt, a due AI request and a due store purchase
without an owner FOR UPDATE, a run of public.purge_expired_server_records() passes them over without
waiting (a short lock_timeout would end a run that waits) and removes the other due rows. After the
lock ends, the next run removes the held rows too.

Own throwaway cluster like supabase/local/replay.py: no container, no network, no saved project.
usage: python3 -I tool/tests/test_server_record_retention_locks.py
"""
import importlib.util
import json
import pathlib
import subprocess
import time
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

USER = "14100000-0000-4000-8000-000000000001"
HOLD = ("begin;"
        " select 1 from public.account_deletion_receipts where idempotency_key = 'receipt-held' for update;"
        " select 1 from ai_gateway_private.requests where request_id = '14100000-0000-4000-8000-0000000000a1' for update;"
        " select 1 from public.subscriptions where original_transaction_id = 'held' for update;\n")


class Locks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tools = replay.server_tools()
        if tools is None:
            raise unittest.SkipTest("no Postgres server tools")
        cls.tools = tools

    def database(self):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        db.migrate()
        db.sql(f"""
          insert into auth.users (id) values ('{USER}');
          insert into public.account_deletion_receipts(idempotency_key, user_id, requested_at, completed_at)
          select k, gen_random_uuid(), now() - interval '5 years', now() - interval '4 years'
            from unnest(array['receipt-held', 'receipt-free-1', 'receipt-free-2']) k;
          insert into ai_gateway_private.requests(user_id, request_id, session_id, digest, policy_version,
            task, billing_snapshot, reserved_nano_usd, state, cost_nano_usd, created_at, settled_at)
          select '{USER}', ('14100000-0000-4000-8000-0000000000a' || n)::uuid, gen_random_uuid(), repeat('a', 64),
                 gen_random_uuid(), 'ask', '{{}}'::jsonb, 1000, 'succeeded', 500,
                 now() - interval '2 years', now() - interval '2 years'
            from generate_series(1, 2) n;
          insert into public.subscriptions(user_id, store, product_id, tier, period, status,
            original_transaction_id, expires_at, last_notification_at, updated_at)
          select null, 'google', 'fixture.pro.monthly', 'pro', 'monthly', 'expired', k,
                 now() - interval '12 years', now() - interval '12 years', now() - interval '12 years'
            from unnest(array['held', 'free']) k;""")
        return db

    def run_job(self, db):
        """One run in its own session; a run that waits for a lock ends after a second."""
        started = time.monotonic()
        out = db.sql("set lock_timeout = '1s'; set role service_role;"
                     " select public.purge_expired_server_records()")
        return json.loads(out), time.monotonic() - started

    def left(self, db):
        return db.sql("select coalesce((select string_agg(idempotency_key, ' ' order by idempotency_key)"
                      "                   from public.account_deletion_receipts), '')"
                      " || ' | ' || coalesce((select string_agg(request_id::text, ' ') from ai_gateway_private.requests), '')"
                      " || ' | ' || coalesce((select string_agg(original_transaction_id, ' ') from public.subscriptions), '')")

    def holder(self, db):
        """A second session that holds the three rows until it is told to commit."""
        session = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1"],
            env={**db.env, "PGAPPNAME": "holder"}, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
            stderr=subprocess.STDOUT, text=True)
        self.addCleanup(lambda: session.poll() is None and session.kill())
        session.stdin.write(HOLD)
        session.stdin.flush()
        for _ in range(600):
            if db.sql("select count(*) from pg_stat_activity where application_name = 'holder'"
                      " and state = 'idle in transaction'") == "1":
                return session
            time.sleep(0.05)
        self.fail("the second session never held its rows")

    def test_a_run_passes_over_held_rows_and_the_next_one_takes_them(self):
        db = self.database()
        session = self.holder(db)

        got, took = self.run_job(db)
        self.assertEqual((got["deletion_receipts"], got["ai_requests"], got["ownerless_purchases"]), (2, 1, 1), got)
        self.assertLess(took, 10)
        self.assertEqual(self.left(db), "receipt-held | 14100000-0000-4000-8000-0000000000a1 | held")

        session.communicate("commit;\n", timeout=60)
        self.assertEqual(session.returncode, 0)

        got, _ = self.run_job(db)
        self.assertEqual((got["deletion_receipts"], got["ai_requests"], got["ownerless_purchases"]), (1, 1, 1), got)
        self.assertEqual(self.left(db), "|  |")


if __name__ == "__main__":
    unittest.main()
