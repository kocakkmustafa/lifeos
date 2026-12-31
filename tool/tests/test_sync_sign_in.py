#!/usr/bin/env python3
"""L2-124: the server refuses an ended sign-in, an anonymous account and a record under an earlier root.

On a throwaway PostgreSQL (supabase/local/replay.py), every request its own psql session with the rights of a
signed-in account. A sign-in is a row of auth.sessions, as the auth service keeps it; its id travels in the
token as session_id. The last class takes each protection of the two migrations out once and shows that the test
written for it fails then.

L2-233: an erasure marker asks for the same sign-in as the encrypted records (20261230120000, class Markers).
L2-234: the plain sync tables ask for the same sign-in as the encrypted records (20261230130000, class Plain).
"""
import importlib.util
import json
import pathlib
import re
import shutil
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
MARKER_KEY = "20261230120000"
MARKER_BEFORE = str(int(MARKER_KEY) - 1)
MARKER_MIGRATION = ROOT / f"supabase/migrations/{MARKER_KEY}_erasure_marker_sign_in.sql"
MARKER_BACK = ROOT / f"supabase/rollbacks/{MARKER_KEY}_erasure_marker_sign_in.sql"
PLAIN_KEY = "20261230130000"
PLAIN_BEFORE = str(int(PLAIN_KEY) - 1)
PLAIN_MIGRATION = ROOT / f"supabase/migrations/{PLAIN_KEY}_plain_sync_sign_in.sql"
PLAIN_BACK = ROOT / f"supabase/rollbacks/{PLAIN_KEY}_plain_sync_sign_in.sql"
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
    before = BEFORE  # what is applied before that folder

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
            db.migrate(until=self.before)
            db.migrate(self.migrations, after=self.before)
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
        # The newest way back first: these rules call the function that BACK drops.
        db.file(PLAIN_BACK)
        db.file(MARKER_BACK)
        db.file(BACK)
        self.assertEqual(db.sql("select to_regclass('public.sync_access') is null"), "t")
        self.assertEqual(self.act(db, record(A, 5), OLD), "written")
        db.file(MIGRATION)
        with self.assertRaisesRegex(replay.Failed, "LR004"):
            self.act(db, record(A, 5))


MARKERS = "public.tracker_erasure_markers"
TRACKER, ENTRY, GONE, FREE, PLAN, OPEN = (f"a2330000-0000-4000-8000-0000000000{n:02d}" for n in range(1, 7))


def marker(record_id, kind="tracker", owner=A):
    return f"insert into {MARKERS} (user_id, id, entity_type) values ('{owner}', '{record_id}', '{kind}') returning 't'"


# The three ways to a marker. The first names a stored tracker with its entry, so a row could go with it.
WAYS = {
    "erase_tracker_records": f"select public.erase_tracker_records(array['{TRACKER}']::uuid[], '{{}}',"
                             f" array['{PLAN}']::uuid[])",
    "erase_sync_records": f"select public.erase_sync_records(array['{FREE}']::uuid[])",
    "insert": marker(OPEN, "entry"),
}


