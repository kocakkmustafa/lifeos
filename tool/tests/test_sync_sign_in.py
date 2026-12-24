#!/usr/bin/env python3
"""L2-124: the server refuses an ended sign-in, an anonymous account and a record under an earlier root.

On a throwaway PostgreSQL (supabase/local/replay.py), every request its own psql session with the rights of a
signed-in account. A sign-in is a row of auth.sessions, as the auth service keeps it; its id travels in the
token as session_id. The last test takes each protection of the migration out once and shows that the test
written for it fails then.
"""
import importlib.util
import json
import pathlib
import subprocess
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("root_and_pairing", ROOT / "tool/tests/test_sync_root_and_pairing.py")
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
replay = base.replay

KEY = "20261224200000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_sync_sign_in_and_root_version.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_sync_sign_in_and_root_version.sql"
A, B = base.A, base.B
OLD, NEW, LATER, OTHER = (f"a1240000-0000-4000-8000-0000000000{n}" for n in ("a1", "a2", "a3", "b1"))
TABLES = ("encrypted_sync_records", "sync_pairing_sessions", "sync_root_claims", "sync_recovery_wrappers",
          "sync_access")


def record(owner, version=1):
    return ("insert into public.encrypted_sync_records (id, user_id, record_type, schema_version, key_version,"
            " nonce_b64, ciphertext_b64, content_hash, device_id, updated_at) values"
            f" (gen_random_uuid(), '{owner}', 'entry', 1, {version}, 'n', 'c', 'h', 'd', now()) returning 'written'")


