#!/usr/bin/env python3
"""L2-124: a start over for an account whose newest root no device holds (20261224800000).

On a throwaway PostgreSQL with the set-up of test_sync_root_next.py (every request its own psql session with the
rights of a signed-in account). The last test takes each protection of the migration out once and shows that the
test written for it fails then.
"""
import importlib.util
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("sync_root_chain", ROOT / "tool/tests/test_sync_root_chain.py")
chain = importlib.util.module_from_spec(spec)
spec.loader.exec_module(chain)
nextroot = chain.nextroot
replay = nextroot.replay

KEY = "20261224800000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_root_restart.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_root_restart.sql"
A, B = nextroot.A, nextroot.B
OLD, NEW, OTHER, FRESH = nextroot.OLD, nextroot.NEW, nextroot.OTHER, nextroot.FRESH
root_key, record = nextroot.root_key, nextroot.record


def restart(owner, version, key, check="R", verifier=True, before=None, sealed=None):
    """A start over as the app sends it: no proof and no root before, a verifier for the root after it."""
    text = nextroot.claim(owner, version, key, before=before, origin="restart", check=check)
    if not verifier:
        text = text.replace(f"'{nextroot.verifier(key, owner, version)}'", "null")
    if sealed is not None:
        text = text.replace(") values (", ", prev_root_sealed_b64) values (", 1).replace(
            ") returning 'claimed'", f", '{sealed}') returning 'claimed'")
    return text


