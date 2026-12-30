#!/usr/bin/env python3
"""L2-130: the stored amount of an account and the limit on it (20261224840000), and its number of records (20261230100000).

On a throwaway PostgreSQL with the set-up of test_encrypted_sync_order.py: every request is its own psql session
with the rights of a signed-in account. Synthetic rows only.
"""
import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("order", ROOT / "tool/tests/test_encrypted_sync_order.py")
order = importlib.util.module_from_spec(spec)
spec.loader.exec_module(order)
replay, insert, replace, A, B, TABLE = order.replay, order.insert, order.replace, order.A, order.B, order.TABLE

KEY = "20261224840000"
BEFORE = str(int(KEY) - 1)
BACK = ROOT / f"supabase/rollbacks/{KEY}_encrypted_sync_usage_quota.sql"
RAISED = "20261230100000"
RAISED_BACK = ROOT / f"supabase/rollbacks/{RAISED}_encrypted_sync_record_limit.sql"
QUOTA = "ops_private.encrypted_sync_quota"
USAGE = "ops_private.encrypted_sync_usage"
FULL = "PT413.*sync_quota_exceeded"
# Every row of these tests: nonce 'n', device 'd', type 'entry', hash = content.
REST = 7


def size(content):
    return 2 * len(content) + REST


def erase(owner, n, revision):
    """A deletion as the app sends it: the record becomes a small tombstone."""
    return replace(owner, n, "gone", revision).replace(
        "set ", "set record_type = 'tombstone', deleted_at = now(), ", 1)


