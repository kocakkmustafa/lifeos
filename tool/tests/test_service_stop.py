#!/usr/bin/env python3
"""L2-223: the stop switch in separate sessions, after a restart, and its way back (no container, no network).

supabase/tests/service_stop_contract.sql proves the answers inside one transaction. This file proves what
a transaction cannot show: a turn of the switch counts for the next request of another session at once, it
stays after the database restarts, the account cannot turn it, and the way back leaves every right as it
was before the migration (and the migration can be applied again after it).
Prints how long each step took. Usage: python3 -I tool/tests/test_service_stop.py
"""
import importlib.util
import json
import os
import pathlib
import subprocess
import sys
import time
import unittest

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

KEY = "20261224000000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_service_stop_switch.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_service_stop_switch.sql"
A = "22300000-0000-4000-8000-000000000001"
RIGHTS = "select line from (select distinct r as line from ops_private.rights_now() r) x order by 1"


class StopSwitch(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tools = replay.server_tools()
        if tools is None:
            # A gate run must not pass without running: CI is set on every CI runner.
            if os.environ.get("CI"):
                raise RuntimeError("no Postgres server tools on a CI runner")
            raise unittest.SkipTest("no Postgres server tools")
        cls.tools = tools

    def database(self, until="~"):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        db.migrate(until=until)
        return db

    def account(self, db, text):
        """One request of a signed-in account in its own session: (ok, output)."""
        claims = json.dumps({"sub": A, "role": "authenticated", "session_id": A}, separators=(",", ":"))
        done = subprocess.run(
            [str(db.tools / "psql"), "-X", "-q", "-At", "-h", str(db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose", "-c", text],
            env={**db.env, "PGOPTIONS": f"-c request.jwt.claims={claims} -c role=authenticated"},
            stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
        return done.returncode == 0, (done.stdout + done.stderr).strip()

    def job(self, db, part):
        return db.sql(f"set role service_role; select public.service_open('{part}')")

    def test_next_request_restart_and_who_turns(self):
        db = self.database()
        db.sql(f"insert into auth.users (id) values ('{A}');"
               f" insert into auth.sessions (id, user_id) values ('{A}', '{A}');"
               f" insert into public.trackers (id, user_id, title) values (gen_random_uuid(), '{A}', 'x')")
        self.assertEqual(self.account(db, "select count(*) from public.trackers"), (True, "1"))

        started = time.monotonic()
        db.sql("select ops_private.service_stop(array['sync'], 'test')")
        ok, out = self.account(db, "select count(*) from public.trackers")
        took = time.monotonic() - started
        self.assertFalse(ok, out)
        self.assertIn("PT423", out)
        self.assertIn("service_paused", out)
        print(f"  sync stopped, next request of another session refused after {took * 1000:.0f} ms")
        self.assertEqual(self.job(db, "ai"), "t")

        started = time.monotonic()
        db.sql("select ops_private.service_stop(array['ai', 'external'])")
        self.assertEqual((self.job(db, "ai"), self.job(db, "external")), ("f", "f"))
        print(f"  ai and external stopped and read as stopped after {(time.monotonic() - started) * 1000:.0f} ms")

        started = time.monotonic()
        db._run([db.tools / "pg_ctl", "-D", db.dir / "pg", "-w", "-m", "fast", "restart"])
        print(f"  database restarted in {(time.monotonic() - started) * 1000:.0f} ms")
        self.assertFalse(self.account(db, "select count(*) from public.trackers")[0], "sync open after restart")
        self.assertEqual((self.job(db, "ai"), self.job(db, "external")), ("f", "f"))

        # An account cannot turn it, neither by function nor by table, nor read it.
        for attempt in ("select ops_private.service_resume()",
                        "update ops_private.service_stops set stopped = false where scope = 'sync'",
                        "select stopped from ops_private.service_stops",
                        "select public.service_open('sync')"):
            ok, out = self.account(db, attempt)
            self.assertFalse(ok, attempt)
            self.assertIn("42501", out, attempt)
        # Nor the job role of the functions.
        with self.assertRaises(replay.Failed):
            db.sql("set role service_role; select ops_private.service_resume()")
        with self.assertRaises(replay.Failed):
            db.sql("set role service_role; update ops_private.service_stops set stopped = false where scope = 'ai'")

        started = time.monotonic()
        db.sql("select ops_private.service_resume()")
        self.assertEqual(self.account(db, "select count(*) from public.trackers"), (True, "1"))
        self.assertEqual((self.job(db, "ai"), self.job(db, "external")), ("t", "t"))
        print(f"  all open again after {(time.monotonic() - started) * 1000:.0f} ms")

    def test_way_back_restores_every_right(self):
        db = self.database(until=BEFORE)
        before = db.sql(RIGHTS)
        started = time.monotonic()
        db._psql("--single-transaction", "-f", MIGRATION)
        applied = time.monotonic() - started
        self.assertNotEqual(db.sql(RIGHTS), before)
        started = time.monotonic()
        db._psql("--single-transaction", "-f", BACK)
        back = time.monotonic() - started
        self.assertEqual(db.sql(RIGHTS), before, "the way back left a right behind")
        db._psql("--single-transaction", "-f", MIGRATION)
        self.assertEqual(db.sql("select count(*) from ops_private.service_stops where not stopped"), "3")
        print(f"  migration {applied * 1000:.0f} ms, way back {back * 1000:.0f} ms, applied again")


if __name__ == "__main__":
    unittest.main(verbosity=2)
