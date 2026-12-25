#!/usr/bin/env python3
"""L2-124: pairing version 2 on a throwaway PostgreSQL, with requests that really run side by side.

Commitment first, then the answer, then the key that must fit the commitment, then the yes and the use; every
step once; version 1 refused. Every request is its own psql session with the rights of a signed-in account
(supabase/local/replay.py). The last test takes each protection of the migration out once and shows that the
test written for it fails then. The phones' own checks: test/core/sync/sync_pairing*_test.dart.
"""
import base64
import hashlib
import importlib.util
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("root_and_pairing", ROOT / "tool/tests/test_sync_root_and_pairing.py")
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
replay = base.replay

KEY = "20261224100000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_pairing_v2.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_pairing_v2.sql"
A, B = base.A, base.B
SESSIONS = base.SESSIONS
DEVICES = 6


def b64(data):
    return base64.urlsafe_b64encode(data).decode().rstrip("=")


def key(n):
    return b64(hashlib.sha256(f"key {n}".encode()).digest())


def digest(k):
    return b64(hashlib.sha256(base64.urlsafe_b64decode(k + "=")).digest())


def commitment(owner, k):
    return b64(hashlib.sha256(b"lifeos.pairing.commit.v2\0" + owner.encode() + b"\0" + k.encode()).digest())


def answer(session, device, n=90):
    return (f"update {SESSIONS} set approver_device_id = '{device}', approver_public_key_b64 = '{key(n)}'"
            f" where id = '{session}' returning 'answered'")


def reveal(session, k, d=None):
    return (f"update {SESSIONS} set requester_public_key_b64 = '{k}', requester_key_digest_b64 = '{d or digest(k)}'"
            f" where id = '{session}' returning 'revealed'")


def approve(session, sealed="S" * 80):
    return f"update {SESSIONS} set approved_wrapper_b64 = '{sealed}' where id = '{session}' returning 'approved'"


def consume(session):
    return f"update {SESSIONS} set consumed_at = now() where id = '{session}' returning 'consumed'"


