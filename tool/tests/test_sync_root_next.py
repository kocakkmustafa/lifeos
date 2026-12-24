#!/usr/bin/env python3
"""L2-124: a new root key replaces the one before it in one step that only one device can win.

On a throwaway PostgreSQL (supabase/local/replay.py), every request its own psql session with the rights of a
signed-in account (the set-up of test_sync_sign_in.py). The proof of the root before is made here the way the app
makes it (HMAC-SHA256 under the root key, lib/core/sync/sync_root_gate.dart). The last test takes each protection
of the migration out once and shows that the test written for it fails then.
"""
import base64
import hashlib
import hmac
import importlib.util
import pathlib
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("sync_sign_in", ROOT / "tool/tests/test_sync_sign_in.py")
signin = importlib.util.module_from_spec(spec)
spec.loader.exec_module(signin)
replay = signin.replay

KEY = "20261224400000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_root_next.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_root_next.sql"
A, B = signin.A, signin.B
OLD, NEW, OTHER = signin.OLD, signin.NEW, signin.OTHER
FRESH = [f"a1240000-0000-4000-8000-0000000000c{n}" for n in range(4)]
record = signin.record


def b64(raw):
    return base64.urlsafe_b64encode(raw).rstrip(b"=").decode()


def root_key(n):
    return bytes([n]) * 31 + b"\x01"


def proof(key, owner, version):
    """The secret that proves [key] as the root of [version] (syncRootNextProof in the app)."""
    return b64(hmac.new(key, f"lifeos.sync-root.next.v1\0{owner}\0{version}".encode(), hashlib.sha256).digest())


def verifier(key, owner, version):
    secret = base64.urlsafe_b64decode(proof(key, owner, version) + "=")
    return b64(hashlib.sha256(b"lifeos.sync-root.next-verifier.v1\0" + secret).digest())


# Set by test_sync_root_chain.py, which runs these tests on the newest guard: a claim above version 1 then carries
# the root before it, as the app sends it (20261224410000).
SEALED = None


def claim(owner, version, key, before=None, origin=None, check="D"):
    """A claim of [version] for the root [key]; [before] is the root of the version before it."""
    origin = origin or ("next" if version > 1 else "new")
    columns = "user_id, key_version, key_check_b64, origin, next_verifier_b64"
    values = f"'{owner}', {version}, '{check * 43}', '{origin}', '{verifier(key, owner, version)}'"
    if SEALED is not None and version > 1:
        columns += ", prev_root_sealed_b64"
        values += f", '{SEALED}'"
    if before is not None:
        columns += ", prev_proof_b64"
        values += f", '{before if isinstance(before, str) else proof(before, owner, version - 1)}'"
    return f"insert into public.sync_root_claims ({columns}) values ({values}) returning 'claimed'"


def wrapper(owner, generation, version):
    return ("insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
            " locator_b64, wrapper_b64, rotation_verifier_b64) values"
            f" ('{owner}', {generation}, {version}, 1, '{'M' * 21}{generation}', 'W', '{'V' * 43}')"
            " returning 'wrapped'")


