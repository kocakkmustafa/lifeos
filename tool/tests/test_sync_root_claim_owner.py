#!/usr/bin/env python3
"""L2-124: a root claim sent by a signed-in person names that person's account (20261224810000).

On a throwaway PostgreSQL with the set-up of test_sync_root_restart.py (every request its own psql session with
the rights of a signed-in account). The row rule of the claims already refuses another account; the test opens
that rule on purpose, so that it shows the database's own check. The last test takes the check out once and shows
that its test fails then.
"""
import importlib.util
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("sync_root_restart", ROOT / "tool/tests/test_sync_root_restart.py")
restart = importlib.util.module_from_spec(spec)
spec.loader.exec_module(restart)
nextroot, replay = restart.nextroot, restart.replay

KEY = "20261224810000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_root_claim_owner.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_root_claim_owner.sql"
A, B, NEW, OTHER = restart.A, restart.B, restart.NEW, restart.OTHER
CLAIMS = "public.sync_root_claims"
OPEN_RULE = (f"drop policy sync_root_claims_insert_own on {CLAIMS};"
             f" create policy sync_root_claims_insert_any on {CLAIMS} for insert with check (true)")


class ClaimOwner(unittest.TestCase):
    migrations = None  # a folder with a changed migration, for the last test

    setUpClass = classmethod(nextroot.NextRoot.setUpClass.__func__)
    session = nextroot.NextRoot.session
    act = nextroot.NextRoot.act

    def database(self):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        if self.migrations is None:
            db.migrate(until=KEY)
        else:
            db.migrate(until=BEFORE)
            db.migrate(self.migrations, after=BEFORE, until=KEY)
        db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
        db.sql("insert into auth.sessions (id, user_id, created_at) values"
               f" ('{NEW}', '{A}', now() - interval '1 minute'), ('{OTHER}', '{B}', now() - interval '1 minute')")
        return db

    def claim_of(self, owner):
        return nextroot.claim(owner, 1, nextroot.root_key(1), check="C")

    def test_a_claim_names_the_account_that_sends_it(self):
        db = self.database()
        db.sql(OPEN_RULE)
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, self.claim_of(B), NEW, A)
        self.assertEqual(db.sql(f"select count(*) from {CLAIMS}"), "0")
        # The person's own claim and a job of the server go through.
        self.assertEqual(self.act(db, self.claim_of(A), NEW, A), "claimed")
        self.assertEqual(db.sql(self.claim_of(B)), "claimed")

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        db.file(BACK)
        self.assertEqual(db.sql("select count(*) from pg_proc where proname = 'sync_root_claims_owner'"), "0")
        db.sql(OPEN_RULE)
        self.assertEqual(self.act(db, self.claim_of(B), NEW, A), "claimed")
        db.sql(f"set session_replication_role = replica; delete from {CLAIMS}; set session_replication_role = origin")
        db.migrate(after=BEFORE, until=KEY)
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, self.claim_of(B), NEW, A)


class EachProtectionCounts(unittest.TestCase):
    def test_the_check_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        old = "     and new.user_id is distinct from auth.uid() then"
        self.assertEqual(text.count(old), 1)
        with tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
            pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, "     and false then"),
                                                            encoding="utf-8")
            case = type("Mutated", (ClaimOwner,), {"migrations": pathlib.Path(folder)})(
                "test_a_claim_names_the_account_that_sends_it")
            result = unittest.TestResult()
            case.run(result)
            self.assertEqual(len(result.failures) + len(result.errors), 1, "the check was not noticed")


if __name__ == "__main__":
    unittest.main(verbosity=2)