class UsageQuota(unittest.TestCase):
    setUpClass = classmethod(order.Order.setUpClass.__func__)
    database, session, act = order.Order.database, order.Order.session, order.Order.act
    side_by_side, waiting, held = order.Order.side_by_side, order.Order.waiting, order.Order.held
    shape, rows = order.Order.shape, order.Order.rows

    def used(self, db, owner=A):
        return db.sql(f"select live_records, deleted_records, stored_bytes from {USAGE} where user_id = '{owner}'")

    def limit(self, db, records=1000, size=100000, record=50000, enforce=True):
        db.sql(f"update ops_private.encrypted_sync_quota set enforce = {enforce}, max_records = {records},"
               f" max_bytes = {size}, max_record_bytes = {record} where singleton")

    def refused(self, db, write, owner=A):
        before = self.used(db, owner), self.rows(db)
        with self.assertRaisesRegex(replay.Failed, FULL):
            self.act(db, write, owner)
        self.assertEqual((self.used(db, owner), self.rows(db)), before)

    def right(self, db):
        """The running count is what a new count finds."""
        self.assertEqual(db.sql("select ops_private.encrypted_sync_recount()"), "0")

    def test_the_count_follows_writes_changes_and_deletions(self):
        db = self.database(KEY)
        self.act(db, insert(A, 1, "abc"))
        self.act(db, insert(A, 2, "de"))
        self.act(db, insert(B, 1, "of B"), owner=B)
        self.assertEqual(self.used(db), f"2|0|{size('abc') + size('de')}")
        self.act(db, replace(A, 1, "abcdef", 1))
        self.assertEqual(self.used(db), f"2|0|{size('abcdef') + size('de')}")
        self.act(db, erase(A, 1, 2))
        gone = size("gone") + len("tombstone") - len("entry")
        self.assertEqual(self.used(db), f"1|1|{gone + size('de')}")
        self.right(db)
        # The archive erasure and the end of an account delete rows for good.
        self.act(db, f"delete from {TABLE} where user_id = '{A}'")
        self.assertEqual(self.used(db), "0|0|0")
        self.assertEqual(self.used(db, B), f"1|0|{size('of B')}")
        db.sql(f"delete from auth.users where id = '{B}'")
        self.assertEqual(self.used(db, B), "")

    def test_a_broken_or_lost_upload_leaves_no_trace(self):
        db = self.database(KEY)
        self.act(db, insert(A, 1, "first"))
        before = self.used(db)
        for broken in (insert(A, 1, "twice"), insert(A, 2, "x") + "; select 1 / 0",
                       replace(A, 1, "blind", 7, ask=False)):
            with self.assertRaises(replay.Failed):
                self.act(db, "begin; " + broken + "; commit" if ";" in broken else broken)
        self.act(db, replace(A, 1, "a longer one", 5))  # an old version: nothing stored
        self.assertEqual(self.used(db), before)
        self.right(db)

    def test_many_requests_at_once_are_all_counted(self):
        db = self.database(KEY)
        self.act(db, insert(A, 50, "old"))
        answers = self.side_by_side(
            db, [insert(A, n, "x" * n) + " returning 'stored'" for n in range(1, 7)] + [erase(A, 50, 1)])
        self.assertEqual(answers, ["stored"] * 7)
        self.assertEqual(self.used(db).split("|")[:2], ["6", "1"])
        self.right(db)

    def test_two_devices_at_the_edge_store_only_what_fits(self):
        db = self.database(KEY)
        self.limit(db, size=3 * size("1234"))
        self.act(db, insert(A, 1, "1234"))
        answers = self.side_by_side(db, [insert(A, n, "1234") + " returning 'stored'" for n in range(2, 8)])
        self.assertEqual(answers.count("stored"), 2, answers)
        self.assertEqual(sum("sync_quota_exceeded" in a for a in answers), 4, answers)
        self.assertEqual(self.used(db), f"3|0|{3 * size('1234')}")
        self.right(db)

    def test_a_deletion_of_all_and_a_write_side_by_side_end_without_a_deadlock(self):
        db = self.database(KEY)
        for n in range(1, 9):
            self.act(db, insert(A, n, "abc"))
        for _ in range(3):
            answers = self.side_by_side(db, [f"delete from {TABLE} where user_id = '{A}' and id <> '{order.record(8)}'",
                                             insert(A, 9, "new") + " on conflict do nothing"]
                                        + [f"update {TABLE} set ciphertext_b64 = 'y', revision = revision + 1"
                                           f" where user_id = '{A}' and id = '{order.record(n)}'" for n in (3, 8)])
            self.assertFalse([a for a in answers if "deadlock" in a], answers)
        self.right(db)

    def test_switched_off_it_only_counts(self):
        db = self.database(KEY)
        self.assertEqual(db.sql("select enforce from ops_private.encrypted_sync_quota"), "f")
        self.limit(db, records=0, size=0, record=0, enforce=False)
        self.act(db, insert(A, 1, "abc"))
        self.assertEqual(self.used(db), f"1|0|{size('abc')}")
        db.sql("delete from ops_private.encrypted_sync_quota where singleton")  # no setting: no limit, still counted
        self.act(db, insert(A, 2, "abc"))
        self.assertEqual(self.used(db), f"2|0|{2 * size('abc')}")

    def test_above_a_lowered_limit_only_growth_is_refused_and_the_way_back_works(self):
        db = self.database(KEY)
        for n in (1, 2, 3):
            self.act(db, insert(A, n, "x" * 100))
        for limits in ({"records": 1}, {"size": 250}):
            self.limit(db, **limits)
            self.refused(db, insert(A, 9, "x"))
        self.refused(db, replace(A, 1, "x" * 101, 1))
        self.act(db, replace(A, 1, "y" * 100, 1))  # as large as before
        self.act(db, replace(A, 1, "y" * 50, 2))   # smaller, still above the limit
        self.act(db, erase(A, 2, 1))
        self.act(db, erase(A, 3, 1))
        self.act(db, insert(B, 1, "x" * 100), owner=B)  # another account has its own room
        self.act(db, insert(A, 9, "x" * 20))  # there is room again
        self.refused(db, insert(A, 10, "x" * 100))
        self.limit(db)
        self.act(db, insert(A, 10, "x" * 100))
        self.right(db)

    def test_a_deletion_goes_through_even_where_it_is_larger_than_the_record(self):
        db = self.database(KEY)
        self.act(db, insert(A, 1, "x"))
        self.limit(db, records=1, size=30, record=0)
        self.act(db, erase(A, 1, 1))
        self.assertEqual(self.used(db).split("|")[:2], ["0", "1"])
        # and one of a record the server never had
        self.act(db, insert(A, 2, "gone").replace("updated_at)", "updated_at, deleted_at)").replace("00Z')", "00Z', now())"))
        self.assertEqual(self.used(db).split("|")[:2], ["0", "2"])

    def test_deletions_are_no_way_around_the_limit(self):
        db = self.database(KEY)
        self.limit(db, records=2, size=6000)

        def deletion(n, content):
            return (insert(A, n, content).replace("updated_at)", "updated_at, deleted_at)")
                    .replace("00Z')", "00Z', now())"))
        self.act(db, deletion(1, "x" * 1000))
        self.act(db, deletion(2, "x" * 1000))
        self.act(db, deletion(3, "x" * 900))
        self.refused(db, deletion(4, "x" * 1100))  # large: counts as a record
        self.act(db, deletion(4, "x"))
        self.refused(db, deletion(5, "x"))  # twice the number of records
        # Neither is a deletion written again larger, however small it stays.
        for n in (1, 2, 3):
            self.act(db, replace(A, n, "x", 1))
        self.limit(db, records=2, size=600)
        self.act(db, replace(A, 1, "x" * 400, 2))
        self.limit(db, records=2, size=400)
        self.refused(db, replace(A, 2, "x" * 200, 2))
        # nor with another id in the same write
        self.refused(db, replace(A, 2, "x" * 200, 2).replace("set ", "set id = gen_random_uuid(), ", 1))
        self.act(db, replace(A, 2, "y", 2))
        # Brought back, a deletion is a record again.
        self.refused(db, replace(A, 4, "x" * 200, 1).replace("set ", "set deleted_at = null, ", 1))

    def test_adding_and_deleting_in_turn_ends_at_three_times_the_limit(self):
        db = self.database(KEY)
        self.limit(db, records=2)
        for n in range(1, 6):
            self.act(db, insert(A, n, "x"))
            self.act(db, erase(A, n, 1))
        self.act(db, insert(A, 6, "x"))
        self.assertEqual(self.used(db).split("|")[:2], ["1", "5"])
        self.refused(db, insert(A, 7, "x"))
        self.act(db, replace(A, 6, "xy", 1))
        self.act(db, erase(A, 6, 2))  # a real deletion still goes through
        self.right(db)

    def test_one_record_has_its_own_limit(self):
        db = self.database(KEY)
        self.act(db, insert(A, 1, "x" * 100))
        self.limit(db, record=size("x" * 50))
        self.refused(db, insert(A, 2, "x" * 51))
        with self.assertRaisesRegex(replay.Failed, f"record_bytes={size('x' * 101)} limit={size('x' * 50)}"):
            self.act(db, replace(A, 1, "x" * 101, 1))
        self.act(db, replace(A, 1, "x" * 99, 1))
        self.act(db, insert(A, 2, "x" * 50))
        # Another column is no way around it.
        self.refused(db, replace(A, 2, "x" * 50, 1).replace("set ", "set device_id = repeat('d', 99), ", 1))

    def test_nobody_else_reads_or_turns_it(self):
        db = self.database(KEY)
        self.act(db, insert(A, 1, "abc"))
        for role in ("anon", "authenticated", "service_role"):
            for ask in (f"select * from {USAGE}", "select * from ops_private.encrypted_sync_quota",
                        "update ops_private.encrypted_sync_quota set enforce = false where singleton",
                        "select ops_private.encrypted_sync_recount()"):
                with self.assertRaisesRegex(replay.Failed, "42501|permission denied"):
                    db.sql(f"set role {role}; {ask}")

    def test_rows_and_shape_on_the_way_there_and_back(self):
        db = self.database(BEFORE)
        self.act(db, insert(A, 1, "abc"))
        self.act(db, insert(A, 2, "abc"))
        self.act(db, erase(A, 2, 1))
        rows, old = self.rows(db), self.shape(db)
        db.migrate(after=BEFORE, until=KEY)
        self.assertEqual(self.rows(db), rows)
        self.assertEqual(self.used(db).split("|")[:2], ["1", "1"])  # what was there is counted
        self.right(db)
        db.sql(f"update {USAGE} set stored_bytes = 1 where user_id = '{A}'")
        self.assertEqual(db.sql("select ops_private.encrypted_sync_recount()"), "1")
        self.right(db)
        db.file(BACK)
        self.assertEqual((self.rows(db), self.shape(db)), (rows, old))

    def test_the_raised_number_of_records_and_its_way_back(self):
        db = self.database(str(int(RAISED) - 1))
        setting = f"select enforce, max_records, max_bytes, max_record_bytes from {QUOTA}"
        # What a new row would get, tried without leaving one.
        fresh = f"begin; delete from {QUOTA}; insert into {QUOTA} default values; {setting}; rollback"
        self.act(db, insert(A, 1, "abc"))
        used, old = self.used(db), self.shape(db)
        self.assertEqual(db.sql(setting), "f|200000|268435456|262144")
        self.assertEqual(db.migrate(after=str(int(RAISED) - 1), until=RAISED), [RAISED_BACK.name])
        raised = "f|500000|268435456|262144"
        self.assertEqual((db.sql(setting), db.sql(fresh), self.used(db)), (raised, raised, used))
        # Exactly the number holds once somebody switches it on. The count is set by hand: no half a million rows.
        db.sql(f"update {QUOTA} set enforce = true where singleton")
        db.sql(f"update {USAGE} set live_records = 499999 where user_id = '{A}'")
        self.act(db, insert(A, 2, "abc"))
        self.refused(db, insert(A, 3, "abc"))
        # Neither way touches the switch or a size.
        db.sql(f"update {QUOTA} set max_bytes = 5, max_record_bytes = 4 where singleton")
        db.file(RAISED_BACK)
        self.assertEqual(db.sql(setting), "t|200000|5|4")
        db.file(ROOT / f"supabase/migrations/{RAISED_BACK.name}")
        self.assertEqual(db.sql(setting), "t|500000|5|4")
        db.file(RAISED_BACK)
        self.assertEqual((db.sql(fresh), self.shape(db)), ("f|200000|268435456|262144", old))


if __name__ == "__main__":
    unittest.main()
