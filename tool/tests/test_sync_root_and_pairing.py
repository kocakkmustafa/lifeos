#!/usr/bin/env python3
"""L2-123: one root key per account and a pairing that is good once, with requests that really run side by side.

Every request is its own psql session with the rights of a signed-in account, on a throwaway PostgreSQL
(supabase/local/replay.py). The last test takes each protection of the migration out once and shows
that the test written for it fails then.
"""
import importlib.util
import json
import pathlib
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

KEY = "20261223234500"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_root_claim.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_root_claim.sql"
A, B = (f"a1230000-0000-4000-8000-00000000000{n}" for n in (1, 2))
CLAIMS = "public.sync_root_claims"
SESSIONS = "public.sync_pairing_sessions"
DEVICES = 6
PUBLIC_KEY = "A" * 43
DIGEST = "D" * 43
SEALED = "S" * 80


def check(n):
    return f"{n:043d}"


def claim(owner, n, origin="new"):
    return (f"insert into {CLAIMS} (user_id, key_version, key_check_b64, origin)"
            f" values ('{owner}', 1, '{check(n)}', '{origin}') returning 'claimed'")


def approve(session, device):
    return (f"update {SESSIONS} set approver_device_id = '{device}', approver_public_key_b64 = '{PUBLIC_KEY}',"
            f" approved_wrapper_b64 = '{SEALED}' where id = '{session}' returning 'approved'")


def consume(session):
    return f"update {SESSIONS} set consumed_at = now() where id = '{session}' returning 'consumed'"