class NextRoot(signin.SignIn):
    def database(self):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        if self.migrations is None:
            # The state of this migration; 20261224410000 (test_sync_root_chain.py) adds the root before.
            db.migrate(until=KEY)
        else:
            db.migrate(until=BEFORE)
            db.migrate(self.migrations, after=BEFORE)
        db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
        db.sql("insert into auth.sessions (id, user_id, created_at) values"
               f" ('{OLD}', '{A}', now() - interval '1 hour'), ('{NEW}', '{A}', now() - interval '1 minute'),"
               f" ('{OTHER}', '{B}', now() - interval '1 minute'),"
               + ",".join(f" ('{s}', '{A}', now() - interval '2 minutes')" for s in FRESH))
        # The first root of A, claimed by a phone of A when the account was empty.
        self.assertEqual(self.does(db, claim(A, 1, root_key(1), check="C")), "claimed")
        db.sql(record(A))
        # One row of A in the other tables, so that a refused sign-in meets a row there (test_sync_sign_in.py).
        db.sql("set session_replication_role = replica;"
               " insert into public.sync_pairing_sessions (user_id, requester_device_id, requester_commitment_b64)"
               f" values ('{A}', 'seed', '{'K' * 43}');"
               " insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
               f" locator_b64, wrapper_b64) values ('{A}', 1, 1, 1, '{'L' * 22}', 'W')")
        return db

    def does(self, db, text, *args, **extra):
        """A request that must go through; its refusal is a failed test, not a broken one."""
        try:
            return self.act(db, text, *args, **extra)
        except replay.Failed as refusal:
            self.fail(f"refused: {refusal}")

    def amr(self):
        return {"amr": [{"method": "password", "timestamp": int(float(self.now))}]}

    def test_the_next_root_needs_the_proof_of_the_one_before_and_ends_the_other_sign_ins(self):
        db = self.database()
        self.now = db.sql("select extract(epoch from now())")
        one, two = root_key(1), root_key(2)
        # The proof is never stored, and a claim without a verifier is not let in under another name.
        self.assertEqual(db.sql("select count(*) from public.sync_root_claims"
                                " where next_verifier_b64 is not null and prev_proof_b64 is null"), "1")
        for text, code in (
                (claim(A, 2, two), "28000"),                      # no proof
                (claim(A, 2, two, before=root_key(9)), "28000"),  # the proof of another key
                (claim(A, 2, two, before="x" * 43), "28000"),
                (claim(A, 2, two, before="short"), "28000"),
                (claim(A, 3, two, before=one), "55000"),          # a version skipped
                (claim(A, 2, two, before=one, origin="new"), "22023"),
                (claim(A, 2, two, before=one, origin="kept"), "22023"),
                (claim(B, 1, one, before=one), "22023"),          # the first root has nothing before it
                (claim(B, 1, one, origin="next"), "22023"),
                (claim(B, 2, two, before=one), "55000")):          # a next root without a first one
            with self.subTest(text=text[-120:]), self.assertRaisesRegex(replay.Failed, code):
                self.act(db, text, OTHER if f"'{B}'" in text else NEW, B if f"'{B}'" in text else A)
        # A sign-in older than ten minutes may not replace the root, even with the key.
        with self.assertRaisesRegex(replay.Failed, "LS401"):
            self.act(db, claim(A, 2, two, before=one), OLD)
        self.assertEqual(self.does(db, record(A, 1), OLD), "written")
        # With the key and a fresh sign-in: the new root is in, the other sign-ins are ended with it.
        self.assertEqual(self.does(db, claim(A, 2, two, before=one)), "claimed")
        self.refused(db, OLD)
        self.refused(db, FRESH[0])
        self.assertEqual(self.act(db, "select string_agg(key_version || ':' || coalesce(prev_proof_b64, '-'),"
                                      " ',' order by key_version) from public.sync_root_claims"), "1:-,2:-")
        # The old root writes nothing more; its records stay readable; the new root writes.
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, record(A, 1))
        self.assertEqual(self.does(db, record(A, 2)), "written")
        self.assertEqual(self.act(db, "select string_agg(key_version::text, ',' order by key_version)"
                                      " from public.encrypted_sync_records"), "1,1,2")
        # And the root after it needs the proof of the new one, not of the first.
        with self.assertRaisesRegex(replay.Failed, "28000"):
            self.act(db, claim(A, 3, root_key(3), before=one))
        self.assertEqual(self.does(db, claim(A, 3, root_key(3), before=two)), "claimed")
        # A claim without a verifier ends the chain: no proof can follow it.
        self.assertEqual(self.does(db, claim(B, 1, one).replace(f"'{verifier(one, B, 1)}'", "null"), OTHER, B), "claimed")
        with self.assertRaisesRegex(replay.Failed, "22023"):
            self.act(db, claim(B, 2, two, before=one), OTHER, B)

    def test_of_devices_that_replace_the_root_at_the_same_moment_exactly_one_wins(self):
        db = self.database()
        writers = [self.session(db, claim(A, 2, root_key(2), before=root_key(1), check=c),
                                {"sub": A, "session_id": s}) for c, s in zip("EFGH", FRESH)]
        answers = [w.communicate(timeout=60)[0].strip() for w in writers]
        self.assertEqual(answers.count("claimed"), 1, answers)
        # The others met the winner: its claim (23505), or their sign-in already ended by it (LS401).
        for answer in answers:
            if answer != "claimed":
                self.assertRegex(answer, "23505|LS401")
        self.assertEqual(db.sql(f"select count(*) from public.sync_root_claims where user_id = '{A}'"
                                " and key_version = 2"), "1")
        winner = FRESH[answers.index("claimed")]
        self.assertEqual(self.does(db, record(A, 2), winner), "written")
        for loser in (s for s in FRESH if s != winner):
            self.refused(db, loser)
        # The winner's own sign-in, again with another key: the version is taken.
        with self.assertRaisesRegex(replay.Failed, "23505"):
            self.act(db, claim(A, 2, root_key(5), before=root_key(1), check="K"), winner)

    def test_a_recovery_wrapper_closes_the_current_root_only(self):
        db = self.database()
        self.now = db.sql("select extract(epoch from now())")
        self.assertEqual(self.does(db, wrapper(A, 2, 1), NEW, A, **self.amr()), "wrapped")
        self.does(db, claim(A, 2, root_key(2), before=root_key(1)))
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, wrapper(A, 3, 1), NEW, A, **self.amr())
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, wrapper(A, 3, 3), NEW, A, **self.amr())
        # Not in repeatable read: a claim written while it waited would be missed.
        with self.assertRaisesRegex(replay.Failed, "40001"):
            self.act(db, f"begin isolation level repeatable read; {wrapper(A, 3, 2)}; commit", NEW, A, **self.amr())
        self.assertEqual(self.does(db, wrapper(A, 3, 2), NEW, A, **self.amr()), "wrapped")
        # The wrappers of the first root stay; an account without a claim is not asked.
        self.assertEqual(self.act(db, "select string_agg(generation || ':' || key_version, ',' order by generation)"
                                      " from public.sync_recovery_wrappers"), "1:1,2:1,3:2")
        self.assertEqual(self.does(db, wrapper(B, 1, 7), OTHER, B, **self.amr()), "wrapped")

    def test_a_new_root_and_a_write_of_the_old_one_never_pass_each_other(self):
        db = self.database()
        self.now = db.sql("select extract(epoch from now())")
        # A phone of A writes a record of the old root and has not committed yet.
        holder = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env={**db.env, "PGOPTIONS": "-c role=authenticated -c request.jwt.claims="
                 f'{{"role":"authenticated","sub":"{A}","session_id":"{FRESH[0]}"}}'},
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        self.addCleanup(lambda: (holder.kill(), holder.wait()))
        holder.stdin.write(f"begin; {record(A, 1)};\n")
        holder.stdin.flush()
        self.wait_for(db, "select count(*) from pg_locks where locktype = 'advisory' and granted", holder)
        root = self.session(db, claim(A, 2, root_key(2), before=root_key(1)), {"sub": A, "session_id": NEW})
        self.addCleanup(lambda: (root.kill(), root.wait()))
        self.wait_for(db, "select count(*) from pg_stat_activity where wait_event_type = 'Lock'", root)
        self.assertIn("written", holder.communicate("commit;\n", timeout=60)[0])
        self.assertEqual(root.communicate(timeout=60)[0].strip(), "claimed")
        # Both are in, in this order: the record of the old root came before the new root.
        self.assertEqual(db.sql(f"select string_agg(key_version::text, ',' order by key_version)"
                                f" from public.encrypted_sync_records where user_id = '{A}'"), "1,1")
        # And a wrapper of the old root waits for a new root under way, then is refused.
        holder = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env=db.env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        self.addCleanup(lambda: (holder.kill(), holder.wait()))
        holder.stdin.write("begin; set session_replication_role = replica;"
                           f" select pg_advisory_xact_lock(hashtextextended('sync_root_claims:{A}', 0));"
                           " insert into public.sync_root_claims (user_id, key_version, key_check_b64, origin)"
                           f" values ('{A}', 3, '{'J' * 43}', 'next');\n")
        holder.stdin.flush()
        self.wait_for(db, "select count(*) from pg_locks where locktype = 'advisory' and granted", holder)
        writer = self.session(db, wrapper(A, 2, 2), {"sub": A, "session_id": NEW, **self.amr()})
        self.addCleanup(lambda: (writer.kill(), writer.wait()))
        self.wait_for(db, "select count(*) from pg_stat_activity where wait_event_type = 'Lock'", writer)
        holder.communicate("commit;\n", timeout=60)
        self.assertIn("LR004", writer.communicate(timeout=60)[0])
        self.assertEqual(db.sql("select count(*) from public.sync_recovery_wrappers"), "1")

    def wait_for(self, db, query, process):
        for _ in range(600):
            if int(db.sql(query)):
                return
            db.sql("select pg_sleep(0.05)")
            if process.poll() is not None:
                self.fail("it did not wait: " + process.communicate()[0])
        self.fail("it did not wait")

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        db.file(BACK)
        with self.assertRaisesRegex(replay.Failed, "sync_root_claims_key_version_check"):
            db.sql("set session_replication_role = replica; insert into public.sync_root_claims"
                   f" (user_id, key_version, key_check_b64, origin) values ('{A}', 2, '{'D' * 43}', 'new')")
        self.assertEqual(db.sql("select to_regprocedure('public.sync_recovery_wrappers_current_root()') is null"),
                         "t")
        db.file(MIGRATION)
        # The verifiers went with the way back: the root of A can no longer be followed by a proof.
        with self.assertRaisesRegex(replay.Failed, "22023"):
            self.act(db, claim(A, 2, root_key(2), before=root_key(1)))
        self.does(db, claim(B, 1, root_key(1)), OTHER, B)
        self.does(db, claim(B, 2, root_key(2), before=root_key(1)), OTHER, B)
        # A root after the first one stops the way back, and nothing is changed by the attempt.
        with self.assertRaisesRegex(replay.Failed, "no way back"):
            db.file(BACK)
        self.assertEqual(db.sql("select count(*) from public.sync_root_claims where next_verifier_b64 is not null"),
                         "2")