class SignIn(unittest.TestCase):
    migrations = None  # a folder with a changed migration, for the last test

    @classmethod
    def setUpClass(cls):
        if replay.server_tools() is None:
            raise unittest.SkipTest("no Postgres server tools")
        cls.tools = replay.server_tools()

    def database(self):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        if self.migrations is None:
            db.migrate()
        else:
            db.migrate(until=BEFORE)
            db.migrate(self.migrations, after=BEFORE)
        db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
        # OLD signed in an hour ago, NEW a minute ago; OTHER is a sign-in of B.
        db.sql("insert into auth.sessions (id, user_id, created_at) values"
               f" ('{OLD}', '{A}', now() - interval '1 hour'), ('{NEW}', '{A}', now() - interval '1 minute'),"
               f" ('{OTHER}', '{B}', now() - interval '1 minute')")
        db.sql("insert into public.sync_root_claims (user_id, key_version, key_check_b64, origin)"
               f" values ('{A}', 1, '{'C' * 43}', 'new')")
        # One row of A in every table (the last three past their triggers): a policy's function is asked only when a
        # row is met, so a read of an empty table answers 0 and refuses nothing (no row to leak either).
        db.sql(record(A))
        db.sql("set session_replication_role = replica;"
               " insert into public.sync_pairing_sessions (user_id, requester_device_id, requester_commitment_b64)"
               f" values ('{A}', 'seed', '{'K' * 43}');"
               " insert into public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version,"
               f" locator_b64, wrapper_b64) values ('{A}', 1, 1, 1, '{'L' * 22}', 'W');"
               f" insert into public.sync_access values ('{A}', '-infinity', '{OLD}', now())")
        return db

    def session(self, db, text, claims):
        claims = json.dumps({"role": "authenticated", **claims}, separators=(",", ":"))
        return subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-At", "-h", str(db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose", "-c", text],
            env={**db.env, "PGOPTIONS": f"-c request.jwt.claims={claims} -c role=authenticated"},
            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)

    def act(self, db, text, session=NEW, owner=A, **extra):
        claims = {"sub": owner, **({} if session is None else {"session_id": session}), **extra}
        done = self.session(db, text, claims)
        out = done.communicate(timeout=60)[0].strip()
        if done.returncode:
            raise replay.Failed(out)
        return out

    def server(self, db, text):
        """A request of a server path (postgres); its refusal as text, so that a test can compare it."""
        try:
            return db.sql(text)
        except replay.Failed as refusal:
            return f"refused: {refusal}"

    def reads_all(self, db, session=NEW, **extra):
        return [self.act(db, f"select count(*) from public.{t}", session, **extra) for t in TABLES]

    def refused(self, db, session=NEW, owner=A, **extra):
        for t in TABLES:
            with self.assertRaisesRegex(replay.Failed, "LS401", msg=t):
                self.act(db, f"select count(*) from public.{t}", session, owner, **extra)
        with self.assertRaisesRegex(replay.Failed, "LS401"):
            self.act(db, record(owner), session, owner, **extra)

    def test_an_ended_sign_in_is_refused_at_once_while_the_other_one_works(self):
        db = self.database()
        self.assertEqual(self.act(db, record(A), OLD), "written")
        # A long reader of the old sign-in, then the auth service ends that sign-in.
        db.sql(f"delete from auth.sessions where id = '{OLD}'")
        self.refused(db, OLD)
        self.assertEqual(self.reads_all(db), ["2", "1", "1", "1", "1"])
        self.assertEqual(self.act(db, record(A)), "written")

    def test_ending_other_sign_ins_keeps_the_caller_and_lets_a_later_sign_in_in(self):
        db = self.database()
        # The stop switch stops it like every other request of a phone.
        db.sql("select ops_private.service_stop(array['sync'], 'test')")
        with self.assertRaisesRegex(replay.Failed, "PT423"):
            self.act(db, "select public.sync_end_other_sign_ins()")
        db.sql("select ops_private.service_resume(array['sync'], 'test')")
        # An old sign-in may not end the others: it could lock the owner out.
        with self.assertRaisesRegex(replay.Failed, "LS401"):
            self.act(db, "select public.sync_end_other_sign_ins()", OLD)
        writers = [self.session(db, "select public.sync_end_other_sign_ins() is not null",
                                {"sub": A, "session_id": NEW}) for _ in range(4)]
        self.assertEqual([w.communicate(timeout=60)[0].strip() for w in writers], ["t"] * 4)
        self.refused(db, OLD)
        self.assertEqual(self.act(db, record(A)), "written")
        db.sql(f"insert into auth.sessions (id, user_id) values ('{LATER}', '{A}')")
        self.assertEqual(self.act(db, record(A), LATER), "written")
        # Ending again from the later sign-in: the one kept before is ended now.
        self.act(db, "select public.sync_end_other_sign_ins()", LATER)
        self.refused(db, NEW)
        self.assertEqual(self.act(db, f"select kept_session_id from public.sync_access", LATER), LATER)
        # The account's row is its own: B reads nothing, nobody writes it.
        self.assertEqual(self.act(db, "select count(*) from public.sync_access", OTHER, B), "0")
        for text in (f"update public.sync_access set sessions_from = now() - interval '1 day'",
                     f"insert into public.sync_access values ('{A}', now(), '{OLD}', now())",
                     "delete from public.sync_access"):
            with self.assertRaisesRegex(replay.Failed, "42501"):
                self.act(db, text, LATER)
        # The row goes with the account.
        self.assertEqual(self.server(db, f"delete from auth.users where id = '{A}';"
                                         " select count(*) from public.sync_access"), "0")

    def test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused(self):
        db = self.database()
        self.refused(db, None)
        self.refused(db, "not-a-uuid")
        self.refused(db, OTHER)  # a sign-in of B in a token of A
        self.refused(db, NEW, is_anonymous=True)
        db.sql(f"update auth.sessions set not_after = now() - interval '1 second' where id = '{OLD}'")
        self.refused(db, OLD)
        db.sql(f"update auth.users set banned_until = now() + interval '1 day' where id = '{A}'")
        self.refused(db, NEW)
        db.sql(f"update auth.users set banned_until = null, is_anonymous = true where id = '{A}'")
        self.refused(db, NEW)
        db.sql(f"update auth.users set is_anonymous = false, deleted_at = now() where id = '{A}'")
        self.refused(db, NEW)

    def test_a_record_under_an_earlier_root_is_refused_and_old_ones_stay_readable(self):
        db = self.database()
        self.assertEqual(self.act(db, record(A, 1)), "written")
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, record(A, 2))
        # A later root of the account, a claim written past its version check for the test.
        db.sql("alter table public.sync_root_claims drop constraint sync_root_claims_key_version_check;"
               " set session_replication_role = replica; insert into public.sync_root_claims"
               f" (user_id, key_version, key_check_b64, origin) values ('{A}', 2, '{'D' * 43}', 'new')")
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, record(A, 1))
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, "update public.encrypted_sync_records set revision = revision + 1, content_hash = 'x'")
        self.assertEqual(self.act(db, record(A, 2)), "written")
        self.assertEqual(self.act(db, "select string_agg(key_version::text, ',' order by key_version)"
                                      " from public.encrypted_sync_records"), "1,1,2")
        # A server path is not asked; an old record written again under the current root is let in.
        self.assertEqual(self.server(db, record(A, 1)), "written")
        self.act(db, "update public.encrypted_sync_records set key_version = 2, revision = revision + 1,"
                     " content_hash = 'y' where key_version = 1")
        self.assertEqual(self.act(db, "select string_agg(key_version::text, ',' order by key_version)"
                                      " from public.encrypted_sync_records"), "2,2,2,2")
        # A write in a repeatable read transaction would not see a claim written while it waited:
        # refused by the erasure guard of the table, which lets only read committed write.
        with self.assertRaisesRegex(replay.Failed, "40001"):
            self.act(db, f"begin isolation level repeatable read; {record(A, 2)}; commit")
        # An account without a claim keeps writing the records of a key from before claims.
        self.assertEqual(self.act(db, record(B, 7), OTHER, B), "written")

    def test_a_new_root_and_a_write_of_the_old_one_never_pass_each_other(self):
        db = self.database()
        holder = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env=db.env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        self.addCleanup(lambda: (holder.kill(), holder.wait()))
        # A new root of the account is under way: it holds the claim lock and has written its claim.
        db.sql("alter table public.sync_root_claims drop constraint sync_root_claims_key_version_check")
        holder.stdin.write("begin; set session_replication_role = replica;"
                           f" select pg_advisory_xact_lock(hashtextextended('sync_root_claims:{A}', 0));"
                           " insert into public.sync_root_claims (user_id, key_version, key_check_b64, origin)"
                           f" values ('{A}', 2, '{'D' * 43}', 'new');\n")
        holder.stdin.flush()
        for _ in range(600):
            if int(db.sql("select count(*) from pg_locks where locktype = 'advisory' and granted")):
                break
            db.sql("select pg_sleep(0.05)")
        writer = self.session(db, record(A, 1), {"sub": A, "session_id": NEW})
        self.addCleanup(lambda: (writer.kill(), writer.wait()))
        for _ in range(600):
            if int(db.sql("select count(*) from pg_stat_activity where wait_event_type = 'Lock'")):
                break
            db.sql("select pg_sleep(0.05)")
            if writer.poll() is not None:
                self.fail("the write did not wait for the new root: " + writer.communicate()[0])
        else:
            self.fail("the write did not wait for the new root")
        holder.communicate("commit;\n", timeout=60)
        self.assertIn("LR004", writer.communicate(timeout=60)[0])
        self.assertEqual(db.sql("select count(*) from public.encrypted_sync_records"), "1")

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        db.file(BACK)
        self.assertEqual(db.sql("select to_regclass('public.sync_access') is null"), "t")
        self.assertEqual(self.act(db, record(A, 5), OLD), "written")
        db.file(MIGRATION)
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, record(A, 5))