class RootAndPairing(unittest.TestCase):
    migrations = None  # a folder with a changed migration, for the last test

    @classmethod
    def setUpClass(cls):
        tools = replay.server_tools()
        if tools is None:
            raise unittest.SkipTest("no Postgres server tools")
        cls.tools = tools

    def database(self, until="~"):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        if self.migrations is None:
            db.migrate(until=until)
        else:
            db.migrate(until=BEFORE)
            db.migrate(self.migrations, after=BEFORE, until=until)
        db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
        return db

    def session(self, db, text, owner=A):
        claims = json.dumps({"sub": owner, "role": "authenticated"}, separators=(",", ":"))
        return subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-At", "-h", str(db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose", "-c", text],
            env={**db.env, "PGOPTIONS": f"-c request.jwt.claims={claims} -c role=authenticated"},
            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)

    def act(self, db, text, owner=A):
        done = self.session(db, text, owner)
        out = done.communicate(timeout=60)[0].strip()
        if done.returncode:
            raise replay.Failed(out)
        return out

    def side_by_side(self, db, table, statements, owners=None):
        """All statements stand at the table before the first may go on; their answers."""
        gate = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env=db.env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        gate.stdin.write(f"begin; lock table {table} in access exclusive mode;\n")
        gate.stdin.flush()
        for _ in range(600):
            if db.sql("select count(*) from pg_locks where mode = 'AccessExclusiveLock' and granted"
                      f" and relation = '{table}'::regclass") == "1":
                break
            db.sql("select pg_sleep(0.05)")
        else:
            self.fail("the gate never closed")
        owners = owners or [A] * len(statements)
        requests = [self.session(db, s, o) for s, o in zip(statements, owners)]
        for _ in range(600):
            if int(db.sql("select count(*) from pg_stat_activity where wait_event_type = 'Lock'")) >= len(requests):
                break
            db.sql("select pg_sleep(0.05)")
        else:
            self.fail("the requests never met at the lock")
        gate.communicate("commit;\n", timeout=60)
        return [r.communicate(timeout=60)[0].strip() for r in requests]

    def fixture(self, db, sql):
        """Rows a test needs, written past the triggers (as a restore would)."""
        db.sql(f"set session_replication_role = replica; {sql}")

    def record(self, db, owner):
        self.act(db, "insert into public.encrypted_sync_records (id, user_id, record_type, schema_version,"
                     " key_version, nonce_b64, ciphertext_b64, content_hash, device_id, updated_at)"
                     f" values (gen_random_uuid(), '{owner}', 'entry', 1, 1, 'n', 'c', 'h', 'd', now())", owner)

    def wrapper(self, db, owner):
        self.fixture(db, "insert into public.sync_recovery_wrappers (user_id, generation, key_version,"
                         f" wrapper_version, locator_b64, wrapper_b64) values ('{owner}', 1, 1, 1,"
                         f" '{'L' * 43}', 'W')")

    def pairing(self, db, owner=A, expired=False):
        if expired:
            return db.sql(f"insert into {SESSIONS} (user_id, requester_device_id, requester_public_key_b64,"
                          f" requester_key_digest_b64, created_at, expires_at) values ('{owner}', 'new-phone',"
                          f" '{PUBLIC_KEY}', '{DIGEST}', now() - interval '20 minutes', now() - interval '10 minutes')"
                          " returning id").splitlines()[0]
        return self.act(db, f"insert into {SESSIONS} (user_id, requester_device_id, requester_public_key_b64,"
                            f" requester_key_digest_b64) values ('{owner}', 'new-phone', '{PUBLIC_KEY}', '{DIGEST}')"
                            " returning id", owner).splitlines()[0]

    # 1. One root.

    def test_many_new_devices_at_once_one_root(self):
        db = self.database()
        answers = self.side_by_side(db, CLAIMS, [claim(A, n) for n in range(DEVICES)])
        self.assertEqual(answers.count("claimed"), 1, answers)
        self.assertEqual(sum("23505" in a for a in answers), DEVICES - 1, answers)
        winner = answers.index("claimed")
        self.assertEqual(self.act(db, f"select key_check_b64 from {CLAIMS}"), check(winner))

    def test_two_accounts_claim_side_by_side(self):
        db = self.database()
        answers = self.side_by_side(db, CLAIMS, [claim(A, 1), claim(B, 2)], owners=[A, B])
        self.assertEqual(answers, ["claimed", "claimed"])

    def test_a_new_root_is_refused_while_records_exist(self):
        db = self.database()
        self.record(db, A)
        with self.assertRaisesRegex(replay.Failed, "LR001"):
            self.act(db, claim(A, 1))
        # A key that was already there may still be named, once.
        self.assertEqual(self.act(db, claim(A, 1, "kept")), "claimed")
        # The records of another account do not stop this one.
        self.assertEqual(self.act(db, claim(B, 2), owner=B), "claimed")

    def test_a_new_root_is_refused_while_a_wrapper_exists(self):
        db = self.database()
        self.wrapper(db, A)
        with self.assertRaisesRegex(replay.Failed, "LR001"):
            self.act(db, claim(A, 1))

    def test_a_record_that_commits_first_stops_a_waiting_claim(self):
        db = self.database()
        holder = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env=db.env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        # Another claim of the account is under way and holds the account lock.
        holder.stdin.write("begin; select pg_advisory_xact_lock(hashtextextended("
                           f"'sync_root_claims:{A}', 0));\n")
        holder.stdin.flush()
        for _ in range(600):
            if int(db.sql("select count(*) from pg_locks where locktype = 'advisory' and granted")):
                break
            db.sql("select pg_sleep(0.05)")
        waiting = self.session(db, claim(A, 1))
        for _ in range(600):
            if int(db.sql("select count(*) from pg_stat_activity where wait_event_type = 'Lock'")):
                break
            db.sql("select pg_sleep(0.05)")
        self.record(db, A)
        holder.communicate("commit;\n", timeout=60)
        out = waiting.communicate(timeout=60)[0]
        self.assertIn("LR001", out)

    def test_a_claim_is_private_and_never_changes(self):
        db = self.database()
        self.act(db, claim(A, 1))
        self.assertEqual(self.act(db, f"select count(*) from {CLAIMS}", owner=B), "0")
        for text in (f"update {CLAIMS} set key_check_b64 = '{check(9)}'",
                     f"delete from {CLAIMS}",
                     claim(A, 2).replace(f"'{A}'", f"'{A}'"),):
            with self.assertRaises(replay.Failed):
                self.act(db, text)
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, claim(A, 3), owner=B)
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, f"insert into {CLAIMS} (user_id, key_version, key_check_b64, origin, created_at)"
                         f" values ('{B}', 1, '{check(1)}', 'new', now() - interval '1 year')", owner=B)
        self.assertEqual(self.act(db, f"select key_check_b64 from {CLAIMS}"), check(1))

    def test_only_version_one_and_a_check_of_the_right_form(self):
        db = self.database()
        for text in (claim(A, 1).replace(", 1, '", ", 2, '"),
                     claim(A, 1).replace(check(1), "short"),
                     claim(A, 1, "other")):
            with self.assertRaises(replay.Failed):
                self.act(db, text)

    def test_the_account_deletion_removes_the_claim(self):
        db = self.database()
        self.act(db, claim(A, 1))
        db.sql(f"delete from auth.users where id = '{A}'")
        self.assertEqual(db.sql(f"select count(*) from {CLAIMS}"), "0")

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        self.act(db, claim(A, 1))
        db.file(BACK)
        self.assertEqual(db.sql("select to_regclass('public.sync_root_claims') is null"), "t")
        self.assertEqual(db.sql("select count(*) from pg_proc where proname = 'sync_root_claims_guard'"), "0")
        db.migrate(after=BEFORE)
        self.assertEqual(self.act(db, claim(A, 2)), "claimed")

    # 2. A pairing is good once (the table of 20261203100000).

    def test_many_old_devices_approve_one_request_one_wins(self):
        db = self.database()
        session = self.pairing(db)
        answers = self.side_by_side(db, SESSIONS, [approve(session, f"old-{n}") for n in range(DEVICES)])
        self.assertEqual(answers.count("approved"), 1, answers)
        self.assertEqual(sum("55000" in a for a in answers), DEVICES - 1, answers)

    def test_many_consumers_side_by_side_one_wins_and_the_payload_goes(self):
        db = self.database()
        session = self.pairing(db)
        self.act(db, approve(session, "old-phone"))
        answers = self.side_by_side(db, SESSIONS, [consume(session) for _ in range(DEVICES)])
        self.assertEqual(answers.count("consumed"), 1, answers)
        self.assertEqual(sum("already consumed" in a for a in answers), DEVICES - 1, answers)
        self.assertEqual(self.act(db, f"select approved_wrapper_b64 is null from {SESSIONS}"), "t")

    def test_a_used_request_is_refused_again(self):
        db = self.database()
        session = self.pairing(db)
        self.act(db, approve(session, "old-phone"))
        self.act(db, consume(session))
        for text in (consume(session), approve(session, "old-phone")):
            with self.assertRaisesRegex(replay.Failed, "already consumed"):
                self.act(db, text)

    def test_an_expired_request_is_refused(self):
        db = self.database()
        session = self.pairing(db, expired=True)
        with self.assertRaisesRegex(replay.Failed, "expired"):
            self.act(db, approve(session, "old-phone"))

    def test_a_request_of_another_account_cannot_be_seen_approved_or_used(self):
        db = self.database()
        session = self.pairing(db)
        self.assertEqual(self.act(db, f"select count(*) from {SESSIONS}", owner=B), "0")
        self.assertEqual(self.act(db, approve(session, "foreign"), owner=B), "")
        self.act(db, approve(session, "old-phone"))
        self.assertEqual(self.act(db, consume(session), owner=B), "")
        self.assertEqual(self.act(db, f"select consumed_at is null from {SESSIONS}"), "t")

    def test_a_changed_request_is_refused(self):
        db = self.database()
        session = self.pairing(db)
        for column in ("requester_public_key_b64", "requester_key_digest_b64", "requester_device_id"):
            with self.assertRaises(replay.Failed):
                self.act(db, f"update {SESSIONS} set {column} = 'B{'x' * 42}' where id = '{session}'")
        self.act(db, approve(session, "old-phone"))
        with self.assertRaisesRegex(replay.Failed, "55000"):
            self.act(db, f"update {SESSIONS} set approved_wrapper_b64 = 'T' where id = '{session}'")