NEXT = "test_the_next_root_needs_the_proof_of_the_one_before_and_ends_the_other_sign_ins"
RACE = "test_of_devices_that_replace_the_root_at_the_same_moment_exactly_one_wins"
WRAP = "test_a_recovery_wrapper_closes_the_current_root_only"
ORDER = "test_a_new_root_and_a_write_of_the_old_one_never_pass_each_other"
MUTATIONS = [
    ("  new.prev_proof_b64 := null;\n", "", NEXT),
    ("  if (new.origin = 'next') is distinct from (new.key_version > 1) then", "  if false then", NEXT),
    ("    if v_proof is not null then", "    if false then", NEXT),
    ("  if new.key_version <> coalesce(v_current, 0) + 1 then", "  if false then", NEXT),
    ("  if v_verifier is null then", "  if false then", NEXT),
    ("  if v_proof is null or v_proof !~ '^[A-Za-z0-9_-]{43}$'\n", "  if v_proof is null\n", NEXT),
    ("          'base64'), '+/', '-_'), '=') is distinct from v_verifier then",
     "          'base64'), '+/', '-_'), '=') is null then", NEXT),
    ("    perform public.sync_end_other_sign_ins();\n", "    null;\n", NEXT),
    ("   where c.user_id = new.user_id and c.key_version = v_current;",
     "   where c.user_id = new.user_id and c.key_version = 1;", NEXT),
    ("  if new.key_version <= coalesce(v_current, 0) then", "  if new.key_version <= 0 then", RACE),
    ("  if v_current is not null and new.key_version is distinct from v_current then",
     "  if false then", WRAP),
    ("  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then", "  if false then", WRAP),
    ("  perform pg_catalog.pg_advisory_xact_lock_shared(\n"
     "    pg_catalog.hashtextextended('sync_root_claims:' || new.user_id::text, 0));\n", "", ORDER),
]