class Markers(unittest.TestCase):
    """L2-233: who may add an erasure marker, and that a valid sign-in writes the plain tables as before."""
    migrations, before = None, MARKER_BEFORE
    setUpClass = classmethod(SignIn.setUpClass.__func__)
    session, act, server = SignIn.session, SignIn.act, SignIn.server

    def database(self):
        db = SignIn.database(self)
        # A tracker with an entry, and a marker of a record erased before.
        db.sql(f"insert into public.trackers (id, user_id, title) values ('{TRACKER}', '{A}', 'synthetic');"
               " insert into public.tracker_entries (id, user_id, tracker_id, occurred_at, note)"
               f" values ('{ENTRY}', '{A}', '{TRACKER}', now(), 'synthetic')")
        db.sql(marker(GONE))
        # No sealed record: the functions meet none, so only the marker itself can ask for the sign-in.
        db.sql("delete from public.encrypted_sync_records")
        return db

    def answers(self, db, ways, session=NEW, **extra):
        """What each way answers: 't', or the code of its refusal."""
        found = {}
        for way, text in ways.items():
            try:
                found[way] = self.act(db, text, session, **extra)
            except replay.Failed as refusal:
                found[way] = re.search(r"ERROR:  (\w{5}):", str(refusal))[1]
        return found

    def stored(self, db):
        """Every marker and every record that an erasure could take."""
        return db.sql(f"select 'marker', right(id::text, 2), entity_type from {MARKERS}"
                      " union all select 'tracker', right(id::text, 2), title from public.trackers"
                      " union all select 'entry', right(id::text, 2), note from public.tracker_entries"
                      " union all select 'sealed', count(*)::text, '' from public.encrypted_sync_records order by 1, 2")

    def refused(self, db, session=NEW, **extra):
        before = self.stored(db)
        self.assertEqual(self.answers(db, WAYS, session, **extra), dict.fromkeys(WAYS, "LS401"))
        self.assertEqual(self.stored(db), before)

    def erases(self, db, session=NEW):
        """All three ways, the functions twice, and what is stored afterwards."""
        self.assertEqual(self.answers(db, WAYS, session), dict.fromkeys(WAYS, "t"))
        twice = {way: text for way, text in WAYS.items() if way != "insert"}
        self.assertEqual(self.answers(db, twice, session), dict.fromkeys(twice, "t"))
        self.assertEqual(self.stored(db), "\n".join((
            "marker|01|tracker", "marker|02|entry", "marker|03|tracker", "marker|04|record", "marker|05|plan",
            "marker|06|entry", "sealed|0|")))

    def test_an_ended_sign_in_adds_no_marker_and_the_kept_one_erases(self):
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        self.refused(db, OLD)
        self.erases(db, NEW)

    def test_a_sign_in_made_after_the_ending_erases(self):
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        db.sql(f"insert into auth.sessions (id, user_id) values ('{LATER}', '{A}')")
        self.erases(db, LATER)

    def test_a_sign_in_the_auth_service_does_not_hold_adds_no_marker(self):
        db = self.database()
        self.refused(db, None)
        self.refused(db, OTHER)  # a sign-in of B in a token of A
        db.sql(f"update auth.sessions set not_after = now() - interval '1 second' where id = '{OLD}'")
        self.refused(db, OLD)
        db.sql(f"delete from auth.sessions where id = '{OLD}'")
        self.refused(db, OLD)
        db.sql(f"update auth.users set banned_until = now() + interval '1 day' where id = '{A}'")
        self.refused(db, NEW)

    def test_an_anonymous_account_adds_no_marker(self):
        db = self.database()
        self.refused(db, NEW, is_anonymous=True)
        db.sql(f"update auth.users set is_anonymous = true where id = '{A}'")
        self.refused(db, NEW)

    def test_a_marker_that_is_there_already_is_no_way_past_the_sign_in(self):
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        before = self.stored(db)
        again = {"erase_tracker_records": f"select public.erase_tracker_records(array['{GONE}']::uuid[])",
                 "erase_sync_records": f"select public.erase_sync_records(array['{GONE}']::uuid[])",
                 "insert": marker(GONE).replace(" returning 't'", " on conflict do nothing")}
        self.assertEqual(self.answers(db, again, OLD), dict.fromkeys(again, "LS401"))
        self.assertEqual(self.stored(db), before)

    def test_a_marker_still_names_only_the_own_account(self):
        db = self.database()
        before = self.stored(db)
        with self.assertRaisesRegex(replay.Failed, "42501"):
            self.act(db, marker(FREE, owner=B))
        self.assertEqual(self.stored(db), before)

    def test_the_plain_tables_and_reading_the_markers_answer_as_before(self):
        """The erasure guard reads the markers with the rights of the writer: the rule must not reach that read."""
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")

        def add(record_id):
            return f"insert into public.trackers (id, title) values ('{record_id}', 'plain') returning 'written'"

        def note(tracker_id):
            return ("insert into public.tracker_entries (tracker_id, occurred_at, note)"
                    f" values ('{tracker_id}', now(), 'plain') returning 'written'")

        found, wanted = {}, {}
        for n, (who, session, extra) in enumerate((("kept", NEW, {}), ("ended", OLD, {}), ("none", None, {}),
                                                   ("anonymous", NEW, {"is_anonymous": True})), 10):
            fresh = f"a2330000-0000-4000-8000-0000000000{n}"
            found[who] = self.answers(db, {
                "read the markers": f"select count(*) from {MARKERS}",
                "add": add(fresh),
                "change": f"update public.trackers set title = 'again' where id = '{TRACKER}' returning title",
                "add an entry": note(fresh),
                # Refused by the erasure guard, not by the sign-in.
                "add an erased one": add(GONE),
                "add an entry to an erased one": note(GONE)}, session, **extra)
            wanted[who] = {"read the markers": "1", "add": "LS401", "change": "LS401", "add an entry": "LS401",
                           "add an erased one": "23514", "add an entry to an erased one": "23514"}
        # The plain tables ask for the sign-in themselves (L2-234, class Plain).
        wanted["kept"].update({"add": "written", "change": "again", "add an entry": "written"})
        self.assertEqual(found, wanted)
        # The same without any marker.
        db.sql(f"delete from {MARKERS}")
        self.assertEqual(self.answers(db, {"add": add(FREE)}, OLD), {"add": "LS401"})
        self.assertEqual(self.act(db, add(FREE)), "written")

    def test_the_stop_switch_answers_first_and_an_account_takes_its_markers_along(self):
        db = self.database()
        before = self.stored(db)
        db.sql("select ops_private.service_stop(array['sync'], 'test')")
        self.assertEqual(self.answers(db, WAYS), dict.fromkeys(WAYS, "PT423"))
        self.assertEqual(self.stored(db), before)
        db.sql("select ops_private.service_resume(array['sync'], 'test')")
        self.erases(db)
        self.assertEqual(self.server(db, f"delete from auth.users where id = '{A}'; select count(*) from {MARKERS}"), "0")

    def test_the_way_there_twice_and_back(self):
        db = self.database()

        def shape():
            return db.sql("select policyname, permissive, roles, cmd, qual, with_check from pg_policies"
                          " where tablename = 'tracker_erasure_markers'"
                          " union all select relacl::text, relrowsecurity::text, null, null, null, null from pg_class"
                          f" where oid = '{MARKERS}'::regclass order by 1")

        new, stored = shape(), self.stored(db)
        db.file(MARKER_BACK)
        old = shape()
        self.assertEqual(len(new.splitlines()), len(old.splitlines()) + 1)
        for _ in range(2):
            db.file(MARKER_BACK)
            self.assertEqual((shape(), self.stored(db)), (old, stored))
        for _ in range(2):
            db.file(MARKER_MIGRATION)
            self.assertEqual((shape(), self.stored(db)), (new, stored))
        self.act(db, "select public.sync_end_other_sign_ins()")
        self.refused(db, OLD)


