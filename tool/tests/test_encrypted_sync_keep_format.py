#!/usr/bin/env python3
"""L2-131: an update never lowers the format of an encrypted record (20261224820000).

On a throwaway PostgreSQL with the set-up of test_encrypted_sync_order.py: every request is its own psql session
with the rights of a signed-in account. Each test names what happened before the migration. Synthetic rows only.
"""
import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("order", ROOT / "tool/tests/test_encrypted_sync_order.py")
order = importlib.util.module_from_spec(spec)
spec.loader.exec_module(order)
replay, insert, replace, A, B, TABLE = order.replay, order.insert, order.replace, order.A, order.B, order.TABLE

KEY = "20261224820000"
BEFORE = str(int(KEY) - 1)
BACK = ROOT / f"supabase/rollbacks/{KEY}_encrypted_sync_keep_format.sql"


def format_of(write, version):
    """The same write, in another format."""
    return write.replace(" where ", f", schema_version = {version} where ", 1)


class KeepFormat(unittest.TestCase):
    setUpClass = classmethod(order.Order.setUpClass.__func__)
    database, session, act = order.Order.database, order.Order.session, order.Order.act
    shape, rows = order.Order.shape, order.Order.rows

    def newer(self, until):
        db = self.database(until)
        self.act(db, insert(A, 1, "new").replace("'entry', 1,", "'entry', 2,"))
        return db

    def stored(self, db, n=1, owner=A):
        return self.act(db, f"select ciphertext_b64, schema_version, revision from {TABLE}"
                            f" where id = '{order.record(n)}'", owner)

    def test_an_older_format_does_not_replace_a_newer_one(self):
        db = self.newer(BEFORE)
        self.act(db, format_of(replace(A, 1, "old", 1), 1))
        self.assertEqual(self.stored(db), "old|1|2")  # before: the newer fields are gone

        db = self.newer(KEY)
        change = self.act(db, f"select change_seq from {TABLE}")
        for write in (format_of(replace(A, 1, "old", 1), 1),
                      format_of(replace(A, 1, "old", 1), 0),
                      # a deletion of an app that cannot read the record
                      format_of(replace(A, 1, "gone", 1), 1).replace("set ", "set record_type = 'tombstone',"
                                                                     " deleted_at = now(), ", 1)):
            with self.assertRaisesRegex(replay.Failed, "PT409.*format conflict"):
                self.act(db, write)
        self.assertEqual(self.stored(db), "new|2|1")
        self.assertEqual(self.act(db, f"select change_seq from {TABLE}"), change)

    def test_the_rule_holds_for_a_job_of_the_server_too(self):
        db = self.newer(KEY)
        with self.assertRaisesRegex(replay.Failed, "format conflict"):
            db.sql(f"update {TABLE} set schema_version = 1, revision = revision + 1")

    def test_the_same_and_a_higher_format_go_through(self):
        db = self.newer(KEY)
        self.act(db, replace(A, 1, "edit", 1))
        self.act(db, format_of(replace(A, 1, "same", 2), 2))
        self.act(db, format_of(replace(A, 1, "higher", 3), 3))
        self.assertEqual(self.stored(db), "higher|3|4")

    def test_a_missing_format_is_refused_as_before(self):
        db = self.newer(KEY)
        with self.assertRaisesRegex(replay.Failed, "23502"):
            self.act(db, format_of(replace(A, 1, "none", 1), "null"))

    def test_an_erased_record_may_come_back_in_any_format_and_accounts_stay_apart(self):
        db = self.newer(KEY)
        self.act(db, insert(B, 1, "of B"), owner=B)
        self.act(db, format_of(replace(B, 1, "B again", 1), 1), owner=B)
        self.assertEqual(self.stored(db, owner=B), "B again|1|2")
        self.act(db, f"delete from {TABLE} where user_id = '{A}'")
        self.act(db, insert(A, 1, "again"))
        self.assertEqual(self.stored(db), "again|1|1")

    def test_nobody_may_call_the_function(self):
        db = self.database(KEY)
        self.assertEqual(db.sql("select string_agg(r, ',') from unnest(array['anon', 'authenticated', 'service_role']) r"
                                " where has_function_privilege(r, 'public.encrypted_sync_records_keep_format()',"
                                " 'execute')"), "")

    def test_rows_and_shape_on_the_way_there_and_back(self):
        db = self.newer(BEFORE)
        rows, old = self.rows(db), self.shape(db)
        db.migrate(after=BEFORE, until=KEY)
        new = self.shape(db)
        self.assertNotEqual(new, old)
        db.migrate(after=BEFORE, until=KEY)  # a second run changes nothing
        self.assertEqual((self.rows(db), self.shape(db)), (rows, new))
        db.file(BACK)
        self.assertEqual((self.rows(db), self.shape(db)), (rows, old))


if __name__ == "__main__":
    unittest.main()
