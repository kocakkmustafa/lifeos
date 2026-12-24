#!/usr/bin/env python3
"""L2-129: versions and order of encrypted_sync_records with requests that really run side by side.

Every request is its own psql session with the rights of a signed-in account. Each test names what
happened before the migration, so that it would notice if the server stopped deciding.
"""
import importlib.util
import json
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

KEY = "20261223160000"
BEFORE = str(int(KEY) - 1)
BACK = ROOT / f"supabase/rollbacks/{KEY}_encrypted_sync_revision_and_order.sql"
A, B = (f"a1290000-0000-4000-8000-00000000000{n}" for n in (1, 2))
TABLE = "public.encrypted_sync_records"
WRITERS = 6


def record(n):
    return f"a1290000-0000-4000-8000-{n:012d}"


def insert(owner, n, content, updated="2026-01-01T00:00:00Z"):
    return (f"insert into {TABLE} (id, user_id, record_type, schema_version, key_version, nonce_b64, ciphertext_b64,"
            f" content_hash, device_id, updated_at) values ('{record(n)}', '{owner}', 'entry', 1, 1, 'n', '{content}',"
            f" '{content}', 'd', '{updated}')")


def replace(owner, n, content, revision=None, ask=True):
    """An update as the app sends it. Without a revision it is a write that compares nothing;
    without `ask` it names its version but leaves the comparison to the server."""
    number = "" if revision is None else f", revision = {revision + 1}"
    where = "" if revision is None or not ask else f" and revision = {revision}"
    return (f"update {TABLE} set ciphertext_b64 = '{content}', content_hash = '{content}'{number}"
            f" where user_id = '{owner}' and id = '{record(n)}'{where} returning 'stored'")