PLAIN = {  # table: columns and values of an own row, a column to change
    "trackers": ("title", "'{word}'", "title"),
    "tracker_entries": ("tracker_id, occurred_at, note", "'{tracker}', now(), '{word}'", "note"),
    "user_categories": ("name, type, device_id", "'{word}', 'number', 'd'", "name"),
    "user_entries": ("category_id, entry_date, value_number, device_id", "'{category}', current_date, 1, '{word}'",
                     "device_id"),
}
COMMANDS = ("select", "insert", "update", "delete")


def plain_id(table, owner=A, n=0):
    return f"a2340000-0000-4000-8000-0000000{'a' if owner == A else 'b'}{n}{list(PLAIN).index(table):03d}"


def plain_row(table, owner=A, n=0, word="synthetic", end=""):
    columns, values, _ = PLAIN[table]
    values = values.format(word=word, tracker=plain_id("trackers", owner), category=plain_id("user_categories", owner))
    return (f"insert into public.{table} (id, user_id, {columns})"
            f" values ('{plain_id(table, owner, n)}', '{owner}', {values}){end}")


def plain_requests(owner=A):
    """Every command on every plain table: aimed at one row, as an app sends it, and without naming a row or column."""
    found = {}
    for table, (_, _, column) in PLAIN.items():
        name, row = f"public.{table}", plain_id(table, owner)
        found.update({
            f"{table} select": f"select count(*) from {name}",
            f"{table} select aimed": f"select {column} from {name} where id = '{row}'",
            f"{table} insert": plain_row(table, owner, 1),
            f"{table} insert aimed": plain_row(table, owner, 2, end=" returning id"),
            f"{table} insert over a stored one": plain_row(
                table, owner, word="over", end=f" on conflict (id) do update set {column} = excluded.{column}"),
            f"{table} update": f"update {name} set {column} = 'changed'",
            f"{table} update aimed": f"update {name} set {column} = 'changed' where id = '{row}' returning {column}",
            f"{table} delete": f"delete from {name}",
            f"{table} delete aimed": f"delete from {name} where id = '{row}' returning id",
        })
    return found