class PairingV2(unittest.TestCase):
    migrations = None  # a folder with a changed migration, for the last test

    @classmethod
    def setUpClass(cls):
        tools = replay.server_tools()
        if tools is None:
            raise unittest.SkipTest("no Postgres server tools")
        cls.tools = tools

    session = base.RootAndPairing.session
    act = base.RootAndPairing.act
    side_by_side = base.RootAndPairing.side_by_side
    fixture = base.RootAndPairing.fixture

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
        db.sql(f"insert into auth.sessions (id, user_id) values (\'{A}\', \'{A}\'), (\'{B}\', \'{B}\')")
        return db

    def request(self, db, owner=A, n=1):
        return self.act(db, f"insert into {SESSIONS} (user_id, requester_device_id, requester_commitment_b64)"
                            f" values ('{owner}', 'new-phone', '{commitment(owner, key(n))}') returning id",
                        owner).splitlines()[0]

    def revealed(self, db):
        session = self.request(db)
        self.act(db, answer(session, "old-phone"))
        self.act(db, reveal(session, key(1)))
        return session

    def test_many_old_devices_answer_one_request_one_wins(self):
        db = self.database()
        session = self.request(db)
        answers = self.side_by_side(db, SESSIONS, [answer(session, f"old-{n}", 90 + n) for n in range(DEVICES)])
        self.assertEqual(answers.count("answered"), 1, answers)
        self.assertEqual(sum("55000" in a for a in answers), DEVICES - 1, answers)

    def test_the_key_opens_only_after_an_answer_and_must_fit_the_commitment(self):
        db = self.database()
        session = self.request(db)
        with self.assertRaisesRegex(replay.Failed, "55000"):
            self.act(db, reveal(session, key(1)))
        with self.assertRaisesRegex(replay.Failed, "55000"):
            self.act(db, f"update {SESSIONS} set approver_device_id = 'old-phone', approver_public_key_b64 ="
                         f" '{key(90)}', requester_public_key_b64 = '{key(2)}', requester_key_digest_b64 ="
                         f" '{digest(key(2))}' where id = '{session}'")
        self.act(db, answer(session, "old-phone"))
        for text in (reveal(session, key(2)), reveal(session, key(1), digest(key(2))), reveal(session, key(1) + "=")):
            with self.assertRaisesRegex(replay.Failed, "LR003"):
                self.act(db, text)
        self.assertEqual(self.act(db, reveal(session, key(1))), "revealed")
        self.assertEqual(self.act(db, f"select requester_key_digest_b64 from {SESSIONS}"), digest(key(1)))
        with self.assertRaisesRegex(replay.Failed, "55000"):
            self.act(db, reveal(session, key(1)))

    def test_many_reveals_side_by_side_one_wins(self):
        db = self.database()
        session = self.request(db)
        self.act(db, answer(session, "old-phone"))
        texts = [reveal(session, key(1)) for _ in range(DEVICES - 2)] + [reveal(session, key(3)), reveal(session, key(4))]
        answers = self.side_by_side(db, SESSIONS, texts)
        self.assertEqual(answers.count("revealed"), 1, answers)
        self.assertEqual(self.act(db, f"select requester_public_key_b64 from {SESSIONS}"), key(1))

    def test_no_yes_before_the_key_is_open_and_one_after(self):
        db = self.database()
        session = self.request(db)
        self.act(db, answer(session, "old-phone"))
        with self.assertRaisesRegex(replay.Failed, "55000"):
            self.act(db, approve(session))
        self.act(db, reveal(session, key(1)))
        answers = self.side_by_side(db, SESSIONS, [approve(session, f"{n}" * 80) for n in range(DEVICES)])
        self.assertEqual(answers.count("approved"), 1, answers)
        for column, value in (("approver_public_key_b64", key(7)), ("requester_public_key_b64", key(1)),
                              ("approver_device_id", "other")):
            with self.assertRaisesRegex(replay.Failed, "55000"):
                self.act(db, f"update {SESSIONS} set {column} = '{value}x' where id = '{session}'"
                         if column == "requester_public_key_b64" else
                         f"update {SESSIONS} set {column} = '{value}' where id = '{session}'")

    def test_many_consumers_one_wins_and_the_payload_goes(self):
        db = self.database()
        session = self.revealed(db)
        self.act(db, approve(session))
        answers = self.side_by_side(db, SESSIONS, [consume(session) for _ in range(DEVICES)])
        self.assertEqual(answers.count("consumed"), 1, answers)
        self.assertEqual(self.act(db, f"select approved_wrapper_b64 is null from {SESSIONS}"), "t")
        for text in (consume(session), approve(session), answer(session, "late")):
            with self.assertRaisesRegex(replay.Failed, "already consumed"):
                self.act(db, text)

    def test_version_one_is_refused(self):
        db = self.database()
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, f"insert into {SESSIONS} (user_id, requester_device_id, requester_public_key_b64,"
                         f" requester_key_digest_b64) values ('{A}', 'new-phone', '{key(1)}', '{digest(key(1))}')")
        with self.assertRaisesRegex(replay.Failed, "LR002"):
            self.act(db, f"insert into {SESSIONS} (user_id, requester_device_id) values ('{A}', 'new-phone')")
        with self.assertRaisesRegex(replay.Failed, "version 1 is no longer accepted"):
            db.sql(f"insert into {SESSIONS} (user_id, pairing_version, requester_device_id, requester_public_key_b64,"
                   f" requester_key_digest_b64) values ('{A}', 1, 'new-phone', '{key(1)}', '{digest(key(1))}')")
        self.fixture(db, f"insert into {SESSIONS} (id, user_id, pairing_version, requester_device_id,"
                         f" requester_public_key_b64, requester_key_digest_b64) values"
                         f" ('a1240000-0000-4000-8000-000000000001', '{A}', 1, 'new-phone', '{key(1)}', '{digest(key(1))}')")
        with self.assertRaisesRegex(replay.Failed, "LR002"):
            self.act(db, f"update {SESSIONS} set approver_device_id = 'old', approver_public_key_b64 = '{key(9)}',"
                         " approved_wrapper_b64 = 'S' where id = 'a1240000-0000-4000-8000-000000000001'")

    def test_an_ended_or_foreign_request_takes_no_step(self):
        db = self.database()
        session = self.request(db)
        self.assertEqual(self.act(db, f"select count(*) from {SESSIONS}", owner=B), "0")
        self.assertEqual(self.act(db, answer(session, "foreign"), owner=B), "")
        # One request before each later step: the key, the yes, the use.
        answered = self.request(db, n=3)
        self.act(db, answer(answered, "old-phone"))
        opened = self.request(db, n=4)
        self.act(db, answer(opened, "old-phone"))
        self.act(db, reveal(opened, key(4)))
        approved = self.request(db, n=5)
        self.act(db, answer(approved, "old-phone"))
        self.act(db, reveal(approved, key(5)))
        self.act(db, approve(approved))
        before = self.act(db, f"select string_agg(t::text, '|' order by id) from {SESSIONS} t")
        db.sql(f"set session_replication_role = replica; update {SESSIONS} set created_at = now() - interval"
               " '20 minutes', expires_at = now() - interval '10 minutes'")
        ended = self.act(db, f"select string_agg(t::text, '|' order by id) from {SESSIONS} t")
        self.assertNotEqual(before, ended)
        for step in (answer(session, "old-phone"), reveal(answered, key(3)), approve(opened), consume(approved)):
            with self.subTest(step.split(" set ")[1][:30]), self.assertRaisesRegex(replay.Failed, "expired"):
                self.act(db, step)
        self.assertEqual(self.act(db, f"select string_agg(t::text, '|' order by id) from {SESSIONS} t"), ended,
                         "an ended request keeps every value as it was")

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        session = self.request(db)
        with self.assertRaisesRegex(replay.Failed, "version 2 is live"):
            db.file(BACK)
        db.sql(f"set session_replication_role = replica; update {SESSIONS} set created_at = now() - interval"
               f" '20 minutes', expires_at = now() - interval '10 minutes' where id = '{session}'")
        db.file(BACK)
        self.assertEqual(db.sql(f"select count(*) from {SESSIONS}"), "0")
        self.act(db, f"insert into {SESSIONS} (user_id, requester_device_id, requester_public_key_b64,"
                     f" requester_key_digest_b64) values ('{A}', 'new-phone', '{key(1)}', '{digest(key(1))}')")
        db.migrate(after=BEFORE, until=KEY)
        self.assertEqual(db.sql(f"select pairing_version from {SESSIONS}"), "1")
        self.request(db)


