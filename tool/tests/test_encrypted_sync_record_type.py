#!/usr/bin/env python3
"""L2-230: the record type `record`, its erasure for good, and the way back (20261230110000).

On a throwaway PostgreSQL with the set-up of test_encrypted_sync_order.py: every request is its own psql session
with the rights of a signed-in account. What one session alone shows (batch limits, other kinds, other accounts) is
held by supabase/tests/encrypted_sync_record_type_contract.sql; here stand the state before the migration, requests
side by side, and the way there and back. Synthetic rows only.
"""
import importlib.util
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("order", ROOT / "tool/tests/test_encrypted_sync_order.py")
order = importlib.util.module_from_spec(spec)
spec.loader.exec_module(order)
replay, replace, record, A, B, TABLE = order.replay, order.replace, order.record, order.A, order.B, order.TABLE

KEY = "20261230110000"
BEFORE = str(int(KEY) - 1)
BACK = ROOT / f"supabase/rollbacks/{KEY}_encrypted_sync_record_type.sql"
MARKERS = "public.tracker_erasure_markers"


def put(owner, n, kind="record", version=2):
    return (order.insert(owner, n, "sealed").replace("'entry', 1,", f"'{kind}', {version},"))


def mark(owner, n, kind="record"):
    return f"insert into {MARKERS} (user_id, id, entity_type) values ('{owner}', '{record(n)}', '{kind}')"


def deletion(n, revision, version=2):
    return (f"update {TABLE} set record_type = 'tombstone', deleted_at = now(), schema_version = {version},"
            f" revision = {revision + 1} where id = '{record(n)}'")


def erase(*numbers):
    return "select public.erase_sync_records(array[{}]::uuid[])".format(",".join(f"'{record(n)}'" for n in numbers))