class Plain(unittest.TestCase):
    """L2-234: every command on the plain sync tables asks for the sign-in of the encrypted records."""
    migrations, before = None, PLAIN_BEFORE
    setUpClass = classmethod(SignIn.setUpClass.__func__)
    session, act, server, answers = SignIn.session, SignIn.act, SignIn.server, Markers.answers

    def database(self):
        db = SignIn.database(self)
        # One row of each account in every table; no sealed record, so only the plain tables can ask.
        db.sql("; ".join(plain_row(table, owner) for owner in (A, B) for table in PLAIN))
        db.sql("delete from public.encrypted_sync_records")
        return db

    def stored(self, db, owner=None):
        whose = f" where t.user_id = '{owner}'" if owner else ""
        return db.sql(" union all ".join(
            f"select '{table}', to_jsonb(t)::text from public.{table} t{whose}" for table in PLAIN) + " order by 1, 2")

    def refused(self, db, session=NEW, **extra):
        before, requests = self.stored(db), plain_requests()
        self.assertEqual(self.answers(db, requests, session, **extra), dict.fromkeys(requests, "LS401"))
        self.assertEqual(self.stored(db), before)

    def works(self, db, session=NEW):
        """Reads, adds, changes and takes away in every table, and never meets a row of B."""
        others = self.stored(db, B)
        for table, (_, _, column) in reversed(PLAIN.items()):
            row = f"where id = '{plain_id(table, n=1)}'"
            steps = {
                "read": (f"select count(*) from public.{table}", "1"),
                "add": (plain_row(table, n=1, end=" returning 'added'"), "added"),
                "add over": (plain_row(table, n=1, word="over", end=f" on conflict (id) do update set {column} ="
                                       f" excluded.{column} returning {column}"), "over"),
                "change": (f"update public.{table} set {column} = 'changed' {row} returning {column}", "changed"),
                "read again": (f"select {column} from public.{table} {row}", "changed"),
                "take away": (f"delete from public.{table} {row} returning 'gone'", "gone"),
                "change all": (f"with x as (update public.{table} set {column} = 'all' returning 1)"
                               " select count(*) from x", "1"),
                "take all away": (f"with x as (delete from public.{table} returning 1) select count(*) from x", "1"),
            }
            self.assertEqual(self.answers(db, {step: text for step, (text, _) in steps.items()}, session),
                             {step: answer for step, (_, answer) in steps.items()}, table)
        self.assertEqual((self.stored(db, A), self.stored(db, B)), ("", others))

    def test_an_ended_sign_in_is_refused_and_the_kept_one_works(self):
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        self.refused(db, OLD)
        self.works(db, NEW)

    def test_a_sign_in_made_after_the_ending_works(self):
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        db.sql(f"insert into auth.sessions (id, user_id) values ('{LATER}', '{A}')")
        self.works(db, LATER)

    def test_a_valid_sign_in_works_without_any_ending(self):
        db = self.database()
        db.sql("delete from public.sync_access")
        self.works(db, OLD)

    def test_a_sign_in_the_auth_service_does_not_hold_is_refused(self):
        db = self.database()
        self.refused(db, None)
        self.refused(db, OTHER)  # a sign-in of B in a token of A
        db.sql(f"update auth.sessions set not_after = now() - interval '1 second' where id = '{OLD}'")
        self.refused(db, OLD)
        db.sql(f"delete from auth.sessions where id = '{OLD}'")
        self.refused(db, OLD)

    def test_an_anonymous_a_banned_and_a_deleted_account_are_refused(self):
        db = self.database()
        self.refused(db, NEW, is_anonymous=True)
        for state in ("is_anonymous = true", "is_anonymous = false, banned_until = now() + interval '1 day'",
                      "banned_until = null, deleted_at = now()"):
            db.sql(f"update auth.users set {state} where id = '{A}'")
            self.refused(db, NEW)

    def test_the_rows_of_another_account_stay_out_of_reach(self):
        db = self.database()
        before = self.stored(db)
        for table, (_, _, column) in PLAIN.items():
            row = f"where id = '{plain_id(table)}'"
            self.assertEqual(self.answers(db, {
                "read": f"select id from public.{table} {row}",
                "change": f"update public.{table} set {column} = 'x' {row} returning id",
                "take away": f"delete from public.{table} {row} returning id",
                "add": plain_row(table, n=3)}, OTHER, owner=B),
                {"read": "", "change": "", "take away": "", "add": "42501"}, table)
        self.assertEqual(self.stored(db), before)

    def test_an_erasure_takes_the_plain_rows_only_with_a_valid_sign_in(self):
        db = self.database()
        erase = {"tracker": f"select public.erase_tracker_records(array['{plain_id('trackers')}']::uuid[])",
                 # The ids of a tracker and an entry are left out, so the answer is false.
                 "record": f"select public.erase_sync_records(array['{plain_id('trackers')}',"
                           f" '{plain_id('tracker_entries')}']::uuid[])"}
        self.act(db, "select public.sync_end_other_sign_ins()")
        before = self.stored(db)
        # The markers' own rule out of the way: what answers here is the rule of the plain tables.
        db.sql(f"drop policy sync_sign_in on {MARKERS}")
        self.assertEqual(self.answers(db, erase, OLD), dict.fromkeys(erase, "LS401"))
        self.assertEqual((self.stored(db), db.sql(f"select count(*) from {MARKERS}")), (before, "0"))
        db.file(MARKER_MIGRATION)
        self.assertEqual(self.answers(db, erase, OLD), dict.fromkeys(erase, "LS401"))
        others = self.stored(db, B)
        self.assertEqual(self.answers(db, {"record": erase["record"]}), {"record": "f"})
        self.assertEqual((self.stored(db), db.sql(f"select count(*) from {MARKERS}")), (before, "0"))
        for _ in range(2):
            self.assertEqual(self.answers(db, {"tracker": erase["tracker"]}), {"tracker": "t"})
            self.assertEqual(self.server(db, "select count(*) from public.trackers t full join public.tracker_entries e"
                                             f" on false where '{A}' in (t.user_id, e.user_id)"), "0")
        self.assertEqual(self.stored(db, B), others)

    def test_the_stop_switch_still_answers(self):
        db = self.database()
        before, requests = self.stored(db), plain_requests()
        db.sql("select ops_private.service_stop(array['sync'], 'test')")
        self.assertEqual(self.answers(db, requests), dict.fromkeys(requests, "PT423"))
        self.assertEqual(self.stored(db), before)
        db.sql("select ops_private.service_resume(array['sync'], 'test')")
        self.works(db)

    def test_the_paths_of_the_server_are_not_asked(self):
        db = self.database()
        db.sql("delete from auth.sessions")
        self.assertEqual(self.server(db, "select source, state, records from ops_private.plain_sync_state()"),
                         "tracker_entries|not_converted|2\ntrackers|not_converted|2\n"
                         "user_categories|never_read|2\nuser_entries|never_read|2")
        self.assertEqual(self.server(db, "select source, records from ops_private.plain_sync_remove()"),
                         "tracker_entries|0\ntrackers|0")
        # The deletion of an account: its steps, then the account itself.
        others = self.stored(db, B)
        for step in ("tracker-entries", "trackers"):
            self.assertEqual(self.server(db, "set role service_role;"
                                             f" select public.delete_account_cleanup_step('{A}', '{step}')"), "")
        self.assertNotIn("tracker", self.stored(db, A))
        self.assertEqual(self.server(db, f"delete from auth.users where id = '{A}'"), "")
        self.assertEqual((self.stored(db, A), self.stored(db, B)), ("", others))

    def test_the_way_there_twice_and_back(self):
        db = self.database()

        def shape():
            return db.sql("select tablename, policyname, permissive, roles, cmd, qual, with_check from pg_policies"
                          " where schemaname = 'public'"
                          " union all select relname, relacl::text, relrowsecurity::text, null, null, null, null"
                          " from pg_class where relnamespace = 'public'::regnamespace and relkind = 'r' order by 1, 2")

        new, stored = shape(), self.stored(db)
        db.file(PLAIN_BACK)
        old = shape()
        self.assertEqual(sorted(line.split("|")[:5] for line in set(new.splitlines()) - set(old.splitlines())),
                         sorted([table, "sync_sign_in", "RESTRICTIVE", "{authenticated}", "ALL"] for table in PLAIN))
        self.assertLess(set(old.splitlines()), set(new.splitlines()))
        for _ in range(2):
            db.file(PLAIN_BACK)
            self.assertEqual((shape(), self.stored(db)), (old, stored))
        for _ in range(2):
            db.file(PLAIN_MIGRATION)
            self.assertEqual((shape(), self.stored(db)), (new, stored))
        self.act(db, "select public.sync_end_other_sign_ins()")
        self.refused(db, OLD)

    def test_a_command_or_a_table_left_out_is_noticed(self):
        """The rule of one table without one command, or for another role: exactly those requests answer otherwise."""
        db = self.database()
        self.act(db, "select public.sync_end_other_sign_ins()")
        requests = {name: f"begin; {text}; rollback" for name, text in plain_requests().items()}
        whole = dict.fromkeys(requests, "LS401")
        self.assertEqual(self.answers(db, requests, OLD), whole)

        def noticed(change):
            db.sql(change)
            found = self.answers(db, requests, OLD)
            db.file(PLAIN_MIGRATION)
            return {name for name in requests if found[name] != "LS401"}

        ok = "(select public.sync_sign_in_ok())"
        for table in PLAIN:
            away = f"drop policy sync_sign_in on public.{table}"
            with self.subTest(table=table):
                self.assertEqual(noticed(away), {name for name in requests if name.startswith(f"{table} ")})
            for left_out in COMMANDS:
                rest = [f"create policy left_{command} on public.{table} as restrictive for {command} to authenticated"
                        + (f" using ({ok})" if command != "insert" else "")
                        + (f" with check ({ok})" if command in ("insert", "update") else "")
                        for command in COMMANDS if command != left_out]
                with self.subTest(table=table, left_out=left_out):
                    found = noticed("; ".join([away, *rest]))
                    self.assertIn(f"{table} {left_out}", found)
                    self.assertLessEqual({name.split(" ")[0] for name in found}, {table})
                db.sql("; ".join(f"drop policy left_{command} on public.{table}"
                                 for command in COMMANDS if command != left_out))
        self.assertEqual(self.answers(db, requests, OLD), whole)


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