class Restart(nextroot.NextRoot):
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
               f" ('{OLD}', '{A}', now() - interval '1 hour'), ('{NEW}', '{A}', now() - interval '1 minute'),"
               f" ('{OTHER}', '{B}', now() - interval '1 minute'),"
               + ",".join(f" ('{s}', '{A}', now() - interval '2 minutes')" for s in FRESH))
        # The first root of A, made by the phone that was lost, and a record under it.
        self.assertEqual(self.does(db, chain.claim(A, 1, root_key(1), sealed=None, check="C")), "claimed")
        db.sql(record(A))
        db.sql("set session_replication_role = replica;"
               " insert into public.sync_pairing_sessions (user_id, requester_device_id, requester_commitment_b64)"
               f" values ('{A}', 'seed', '{'K' * 43}');"
               " insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
               f" locator_b64, wrapper_b64) values ('{A}', 1, 1, 1, '{'L' * 22}', 'W')")
        return db

    def test_a_start_over_needs_a_fresh_sign_in_ends_the_others_and_keeps_the_old_data(self):
        db = self.database()
        two = root_key(2)
        for text, code in (
                (restart(A, 2, two, verifier=False), "22023"),             # no root could follow it
                (restart(A, 2, two, before=root_key(1)), "22023"),         # it proves nothing
                (restart(A, 2, two, sealed=chain.SEALED), "22023"),        # it carries nothing
                (restart(A, 3, two), "55000"),                             # a version skipped
                (restart(B, 1, two), "22023"),                             # a first root is no start over
                (restart(B, 2, two), "55000")):                            # nothing to start over from
            with self.subTest(text=text[-140:]), self.assertRaisesRegex(replay.Failed, code):
                self.act(db, text, OTHER if f"'{B}'" in text else NEW, B if f"'{B}'" in text else A)
        # A sign-in older than ten minutes may not start over: a stolen sign-in cannot lock the person out.
        with self.assertRaisesRegex(replay.Failed, "LS401"):
            self.act(db, restart(A, 2, two), OLD)
        # The stop switch stops it like every other request of a phone.
        db.sql("select ops_private.service_stop(array['sync'], 'test')")
        with self.assertRaisesRegex(replay.Failed, "PT423"):
            self.act(db, restart(A, 2, two))
        db.sql("select ops_private.service_resume(array['sync'], 'test')")
        # A server path does not start over for the person.
        self.assertRegex(self.server(db, restart(A, 2, two)), "only the person may start over")
        self.assertEqual(db.sql(f"select count(*) from public.sync_root_claims where user_id = '{A}'"), "1")
        self.assertEqual(self.does(db, record(A, 1), OLD), "written")
        # With a fresh sign-in: the new root is in and every other sign-in is ended with it.
        self.assertEqual(self.does(db, restart(A, 2, two)), "claimed")
        self.refused(db, OLD)
        self.refused(db, FRESH[0])
        # The old root writes nothing more; the records and the wrapper under it stay as they are.
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, record(A, 1))
        self.assertEqual(self.does(db, record(A, 2)), "written")
        self.assertEqual(self.act(db, "select string_agg(key_version::text, ',' order by key_version)"
                                      " from public.encrypted_sync_records"), "1,1,2")
        self.assertEqual(self.act(db, "select count(*) from public.sync_recovery_wrappers where key_version = 1"),
                         "1")
        self.assertEqual(self.act(db, "select string_agg(key_version || ':' || origin || ':'"
                                      " || coalesce(prev_root_sealed_b64, '-'), ',' order by key_version)"
                                      " from public.sync_root_claims"), "1:new:-,2:restart:-")
        # A next root with the proof of the start over follows it; one of the root before does not.
        with self.assertRaisesRegex(replay.Failed, "28000"):
            self.act(db, chain.claim(A, 3, root_key(3), before=root_key(1)))
        self.assertEqual(self.does(db, chain.claim(A, 3, root_key(3), before=two)), "claimed")

    def test_the_wrappers_of_the_roots_below_a_start_over_are_never_removed(self):
        db = self.database()
        self.now = db.sql("select extract(epoch from now())")
        old = "set session_replication_role = replica; "
        db.sql(old + "update public.sync_recovery_wrappers set created_at = now() - interval '9 days'")
        db.sql(old + "insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
               f" locator_b64, wrapper_b64, created_at) values ('{A}', 2, 1, 1, '{'N' * 22}', 'W',"
               " now() - interval '8 days')")
        self.does(db, restart(A, 2, root_key(2)))
        db.sql(old + "insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
               f" locator_b64, wrapper_b64, created_at) values ('{A}', 3, 2, 1, '{'P' * 22}', 'W',"
               " now() - interval '8 days')")
        self.act(db, "delete from public.sync_recovery_wrappers where generation < 3 returning 1")
        self.assertEqual(db.sql("select string_agg(generation || ':' || key_version, ',' order by generation)"
                                " from public.sync_recovery_wrappers"), "1:1,2:1,3:2")
        # A wrapper of the root the start over made goes as before, once a newer one is seven days old.
        db.sql(old + "insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
               f" locator_b64, wrapper_b64, created_at) values ('{A}', 4, 2, 1, '{'Q' * 22}', 'W',"
               " now() - interval '8 days')")
        self.act(db, "delete from public.sync_recovery_wrappers where generation < 4 returning 1")
        self.assertEqual(db.sql("select string_agg(generation || ':' || key_version, ',' order by generation)"
                                " from public.sync_recovery_wrappers"), "1:1,2:1,4:2")

    def test_a_start_over_and_a_next_root_at_the_same_moment_have_one_winner(self):
        db = self.database()
        texts = [restart(A, 2, root_key(2), check="E"), chain.claim(A, 2, root_key(3), before=root_key(1), check="F"),
                 restart(A, 2, root_key(4), check="G"), chain.claim(A, 2, root_key(5), before=root_key(1), check="H")]
        writers = [self.session(db, t, {"sub": A, "session_id": s}) for t, s in zip(texts, FRESH)]
        answers = [w.communicate(timeout=60)[0].strip() for w in writers]
        self.assertEqual(answers.count("claimed"), 1, answers)
        for answer in answers:
            if answer != "claimed":
                self.assertRegex(answer, "23505|LS401")
        self.assertEqual(db.sql(f"select count(*) from public.sync_root_claims where user_id = '{A}'"
                                " and key_version = 2"), "1")
        winner = FRESH[answers.index("claimed")]
        self.assertEqual(self.does(db, record(A, 2), winner), "written")
        for loser in (s for s in FRESH if s != winner):
            self.refused(db, loser)

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        # No origin the rules do not know.
        self.assertRegex(self.server(db, "insert into public.sync_root_claims (user_id, key_version, key_check_b64,"
                                         f" origin) values ('{B}', 1, '{'Q' * 43}', 'bogus')"),
                         "sync_root_claims_origin_check")
        db.file(BACK)
        # The guard of 20261224410000 is back: no start over, a next root as before.
        with self.assertRaisesRegex(replay.Failed, "22023"):
            self.act(db, restart(A, 2, root_key(2)))
        db.file(MIGRATION)
        self.assertEqual(self.does(db, restart(A, 2, root_key(2))), "claimed")
        # A claim that started over stops the way back, and nothing is changed by the attempt.
        with self.assertRaisesRegex(replay.Failed, "no way back"):
            db.file(BACK)
        self.assertEqual(db.sql("select string_agg(origin, ',' order by key_version) from public.sync_root_claims"
                                f" where user_id = '{A}'"), "new,restart")