# Each protection of the migration, taken out once, and the test that must notice it.
MUTATIONS = [
    ("         'base64'), '+/', '-_'), '=') is distinct from old.requester_commitment_b64 then",
     "         'base64'), '+/', '-_'), '=') is null then",
     "test_the_key_opens_only_after_an_answer_and_must_fit_the_commitment"),
    ("       or new.requester_public_key_b64 is not null\n       or new.requester_key_digest_b64 is not null\n"
     "       or new.approved_wrapper_b64 is not null or new.consumed_at is not null then\n"
     "      raise exception 'an answer carries",
     "       or new.approved_wrapper_b64 is not null or new.consumed_at is not null then\n"
     "      raise exception 'an answer carries",
     "test_the_key_opens_only_after_an_answer_and_must_fit_the_commitment"),
    ("  if old.answered_at is null then\n    -- (a) answer", "  if false then\n    -- (a) answer",
     "test_many_old_devices_answer_one_request_one_wins"),
    ("    if new.pairing_version is distinct from 2\n       or new.requester_commitment_b64 is null",
     "    if new.requester_commitment_b64 is null and false", "test_version_one_is_refused"),
    ("  if old.pairing_version is distinct from 2 then\n    raise", "  if false then\n    raise",
     "test_version_one_is_refused"),
    ("revoke insert (requester_public_key_b64, requester_key_digest_b64)\n  on public.sync_pairing_sessions"
     " from authenticated;", "", "test_version_one_is_refused"),
    ("  if old.requester_public_key_b64 is null then\n    -- (b) reveal", "  if true then\n    -- (b) reveal",
     "test_many_reveals_side_by_side_one_wins"),
    ("  if old.expires_at <= pg_catalog.now() then\n    raise", "  if false then\n    raise",
     "test_an_ended_or_foreign_request_takes_no_step"),
]


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        for old, new, name in MUTATIONS:
            with self.subTest(name), tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                # The tools are given here: run() alone does not call setUpClass.
                case = type("Mutated", (PairingV2,), {"migrations": pathlib.Path(folder),
                                                    "tools": replay.server_tools()})(name)
                result = unittest.TestResult()
                case.run(result)
                # A failed assertion, not a broken set-up: the test saw the protection missing.
                self.assertEqual(result.errors, [], f"{name} broke instead of failing: {old!r}")
                self.assertGreaterEqual(len(result.failures), 1, f"{name} did not notice: {old!r}")


if __name__ == "__main__":
    unittest.main(verbosity=2)