MARKER_ENDED = "test_an_ended_sign_in_adds_no_marker_and_the_kept_one_erases"
MARKER_POLICY = f"  create policy sync_sign_in on {MARKERS} as restrictive for insert to authenticated\n"
MARKER_CHECK = "    with check ((select public.sync_sign_in_ok()));\n"
MARKER_MUTATIONS = [
    (MARKER_POLICY, MARKER_POLICY.replace("to authenticated", "to service_role"), MARKER_ENDED),
    (MARKER_POLICY, MARKER_POLICY.replace("as restrictive", "as permissive"), MARKER_ENDED),
    (MARKER_POLICY, MARKER_POLICY.replace("for insert", "for all") + "    using ((select public.sync_sign_in_ok()))\n",
     "test_the_plain_tables_and_reading_the_markers_answer_as_before"),
    *((MARKER_CHECK, "    with check (true);\n", name) for name in (
        MARKER_ENDED, "test_a_sign_in_the_auth_service_does_not_hold_adds_no_marker",
        "test_an_anonymous_account_adds_no_marker",
        "test_a_marker_that_is_there_already_is_no_way_past_the_sign_in")),
    (MARKER_CHECK, "    with check (false);\n", "test_a_sign_in_made_after_the_ending_erases"),
]

PLAIN_ENDED = "test_an_ended_sign_in_is_refused_and_the_kept_one_works"
PLAIN_POLICIES = {table: f"  create policy sync_sign_in on public.{table} as restrictive for all to authenticated\n"
                         "    using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));\n"
                  for table in PLAIN}