# Each protection of the migration, taken out once, and the test that must notice it.
MUTATIONS = [
    ("primary key (user_id, key_version)", "unique (user_id, key_version, key_check_b64)",
     "test_many_new_devices_at_once_one_root"),
    ("exists (select 1 from public.encrypted_sync_records r where r.user_id = new.user_id)\n       or ", "",
     "test_a_new_root_is_refused_while_records_exist"),
    ("\n       or exists (select 1 from public.sync_recovery_wrappers w where w.user_id = new.user_id)", "",
     "test_a_new_root_is_refused_while_a_wrapper_exists"),
    ("  perform pg_catalog.pg_advisory_xact_lock(\n    pg_catalog.hashtextextended('sync_root_claims:'"
     " || new.user_id::text, 0));\n", "", "test_a_record_that_commits_first_stops_a_waiting_claim"),
    ("  for select using (auth.uid() = user_id);", "  for select using (true);",
     "test_a_claim_is_private_and_never_changes"),
    ("check (key_version = 1)", "check (key_version >= 1)", "test_only_version_one_and_a_check_of_the_right_form"),
]


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        for old, new, name in MUTATIONS:
            with self.subTest(name), tempfile.TemporaryDirectory(prefix="lifeos-l2-123-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                case = type("Mutated", (RootAndPairing,), {"migrations": pathlib.Path(folder)})(name)
                result = unittest.TestResult()
                case.run(result)
                self.assertEqual(len(result.failures) + len(result.errors), 1,
                                 f"{name} did not notice: {old!r}")


if __name__ == "__main__":
    unittest.main(verbosity=2)
