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
        # The check comes before the guard: a claim for another account learns nothing of that account's
        # state (here the guard would answer that B has no start over to take back) and ends no sign-in.
        back = nextroot.claim(B, 2, nextroot.root_key(2), origin="back")
        with self.assertRaisesRegex(replay.Failed, "names the account that sends it"):
            self.act(db, back, NEW, A)
        self.assertEqual(db.sql(f"select count(*) from {CLAIMS} where user_id = '{B}'"), "1")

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


# The check taken out, and the check moved behind the guard: each must make the test fail.
MUTATIONS = [
    ("     and new.user_id is distinct from auth.uid() then", "     and false then"),
    ("create trigger trg_sync_root_claims_a_owner", "create trigger trg_sync_root_claims_z_owner"),
]
NAME = "test_a_claim_names_the_account_that_sends_it"


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        for old, new in MUTATIONS:
            with self.subTest(old=old[:60]), tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                mutated = type("Mutated", (ClaimOwner,), {"migrations": pathlib.Path(folder),
                                                          "tools": replay.server_tools()})
                result = unittest.TestResult()
                mutated(NAME).run(result)
                # A failed assertion, not a broken set-up: the test saw the protection missing.
                self.assertEqual(result.errors, [], f"broke instead of failing: {old!r}")
                self.assertGreaterEqual(len(result.failures), 1, f"did not notice: {old!r}")
        result = unittest.TestResult()
        type("Unchanged", (ClaimOwner,), {"tools": replay.server_tools()})(NAME).run(result)
        self.assertTrue(result.wasSuccessful(), result.errors + result.failures)


if __name__ == "__main__":
    unittest.main(verbosity=2)