PLAIN_MUTATIONS = [
    *((policy, policy.replace(old, new), PLAIN_ENDED) for policy in PLAIN_POLICIES.values() for old, new in (
        ("to authenticated", "to service_role"), ("as restrictive", "as permissive"),
        # The new row is not asked: adding stays possible.
        ("with check ((select public.sync_sign_in_ok()))", "with check (true)"),
        # The stored row is not asked: reading and taking away stay possible.
        ("using ((select public.sync_sign_in_ok()))", "using (true)"))),
    (PLAIN_POLICIES["trackers"], PLAIN_POLICIES["trackers"].replace("(select public.sync_sign_in_ok())", "false"),
     "test_a_sign_in_made_after_the_ending_works"),
]


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_its_test_fail(self):
        self.each(MIGRATION, SignIn, MUTATIONS)

    def test_each_protection_of_the_markers_taken_out_makes_its_test_fail(self):
        self.each(MARKER_MIGRATION, Markers, MARKER_MUTATIONS, later=(PLAIN_MIGRATION,))

    def test_each_protection_of_the_plain_tables_taken_out_makes_its_test_fail(self):
        self.each(PLAIN_MIGRATION, Plain, PLAIN_MUTATIONS)

    def each(self, migration, tests, mutations, later=()):
        """`later`: migrations after the changed one that its tests count on, as they are."""
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = migration.read_text(encoding="utf-8")
        for old, new, name in mutations:
            with self.subTest(name=name, old=old[:60]), tempfile.TemporaryDirectory(prefix="lifeos-l2-124-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, migration.name).write_text(text.replace(old, new), encoding="utf-8")
                for unchanged in later:
                    shutil.copy(unchanged, folder)
                mutated = type("Mutated", (tests,), {"migrations": pathlib.Path(folder),
                                                     "tools": replay.server_tools()})
                result = unittest.TestResult()
                mutated(name).run(result)
                # A failed assertion, not a broken set-up: the test saw the protection missing.
                self.assertEqual(result.errors, [], f"{name} broke instead of failing: {old!r}")
                self.assertEqual(len(result.failures), 1, f"{name} did not notice: {old!r}")
        # The same run without a change passes, so each failure above is the change's.
        result = unittest.TestResult()
        type("Unchanged", (tests,), {"tools": replay.server_tools()})(mutations[0][2]).run(result)
        self.assertTrue(result.wasSuccessful(), result.errors + result.failures)


if __name__ == "__main__":
    unittest.main(verbosity=2)