class NextRootOnTheNewestGuard(chain.NextRootOnTheNewestGuard):
    """The rules of a next root once more on the guard this migration writes anew."""

    def database(self):
        saved = nextroot.KEY
        nextroot.KEY = KEY
        try:
            return nextroot.NextRoot.database(self)
        finally:
            nextroot.KEY = saved


class ChainOnTheNewestGuard(chain.RootChain):
    """A next root carries the root before it, on the guard this migration writes anew."""

    test_the_way_back_and_forward_again = None

    def database(self):
        saved = chain.KEY
        chain.KEY = KEY
        try:
            return chain.RootChain.database(self)
        finally:
            chain.KEY = saved


START = "test_a_start_over_needs_a_fresh_sign_in_ends_the_others_and_keeps_the_old_data"
MUTATIONS = [
    ("  if (new.origin in ('next', 'restart')) is distinct from (new.key_version > 1) then",
     "  if (new.origin = 'next') is distinct from (new.key_version > 1) and new.origin <> 'restart' then", START),
    ("    if v_proof is not null or new.prev_root_sealed_b64 is not null then\n"
     "      raise exception 'a start over", "    if false then\n      raise exception 'a start over", START),
    ("    if new.next_verifier_b64 is null then", "    if false then", START),
    ("    if current_user <> 'authenticated' then", "    if false then", START),
    ("    perform public.sync_end_other_sign_ins();\n    return new;", "    return new;", START),
    ("  as restrictive for delete to authenticated", "  as permissive for delete to authenticated",
     "test_the_wrappers_of_the_roots_below_a_start_over_are_never_removed"),
    ("check (origin in ('new', 'kept', 'next', 'restart'))", "check (true)", "test_the_way_back_and_forward_again"),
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
                mutated = type("Mutated", (Restart,), {"migrations": pathlib.Path(folder),
                                                       "tools": replay.server_tools()})
                result = unittest.TestResult()
                mutated(name).run(result)
                self.assertEqual(result.errors, [], f"{name} broke instead of failing: {old!r}")
                self.assertGreaterEqual(len(result.failures), 1, f"{name} did not notice: {old!r}")


# The tests of the base classes run in their own files.
for base in (nextroot.NextRoot, nextroot.signin.SignIn):
    for name in [n for n in dir(base) if n.startswith("test_")]:
        if name not in vars(Restart):
            setattr(Restart, name, None)
for name in [n for n in dir(nextroot.signin.SignIn) if n.startswith("test_")]:
    if name not in vars(nextroot.NextRoot) and name not in vars(chain.RootChain):
        setattr(ChainOnTheNewestGuard, name, None)
del base

if __name__ == "__main__":
    unittest.main(verbosity=2)