class RecordType(unittest.TestCase):
    setUpClass = classmethod(order.Order.setUpClass.__func__)
    database, session, act = order.Order.database, order.Order.session, order.Order.act
    waiting, rows = order.Order.waiting, order.Order.rows

    def shape(self, db):
        """Table, rules, rights and functions of both tables."""
        return order.Order.shape(self, db) + "\n" + db.sql(f"""
          select conname || ' ' || pg_get_constraintdef(oid) from pg_constraint where conrelid = '{MARKERS}'::regclass
          union all select relacl::text || relrowsecurity from pg_class where oid = '{MARKERS}'::regclass
          union all select tablename || policyname || cmd || coalesce(qual, '') || coalesce(with_check, '')
            from pg_policies where tablename in ('encrypted_sync_records', 'tracker_erasure_markers')
          union all select oid::regprocedure || md5(prosrc) || coalesce(proacl::text, '') from pg_proc
           where proname like '%erase%' or proname like 'encrypted_sync%'
          order by 1""")

    def stored(self, db):
        """Everything of both tables, to compare before and after."""
        return self.rows(db), db.sql(f"select string_agg(m::text, '|' order by user_id, id) from {MARKERS} m")

    def seen(self, db, owner=A):
        return self.act(db, f"select coalesce(string_agg(right(id::text, 1) || record_type, ',' order by id), '')"
                            f" from {TABLE}", owner)

    def test_the_type_and_its_marker_are_refused_before_and_stored_after(self):
        db = self.database(BEFORE)
        for write in (put(A, 1), mark(A, 2)):
            with self.assertRaisesRegex(replay.Failed, "23514"):
                self.act(db, write)
        db.migrate(after=BEFORE, until=KEY)
        for write in (put(A, 1), mark(A, 2)):
            self.act(db, write)
        self.assertEqual(self.seen(db), "1record")
        self.assertEqual(self.act(db, f"select right(id::text, 1) || entity_type from {MARKERS}"), "2record")
        for write in (put(A, 3, "health"), mark(A, 3, "health")):
            with self.assertRaisesRegex(replay.Failed, "23514"):
                self.act(db, write)

    def test_version_order_format_and_count_hold_for_the_type(self):
        db = self.database(KEY)
        self.act(db, put(A, 1))
        self.act(db, put(A, 2))
        with self.assertRaisesRegex(replay.Failed, "PT409.*version conflict"):
            self.act(db, deletion(1, 5))
        with self.assertRaisesRegex(replay.Failed, "PT409.*format conflict"):
            self.act(db, deletion(1, 1, version=1))
        self.act(db, deletion(1, 1))
        # Written last, read last; one record and one deletion are counted.
        self.assertEqual(self.act(db, f"select string_agg(right(id::text, 1), '' order by change_seq) from {TABLE}"), "21")
        usage = "select live_records, deleted_records from ops_private.encrypted_sync_usage"
        self.assertEqual(db.sql(usage), "1|1")
        self.assertEqual(self.act(db, erase(1, 2)), "t")
        self.assertEqual(db.sql(usage), "0|0")
        self.assertEqual(db.sql("select ops_private.encrypted_sync_recount()"), "0")
        self.assertEqual(db.sql("select enforce from ops_private.encrypted_sync_quota"), "f")

    def beside(self, db, first, second):
        """`second` starts while `first` is done but not committed; its answer once it is."""
        claims = f'{{"sub":"{A}","role":"authenticated","session_id":"{A}"}}'
        open_one = subprocess.Popen(
            [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres"],
            env={**db.env, "PGOPTIONS": f"-c request.jwt.claims={claims} -c role=authenticated"},
            stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT, text=True)
        open_one.stdin.write(f"begin; {first};\n")
        open_one.stdin.flush()
        for _ in range(600):
            if int(db.sql("select count(*) from pg_locks where locktype = 'advisory' and granted")):
                break
            db.sql("select pg_sleep(0.05)")
        late = self.session(db, second)
        self.waiting(db, 1)
        open_one.communicate("commit;\n", timeout=60)
        return late.communicate(timeout=60)[0].strip()

    def test_a_write_that_waited_for_the_erasure_is_refused(self):
        db = self.database(KEY)
        self.act(db, put(A, 1))
        self.assertIn("permanently erased", self.beside(db, erase(1, 2), put(A, 2)))
        self.assertEqual(self.seen(db), "")

    def test_an_erasure_that_waited_for_a_write_sees_it(self):
        db = self.database(KEY)
        self.assertEqual(self.beside(db, put(A, 1), erase(1)), "t")
        self.assertEqual(self.seen(db), "")
        # A tracker written meanwhile is seen as one: it stays, without a marker.
        self.assertEqual(self.beside(db, put(A, 3, "tracker", 1), erase(3)), "f")
        self.assertEqual(self.seen(db), "3tracker")
        self.assertEqual(db.sql(f"select string_agg(right(id::text, 1), '') from {MARKERS}"), "1")

    def test_an_account_that_goes_takes_rows_and_markers_along(self):
        db = self.database(KEY)
        for owner in (A, B):
            self.act(db, put(owner, 1), owner)
            self.act(db, put(owner, 2), owner)
            self.act(db, erase(2), owner)
        db.sql(f"delete from auth.users where id = '{A}'")
        self.assertEqual(db.sql(f"select (select string_agg(user_id::text, '') from {TABLE}),"
                                f" (select string_agg(user_id::text, '') from {MARKERS})"), f"{B}|{B}")

    # The move and the way back.

    def full(self, db):
        """Rows and markers of the types that were there before, and a deletion in the later format."""
        for n, kind in enumerate(("tracker", "entry", "plan"), 1):
            self.act(db, put(A, n, kind, 1))
            self.act(db, mark(A, n + 3, kind))
        self.act(db, put(A, 7, "entry", 2))
        self.act(db, deletion(7, 1))

    def test_rows_and_shape_on_the_way_there_and_back(self):
        db = self.database(BEFORE)
        old = self.shape(db)
        db.migrate(after=BEFORE, until=KEY)
        new = self.shape(db)
        self.assertNotEqual(new, old)
        db.file(BACK)  # with nothing stored
        self.assertEqual(self.shape(db), old)

        self.full(db)
        stored = self.stored(db)
        for _ in range(2):  # a second run changes nothing
            self.assertEqual(len(db.migrate(after=BEFORE, until=KEY)), 1)
            self.assertEqual((self.stored(db), self.shape(db)), (stored, new))
        db.file(BACK)  # a deletion in format 2 is no reason to stop, and stays
        self.assertEqual((self.stored(db), self.shape(db)), (stored, old))

    def test_the_way_back_refuses_while_a_record_or_its_marker_exists(self):
        for write, numbers in ((put(A, 8), "1 rows and 0 erasure markers"),
                               (mark(A, 8), "0 rows and 1 erasure markers")):
            with self.subTest(numbers):
                db = self.database(KEY)
                self.full(db)
                self.act(db, write)
                before = self.stored(db), self.shape(db)
                with self.assertRaisesRegex(replay.Failed, f"nothing changed: {numbers}"):
                    db.file(BACK)
                self.assertEqual((self.stored(db), self.shape(db)), before)

    def test_the_way_back_passes_once_the_record_is_only_a_deletion(self):
        db = self.database(KEY)
        self.act(db, put(A, 1))
        self.act(db, deletion(1, 1))
        db.file(BACK)
        self.assertEqual(self.seen(db), "1tombstone")


if __name__ == "__main__":
    unittest.main()