class Order(unittest.TestCase):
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
        db.migrate(until=until)
        db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
        db.sql(f"insert into auth.sessions (id, user_id) values (\'{A}\', \'{A}\'), (\'{B}\', \'{B}\')")
        return db

    def session(self, db, text, owner=A):
        claims = json.dumps({"sub": owner, "role": "authenticated", "session_id": owner}, separators=(",", ":"))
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

    def waiting(self, db, count):
        """Until `count` sessions stand at a lock."""
        for _ in range(600):
            if int(db.sql("select count(*) from pg_stat_activity where wait_event_type = 'Lock'")) >= count:
                return
            db.sql("select pg_sleep(0.05)")
        self.fail(f"{count} sessions never met at a lock")

    def side_by_side(self, db, statements):
        """All statements stand at the table before the first may go on; their answers."""
        gate = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env=db.env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        gate.stdin.write(f"begin; lock table {TABLE} in access exclusive mode;\n")
        gate.stdin.flush()
        self.held(db)
        requests = [self.session(db, s) for s in statements]
        self.waiting(db, len(requests))
        gate.communicate("commit;\n", timeout=60)
        return [r.communicate(timeout=60)[0].strip() for r in requests]

    def held(self, db):
        for _ in range(600):
            if db.sql("select count(*) from pg_locks where mode = 'AccessExclusiveLock' and granted"
                      f" and relation = '{TABLE}'::regclass") == "1":
                return
            db.sql("select pg_sleep(0.05)")
        self.fail("the gate never closed")

    def pages(self, db, size=2, after=0, between=lambda number: None):
        """What a reader gets, page by page, with something happening in between."""
        seen, number = [], 0
        while True:
            page = self.act(db, f"select change_seq || ' ' || right(id::text, 2)::int || ' ' || ciphertext_b64 from {TABLE}"
                                f" where user_id = '{A}' and change_seq > {after} order by change_seq limit {size}")
            if not page:
                return seen
            for line in page.splitlines():
                seq, n, content = line.split(" ")
                self.assertGreater(int(seq), after)
                after = int(seq)
                seen.append((int(n), content))
            number += 1
            between(number)

    # 1. Two requests from the same version.

    def test_one_of_many_writes_from_the_same_version_is_stored(self):
        db = self.database(BEFORE)
        self.act(db, insert(A, 1, "first"))
        answers = self.side_by_side(db, [replace(A, 1, f"w{i}") for i in range(WRITERS)])
        # Before: each one overwrote the one before it and was told "stored".
        self.assertEqual(answers, ["stored"] * WRITERS)

        db.migrate(after=BEFORE)
        answers = self.side_by_side(db, [replace(A, 1, f"w{i}", 1, ask=False) for i in range(WRITERS)])
        self.assertEqual(answers.count("stored"), 1, answers)
        self.assertEqual(sum("PT409" in a for a in answers), WRITERS - 1, answers)

    def test_a_write_that_names_no_version_is_refused(self):
        db = self.database()
        self.act(db, insert(A, 1, "first"))
        for write in (replace(A, 1, "blind"),
                      insert(A, 1, "blind") + " on conflict (user_id, id) do update set ciphertext_b64 = 'blind'",
                      insert(A, 1, "blind") + " on conflict (user_id, id) do update set revision = excluded.revision"):
            with self.assertRaisesRegex(replay.Failed, "PT409"):
                self.act(db, write)
        self.assertEqual(self.act(db, f"select ciphertext_b64, revision from {TABLE}"), "first|1")

    def test_the_write_of_the_app_is_stored_once_and_the_others_get_nothing(self):
        db = self.database()
        self.act(db, insert(A, 1, "first"))
        answers = self.side_by_side(db, [replace(A, 1, f"w{i}", revision=1) for i in range(WRITERS)])
        self.assertEqual(sorted(answers), [""] * (WRITERS - 1) + ["stored"])
        winner = f"w{answers.index('stored')}"
        self.assertEqual(self.act(db, f"select ciphertext_b64, revision from {TABLE}"), f"{winner}|2")
        # The loser reads again and writes from the version that is there now.
        self.assertEqual(self.act(db, replace(A, 1, "again", revision=2)), "stored")

    def test_a_version_that_came_back_with_the_same_content_is_still_another_version(self):
        db = self.database()
        self.act(db, insert(A, 1, "same"))
        self.act(db, replace(A, 1, "other", revision=1))
        self.act(db, replace(A, 1, "same", revision=2))
        self.assertEqual(self.act(db, replace(A, 1, "late", revision=1)), "")
        self.assertEqual(self.act(db, f"select ciphertext_b64, revision from {TABLE}"), "same|3")

    def test_two_first_writes_of_a_record_store_one(self):
        db = self.database()
        answers = self.side_by_side(db, [insert(A, 1, f"w{i}") + " returning 'stored'" for i in range(WRITERS)])
        self.assertEqual(answers.count("stored"), 1, answers)
        self.assertEqual(sum("23505" in a for a in answers), WRITERS - 1, answers)

    # 2. Reading in pages.

    def test_rows_with_the_same_time_come_once_each(self):
        db = self.database()
        self.act(db, ";".join(insert(A, n, "x") for n in range(1, 8)))
        self.act(db, insert(B, 1, "of B"), owner=B)
        self.assertEqual(self.pages(db), [(n, "x") for n in range(1, 8)])

    def test_changes_between_pages_are_read_in_the_same_pass(self):
        db = self.database()
        self.act(db, ";".join(insert(A, n, "x") for n in range(1, 8)))

        def change(number):
            if number == 2:  # rows 1 to 4 are read
                self.act(db, replace(A, 1, "edited", revision=1))   # behind the reader
                self.act(db, replace(A, 6, "edited", revision=1))   # ahead of the reader
                self.act(db, f"update {TABLE} set deleted_at = now(), ciphertext_b64 = 'deleted', revision = 2"
                             f" where user_id = '{A}' and id = '{record(2)}'")
                self.act(db, f"delete from {TABLE} where user_id = '{A}' and id = '{record(3)}'")  # erased
                self.act(db, insert(A, 0, "new", updated="1999-01-01T00:00:00Z"))  # an old clock

        seen = self.pages(db, between=change)
        self.assertEqual(seen, [(1, "x"), (2, "x"), (3, "x"), (4, "x"), (5, "x"), (7, "x"),
                                (1, "edited"), (6, "edited"), (2, "deleted"), (0, "new")])
        self.assertEqual(len(seen), len(set(seen)))

    def test_an_interrupted_reader_goes_on_after_the_last_row_it_had(self):
        db = self.database()
        self.act(db, ";".join(insert(A, n, "x") for n in range(1, 6)))
        last = self.act(db, f"select change_seq from {TABLE} where id = '{record(3)}'")
        self.act(db, replace(A, 2, "edited", revision=1))
        self.assertEqual(self.pages(db, after=int(last)), [(4, "x"), (5, "x"), (2, "edited")])

    def test_no_number_appears_behind_one_that_was_already_readable(self):
        """A slow request must not commit a smaller number after a faster one was read."""
        self.slow_and_fast(self.database())

    def test_the_numbers_keep_their_order_without_the_trigger_of_the_erasure(self):
        """It takes the same lock before; the order must not hang on that."""
        db = self.database()
        db.sql(f"alter table {TABLE} disable trigger lifeos_erasure_guard")
        self.slow_and_fast(db)

    def slow_and_fast(self, db):
        slow = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env=db.env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        slow.stdin.write("begin;" + insert(A, 1, "slow") + ";\n")
        slow.stdin.flush()
        for _ in range(600):
            if int(db.sql("select count(*) from pg_locks where locktype = 'advisory' and granted")):
                break
            db.sql("select pg_sleep(0.05)")
        fast = self.session(db, insert(A, 2, "fast"))
        self.waiting(db, 1)
        self.assertEqual(self.pages(db), [])
        # Another account does not wait.
        self.act(db, insert(B, 1, "of B"), owner=B)
        slow.communicate("commit;\n", timeout=60)
        self.assertEqual(fast.communicate(timeout=60)[0].strip(), "")
        self.assertEqual(self.pages(db), [(1, "slow"), (2, "fast")])

    # 3. The server decides, whatever a device sends.

    def test_numbers_sent_by_a_device_count_for_nothing(self):
        db = self.database()
        self.act(db, insert(A, 1, "x").replace("updated_at)", "updated_at, revision, change_seq)")
                 .replace("Z')", "Z', 99, 9000000000000000)"))
        self.act(db, insert(A, 2, "x", updated="2099-01-01T00:00:00Z"))
        self.act(db, f"update {TABLE} set revision = 2, change_seq = 1 where id = '{record(1)}'")
        self.assertEqual(self.act(db, f"select right(id::text, 1), revision, change_seq between"
                                      " extract(epoch from now() - interval '5 minutes') * 1000000 and"
                                      " extract(epoch from now() + interval '5 seconds') * 1000000"
                                      f" from {TABLE} order by change_seq"), "2|1|t\n1|2|t")

    def test_a_server_clock_that_steps_back_does_not_turn_the_order_round(self):
        db = self.database()
        self.act(db, insert(A, 1, "x"))
        db.sql(f"alter table {TABLE} disable trigger user;"
               f"update {TABLE} set change_seq = change_seq + 3600000000; alter table {TABLE} enable trigger user")
        self.act(db, insert(A, 2, "y") + ";" + insert(A, 3, "z"))
        self.assertEqual(self.pages(db), [(1, "x"), (2, "y"), (3, "z")])

    # The move and the way back.

    def shape(self, db):
        return db.sql(f"""
          select conname || ' ' || pg_get_constraintdef(oid) from pg_constraint where conrelid = '{TABLE}'::regclass
          union all select indexdef from pg_indexes where tablename = 'encrypted_sync_records'
          union all select attname || ' ' || atttypid::regtype || attnotnull from pg_attribute
           where attrelid = '{TABLE}'::regclass and attnum > 0 and not attisdropped
          union all select relacl::text || relrowsecurity from pg_class where oid = '{TABLE}'::regclass
          union all select pg_get_triggerdef(oid) || tgenabled::text from pg_trigger
           where tgrelid = '{TABLE}'::regclass and not tgisinternal
          union all select proname from pg_proc where proname like 'encrypted_sync%'
          order by 1""")

    def rows(self, db):
        return db.sql("select count(*) || ' ' || md5(string_agg((to_jsonb(r) - 'revision' - 'change_seq')::text, '|'"
                      f" order by user_id, id)) from {TABLE} r")

    def test_rows_keep_everything_on_the_way_there_and_back(self):
        db = self.database(BEFORE)
        for owner in (A, B):
            db.sql(insert(owner, 0, "x").split(" values ")[0] +
                   f" select gen_random_uuid(), '{owner}', 'entry', 1, 1, 'n', 'c' || n, 'c' || n, 'd',"
                   " timestamptz '2026-01-01Z' + (n / 7) * interval '1 day' from generate_series(1, 400) n")
        rows, old = self.rows(db), self.shape(db)
        self.assertTrue(rows.startswith("800 "), rows)

        self.assertEqual(len(db.migrate(after=BEFORE, until=KEY)), 1)
        new = self.shape(db)
        numbers = db.sql(f"select md5(string_agg(change_seq::text, '|' order by user_id, id)) from {TABLE}")
        self.assertEqual(self.rows(db), rows)
        self.assertEqual(db.sql(f"select count(distinct (user_id, change_seq)), min(revision), max(revision) from {TABLE}"),
                         "800|1|1")
        self.assertEqual(db.sql(f"select count(*) from (select updated_at, lag(updated_at) over"
                                f" (partition by user_id order by change_seq) as before from {TABLE}) o"
                                " where updated_at < before"), "0")
        db.migrate(after=BEFORE, until=KEY)  # a second run changes nothing
        self.assertEqual((self.rows(db), self.shape(db)), (rows, new))
        self.assertEqual(db.sql(f"select md5(string_agg(change_seq::text, '|' order by user_id, id)) from {TABLE}"), numbers)
        # A row that was there before is written like any other.
        self.assertEqual(db.sql(f"update {TABLE} set revision = 2 where revision = 1 returning 1").count("1"), 800)
        rows = self.rows(db)

        db.file(BACK)
        self.assertEqual((self.rows(db), self.shape(db)), (rows, old))
        db.migrate(after=BEFORE, until=KEY)
        self.assertEqual((self.rows(db), self.shape(db)), (rows, new))


if __name__ == "__main__":
    unittest.main()