ANON = "test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused"
ENDED = "test_an_ended_sign_in_is_refused_at_once_while_the_other_one_works"
ENDING = "test_ending_other_sign_ins_keeps_the_caller_and_lets_a_later_sign_in_in"
ROOT = "test_a_record_under_an_earlier_root_is_refused_and_old_ones_stay_readable"
MUTATIONS = [
    ("     and u.deleted_at is null\n", "", ANON),
    ("  perform public.sync_open();\n", "", ENDING),
    ("  user_id uuid primary key references auth.users(id) on delete cascade,",
     "  user_id uuid primary key references auth.users(id),", ENDING),
    ("  if current_user <> 'authenticated' then", "  if false then", ROOT),
    # The policy of each table aimed at another role, so that it no longer applies to a phone.
    *((f"create policy sync_sign_in on public.{t} as restrictive for all to authenticated",
       f"create policy sync_sign_in on public.{t} as restrictive for all to service_role", ENDED) for t in TABLES),
    ("     and s.user_id = v_user\n", "", "test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused"),
    ("     and (s.not_after is null or s.not_after > pg_catalog.now())\n", "",
     "test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused"),
    ("     and u.is_anonymous = false\n", "", "test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused"),
    ("     or (pg_catalog.jsonb_typeof(v_claims -> 'is_anonymous') = 'boolean'\n"
     "         and (v_claims ->> 'is_anonymous')::boolean)\n", "",
     "test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused"),
    ("     and (u.banned_until is null or u.banned_until <= pg_catalog.now());",
     "     and true;", "test_no_sign_in_a_foreign_one_an_expired_one_and_an_anonymous_account_are_refused"),
    ("   where s.id = v_session::uuid\n", "   where true\n",
     "test_an_ended_sign_in_is_refused_at_once_while_the_other_one_works"),
    ("  if found and v_created < v_from and v_session::uuid is distinct from v_kept then",
     "  if false then", "test_ending_other_sign_ins_keeps_the_caller_and_lets_a_later_sign_in_in"),
    ("                    and s.created_at >= pg_catalog.now() - interval '10 minutes') then",
     "                    ) then", "test_ending_other_sign_ins_keeps_the_caller_and_lets_a_later_sign_in_in"),
    ("  if v_current is not null and new.key_version is distinct from v_current then",
     "  if false then", "test_a_record_under_an_earlier_root_is_refused_and_old_ones_stay_readable"),
    ("  perform pg_catalog.pg_advisory_xact_lock_shared(\n"
     "    pg_catalog.hashtextextended('sync_root_claims:' || new.user_id::text, 0));\n", "",
     "test_a_new_root_and_a_write_of_the_old_one_never_pass_each_other"),
]


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        for old, new, name in MUTATIONS:
            with self.subTest(name=name, old=old[:60]), tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                mutated = type("Mutated", (SignIn,), {"migrations": pathlib.Path(folder),
                                                      "tools": replay.server_tools()})
                result = unittest.TestResult()
                mutated(name).run(result)
                # A failed assertion, not a broken set-up: the test saw the protection missing.
                self.assertEqual(result.errors, [], f"{name} broke instead of failing: {old!r}")
                self.assertEqual(len(result.failures), 1, f"{name} did not notice: {old!r}")
        # The same run without a change passes, so each failure above is the change's.
        result = unittest.TestResult()
        type("Unchanged", (SignIn,), {"tools": replay.server_tools()})(MUTATIONS[0][2]).run(result)
        self.assertTrue(result.wasSuccessful(), result.errors + result.failures)


if __name__ == "__main__":
    unittest.main(verbosity=2)
