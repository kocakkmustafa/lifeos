#!/usr/bin/env python3
"""L2-124: each new root carries the root before it, closed under the new one (20261224410000).

On a throwaway PostgreSQL with the set-up of test_sync_root_next.py (every request its own psql session with the
rights of a signed-in account). The closed value is made by the app (syncRootSealPrevious,
lib/core/sync/sync_root_gate.dart; test/core/sync/sync_root_chain_test.dart opens it); the server only stores it,
so a value of the right form stands in for it here. The last test takes each protection of the migration out once
and shows that the test written for it fails then.
"""
import importlib.util
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("sync_root_next", ROOT / "tool/tests/test_sync_root_next.py")
nextroot = importlib.util.module_from_spec(spec)
spec.loader.exec_module(nextroot)
replay = nextroot.replay

KEY = "20261224410000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_root_chain.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_root_chain.sql"
A, B, OTHER = nextroot.A, nextroot.B, nextroot.OTHER
root_key = nextroot.root_key
SEALED = "S" * 79 + "A"


def claim(owner, version, key, before=None, sealed=SEALED, **extra):
    """A claim as the app sends it: with the root before closed under the new one ([sealed]; None leaves it out)."""
    text = nextroot.claim(owner, version, key, before=before, **extra)
    if sealed is None:
        return text
    return text.replace(") values (", ", prev_root_sealed_b64) values (", 1).replace(
        ") returning 'claimed'", f", '{sealed}') returning 'claimed'")


class RootChain(nextroot.NextRoot):
    def database(self):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        if self.migrations is None:
            db.migrate(until=KEY)
        else:
            db.migrate(until=BEFORE)
            db.migrate(self.migrations, after=BEFORE)
        db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
        db.sql("insert into auth.sessions (id, user_id, created_at) values"
               f" ('{nextroot.NEW}', '{A}', now() - interval '1 minute'),"
               f" ('{OTHER}', '{B}', now() - interval '1 minute')")
        self.assertEqual(self.does(db, claim(A, 1, root_key(1), sealed=None, check="C")), "claimed")
        return db

    def test_a_next_root_carries_the_root_before_it(self):
        db = self.database()
        self.now = db.sql("select extract(epoch from now())")
        one, two = root_key(1), root_key(2)
        for text, code in (
                (claim(A, 2, two, before=one, sealed=None), "22023"),         # without the root before
                (claim(A, 2, two, before=one, sealed="S" * 79), "23514"),     # not the closed form
                (claim(A, 2, two, before=one, sealed="S" * 79 + "="), "23514"),
                (claim(B, 1, one), "22023")):                                 # a first root has none before it
            with self.subTest(text=text[-140:]), self.assertRaisesRegex(replay.Failed, code):
                self.act(db, text, OTHER if f"'{B}'" in text else nextroot.NEW, B if f"'{B}'" in text else A)
        self.assertEqual(db.sql("select count(*) from public.sync_root_claims"), "1")
        self.assertEqual(self.does(db, claim(A, 2, two, before=one)), "claimed")
        # The owner reads it back for the device that joins later; nobody else sees it.
        self.assertEqual(self.act(db, "select string_agg(key_version || ':' || coalesce(prev_root_sealed_b64, '-'),"
                                      " ',' order by key_version) from public.sync_root_claims"), f"1:-,2:{SEALED}")
        self.assertEqual(self.act(db, "select count(*) from public.sync_root_claims", OTHER, B), "0")
        # Stored once, never changed.
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, "update public.sync_root_claims set prev_root_sealed_b64 = null where key_version = 2")
        self.assertEqual(db.sql("select count(*) from public.sync_root_claims where prev_root_sealed_b64 is not null"),
                         "1")

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        self.now = db.sql("select extract(epoch from now())")
        db.file(BACK)
        self.assertEqual(db.sql("select count(*) from information_schema.columns where table_schema = 'public'"
                                " and table_name = 'sync_root_claims' and column_name = 'prev_root_sealed_b64'"), "0")
        # The guard of 20261224400000 is back: a next root goes in without the root before.
        self.assertEqual(self.does(db, claim(A, 2, root_key(2), before=root_key(1), sealed=None)), "claimed")
        db.file(MIGRATION)
        self.assertEqual(self.does(db, claim(A, 3, root_key(3), before=root_key(2))), "claimed")
        # A claim that carries the root before stops the way back, and nothing is changed by the attempt.
        with self.assertRaisesRegex(replay.Failed, "no way back"):
            db.file(BACK)
        self.assertEqual(db.sql("select string_agg(key_version || ':' || (prev_root_sealed_b64 is not null),"
                                " ',' order by key_version) from public.sync_root_claims"), "1:false,2:false,3:true")


class NextRootOnTheNewestGuard(nextroot.NextRoot):
    """The rules of 20261224400000 (proof, next version, one winner, ending the other sign-ins, the order with
    writes) once more on the guard this migration writes anew, with the root before carried along."""

    def setUp(self):
        super().setUp()
        nextroot.SEALED = SEALED
        self.addCleanup(setattr, nextroot, "SEALED", None)

    # The way back of 20261224400000 runs only after the one of this migration (test_the_way_back_and_forward_again
    # of RootChain covers that order).
    test_the_way_back_and_forward_again = None

    def database(self):
        saved = nextroot.KEY
        nextroot.KEY = KEY
        try:
            return nextroot.NextRoot.database(self)
        finally:
            nextroot.KEY = saved


CARRIES = "test_a_next_root_carries_the_root_before_it"
MUTATIONS = [
    ("  if new.prev_root_sealed_b64 is null then", "  if false then", CARRIES),
    ("    if v_proof is not null or new.prev_root_sealed_b64 is not null then", "    if v_proof is not null then",
     CARRIES),
    ("check (prev_root_sealed_b64 ~ '^[A-Za-z0-9_-]{80}$')", "check (true)", CARRIES),
]


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        for old, new, name in MUTATIONS:
            with self.subTest(old=old[:60]), tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                mutated = type("Mutated", (RootChain,), {"migrations": pathlib.Path(folder),
                                                         "tools": replay.server_tools()})
                result = unittest.TestResult()
                mutated(name).run(result)
                self.assertEqual(result.errors, [], f"{name} broke instead of failing: {old!r}")
                self.assertGreaterEqual(len(result.failures), 1, f"{name} did not notice: {old!r}")


# The tests of the base classes run in their own files.
for base in (nextroot.NextRoot, nextroot.signin.SignIn):
    for name in [n for n in dir(base) if n.startswith("test_")]:
        if name not in vars(RootChain):
            setattr(RootChain, name, None)
del base

if __name__ == "__main__":
    unittest.main(verbosity=2)