class SameValuesAsTheApp(unittest.TestCase):
    """The vector of test/core/sync/sync_root_next_test.dart: the app and this test make the same proof."""

    def test_proof_and_verifier_of_a_fixed_key(self):
        key, owner = bytes(range(32)), "a1230000-0000-4000-8000-0000000000a1"
        self.assertEqual(proof(key, owner, 1), "nNpG-6TiN7qtzAwu1hebd8zI86zpFLN4EXktx-ymyi4")
        self.assertEqual(verifier(key, owner, 1), "t8-y5bQQrF6nMS4fKi7F_BVTiSxg1PUBgga2MLNJFtw")
        self.assertEqual(verifier(key, owner, 2), "tnoUYV2F299k8k0S7oT2cGOnBDHRUzw4PApkrCforKk")


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        for old, new, name in MUTATIONS:
            with self.subTest(name=name, old=old[:60]), tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                mutated = type("Mutated", (NextRoot,), {"migrations": pathlib.Path(folder),
                                                        "tools": replay.server_tools()})
                result = unittest.TestResult()
                mutated(name).run(result)
                # A failed assertion, not a broken set-up: the test saw the protection missing.
                self.assertEqual(result.errors, [], f"{name} broke instead of failing: {old!r}")
                self.assertGreaterEqual(len(result.failures), 1, f"{name} did not notice: {old!r}")
        result = unittest.TestResult()
        type("Unchanged", (NextRoot,), {"tools": replay.server_tools()})(NEXT).run(result)
        self.assertTrue(result.wasSuccessful(), result.errors + result.failures)


# The tests of the base class run in their own file.
for name in [n for n in dir(signin.SignIn) if n.startswith("test_")]:
    if name not in vars(NextRoot):
        setattr(NextRoot, name, None)

if __name__ == "__main__":
    unittest.main(verbosity=2)
