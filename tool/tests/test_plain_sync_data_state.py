#!/usr/bin/env python3
"""L2-133: how much plain sync data is stored encrypted as well, and the owner's removal of it (20261224850000).

On a throwaway PostgreSQL with the set-up of test_encrypted_sync_order.py. Synthetic rows only.
"""
import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("order", ROOT / "tool/tests/test_encrypted_sync_order.py")
order = importlib.util.module_from_spec(spec)
spec.loader.exec_module(order)
replay, record, A, B, SECURE = order.replay, order.record, order.A, order.B, order.TABLE

KEY = "20261224850000"
BACK = ROOT / f"supabase/rollbacks/{KEY}_plain_sync_data_state.sql"
DRAFT = ROOT / "supabase/migrations/DRAFT_plain_sync_close_writes.sql.pending"
OLD, LATER = "2026-01-01T00:00:00.123789Z", "2026-01-02T00:00:00Z"
SAME_ON_THE_PHONE = "2026-01-01T00:00:00.123Z"


def tracker(n, owner=A, at=OLD):
    return (f"insert into public.trackers (id, user_id, title, created_at, updated_at)"
            f" values ('{record(n)}', '{owner}', 'T', '{at}', '{at}')")


def entry(n, of, owner=A, at=OLD):
    return (f"insert into public.tracker_entries (id, user_id, tracker_id, occurred_at, value_num, created_at, updated_at)"
            f" values ('{record(n)}', '{owner}', '{record(of)}', '{at}', 1, '{at}', '{at}')")


def secure(n, kind, owner=A, at=SAME_ON_THE_PHONE, root=1):
    gone = ", now()" if kind == "tombstone" else ", null"
    return (f"insert into {SECURE} (id, user_id, record_type, schema_version, key_version, nonce_b64, ciphertext_b64,"
            f" content_hash, device_id, updated_at, deleted_at) values ('{record(n)}', '{owner}', '{kind}', 1, {root}, 'n', 'c',"
            f" 'h', 'd', '{at}'{gone})")


def claim(version, origin="kept", owner=A):
    return ("insert into public.sync_root_claims (user_id, key_version, key_check_b64, origin)"
            f" values ('{owner}', {version}, '{str(version) * 43}', '{origin}')")


class PlainSyncData(unittest.TestCase):
    setUpClass = classmethod(order.Order.setUpClass.__func__)
    database, session, act = order.Order.database, order.Order.session, order.Order.act
    waiting = order.Order.waiting

    def filled(self, closed=False):
        db = self.database()
        if closed:
            db.file(DRAFT)
        # The guard asks who is signed in; here the owner of the database sets the scene.
        db.sql("alter table public.sync_root_claims disable trigger user")
        db.sql("; ".join([
            claim(1), claim(1, owner=B),
            tracker(1), entry(11, 1), entry(12, 1), secure(1, "tracker"), secure(11, "entry"), secure(12, "tombstone"),
            # an entry that is not converted holds its tracker
            tracker(2), entry(21, 2), entry(22, 2), secure(2, "tracker"), secure(21, "entry"),
            # an older app wrote after the conversion
            tracker(3, at=LATER), secure(3, "tracker"),
            tracker(4),
            # the same id in another account or as another kind of record is no copy
            tracker(5), secure(5, "tracker", owner=B), tracker(6), secure(6, "entry"),
            tracker(8, owner=B), secure(8, "tracker", owner=B)]))
        return db

    def state(self, db):
        return db.sql("select source, state, accounts, records from ops_private.plain_sync_state()").splitlines()

    def remove(self, db, *given, columns="source, records"):
        return db.sql(f"select {columns} from ops_private.plain_sync_remove({', '.join(given)})").splitlines()

    def plain(self, db):
        return db.sql("select right(id::text, 2)::int from (select id from public.trackers union all"
                      " select id from public.tracker_entries) p order by 1").split()

    def test_every_plain_row_has_one_state(self):
        db = self.filled()
        self.assertEqual(self.state(db), [
            "tracker_entries|converted|1|3", "tracker_entries|not_converted|1|1",
            "trackers|converted|2|3", "trackers|encrypted_older|1|1", "trackers|not_converted|1|3",
            "user_categories|never_read|0|0", "user_entries|never_read|0|0"])

    def test_the_time_of_a_phone_without_its_zone(self):
        db = self.database()
        # (plain time, encrypted time): the wall clock kept as UTC, then the true time.
        cases = [
            ("2026-06-01T13:00:00.123789Z", "2026-06-01T10:00:00.123Z", "converted"),  # +03:00
            ("2026-06-01T15:45:00.123Z", "2026-06-01T10:00:00.123Z", "converted"),  # +05:45
            ("2026-06-02T00:00:00.123Z", "2026-06-01T10:00:00.123Z", "converted"),  # +14:00
            ("2026-06-01T05:00:00.123Z", "2026-06-01T10:00:00.123Z", "converted"),  # -05:00
            ("2026-06-01T19:00:00.123Z", "2026-06-01T10:00:00.123Z", "converted"),  # Tokyo
            ("2026-06-01T03:00:00.123Z", "2026-06-01T10:00:00.123Z", "converted"),  # Los Angeles
            # taken over from the plain row itself: 14 hours before it
            ("2026-06-01T10:00:00.123Z", "2026-05-31T20:00:00.123Z", "converted"),
            # an hour of work in between, on either side: nobody can say here
            ("2026-06-01T13:59:10.123Z", "2026-06-01T10:00:00.123Z", "time_unclear"),
            ("2026-06-01T09:59:10.123Z", "2026-06-01T10:00:00.123Z", "time_unclear"),
            # later than any zone explains
            ("2026-06-02T00:00:00.124Z", "2026-06-01T10:00:00.123Z", "encrypted_older"),
            ("2026-05-31T21:59:00.123Z", "2026-06-01T10:00:00.123Z", "converted"),
        ]
        db.sql(claim(1))
        for n, (plain, encrypted, _) in enumerate(cases, 41):
            db.sql(tracker(n, at=plain) + "; " + secure(n, "tracker", at=encrypted))
        found = db.sql("select state from ops_private.plain_sync_rows order by id").splitlines()
        self.assertEqual(found, [state for _, _, state in cases])

    def test_a_copy_under_a_root_that_was_left_is_no_copy(self):
        db = self.filled(closed=True)
        db.sql(claim(2, "next"))
        self.assertEqual(self.remove(db), ["tracker_entries|3", "trackers|2"])
        db.sql(claim(3, "restart"))
        self.assertIn("tracker_entries|closed_root|1|3", self.state(db))
        self.assertEqual(self.remove(db), ["tracker_entries|0", "trackers|1"])
        # Stored again under the root of today; then that one is taken back.
        db.sql(f"update {SECURE} set key_version = 3, revision = revision + 1 where id = '{record(1)}'")
        self.assertIn("trackers|converted|2|2", self.state(db))
        db.sql(claim(4, "back"))
        self.assertEqual(self.remove(db), ["tracker_entries|0", "trackers|1"])

    def test_a_copy_under_a_root_nobody_claimed_is_no_copy(self):
        db = self.database()
        db.sql("; ".join([tracker(1), secure(1, "tracker")]))
        self.assertIn("trackers|closed_root|1|1", self.state(db))
        self.assertEqual(self.remove(db), ["tracker_entries|0", "trackers|0"])
        db.sql(claim(1))
        self.assertEqual(self.remove(db), ["tracker_entries|0", "trackers|1"])

    def test_an_older_snapshot_is_refused(self):
        db = self.filled(closed=True)
        with self.assertRaisesRegex(replay.Failed, "call it in read committed"):
            db.sql("begin isolation level repeatable read; select * from ops_private.plain_sync_remove(5); commit")

    def test_the_rehearsal_and_a_wrong_number_remove_nothing(self):
        db = self.filled()
        before = self.plain(db)
        self.assertEqual(self.remove(db, columns="*"), ["tracker_entries|3|0", "trackers|2|1"])
        with self.assertRaisesRegex(replay.Failed, "plain rows can still be written; nothing removed"):
            self.remove(db, "5")
        db.file(DRAFT)
        for wrong in ("0", "4", "6"):
            with self.assertRaisesRegex(replay.Failed, f"{wrong} rows expected, 5 found; nothing removed"):
                self.remove(db, wrong)
        self.assertEqual(self.plain(db), before)

    def test_only_converted_rows_go_and_nothing_goes_along(self):
        db = self.filled(closed=True)
        stored = db.sql(f"select count(*) from {SECURE}")
        self.assertEqual(self.remove(db, "5"), ["tracker_entries|3", "trackers|2"])
        # 2 stays for its entry 22; 3 to 6 are not converted.
        self.assertEqual(self.plain(db), ["2", "3", "4", "5", "6", "22"])
        self.assertEqual(db.sql(f"select count(*) from {SECURE}"), stored)
        self.assertEqual(self.remove(db), ["tracker_entries|0", "trackers|0"])
        # The next conversion lets the rest of it go.
        db.sql(secure(22, "entry"))
        self.assertEqual(self.remove(db, "2"), ["tracker_entries|1", "trackers|1"])

    def test_only_entries_hang_on_a_tracker(self):
        # Another table that goes along with a tracker would need its own rule.
        db = self.database()
        self.assertEqual(db.sql("select conrelid::regclass from pg_constraint where contype = 'f' and confrelid in"
                                " ('public.trackers'::regclass, 'public.tracker_entries'::regclass)"),
                         "tracker_entries")

    def test_one_account_and_an_older_app_still_at_work(self):
        db = self.filled(closed=True)
        self.assertEqual(self.remove(db, "null", f"'{B}'"), ["tracker_entries|0", "trackers|1"])
        db.sql(tracker(9, at="now"))
        self.assertEqual(self.remove(db), ["tracker_entries|0", "trackers|1"])
        self.assertEqual(self.remove(db, "null", "null", "interval '0'"), ["tracker_entries|3", "trackers|2"])
        for wrong in ("null", "interval '-1 day'"):
            with self.assertRaisesRegex(replay.Failed, "not a waiting time"):
                self.remove(db, "null", "null", wrong)
        self.assertEqual(self.remove(db, "1", f"'{B}'"), ["tracker_entries|0", "trackers|1"])

    def test_a_write_beside_the_removal_is_not_lost(self):
        db = self.filled()
        # A write that began before the closing holds entry 11 while the removal starts: it waits, counts again and stops.
        writer = self.session(db, "begin; update public.tracker_entries set value_num = 2, updated_at = now()"
                                  f" where id = '{record(11)}'; select pg_sleep(3); commit")
        for _ in range(600):
            if db.sql("select count(*) from pg_stat_activity where wait_event = 'PgSleep'") == "1":
                break
        db.file(DRAFT)
        with self.assertRaisesRegex(replay.Failed, "5 rows expected, 1 found; nothing removed"):
            self.remove(db, "5")
        self.assertEqual(writer.wait(timeout=60), 0)
        self.assertIn("11", self.plain(db))

    def test_nobody_else_reads_or_calls_it(self):
        db = self.database()
        db.file(DRAFT)
        for role in ("anon", "authenticated", "service_role"):
            for ask in ("select * from ops_private.plain_sync_rows", "select * from ops_private.plain_sync_state()",
                        "select * from ops_private.plain_sync_remove()",
                        "select ops_private.plain_sync_writes_closed()"):
                with self.assertRaisesRegex(replay.Failed, "permission denied"):
                    db.sql(f"set role {role}; {ask}")

    def test_the_way_back_leaves_every_record(self):
        db = self.filled()
        before = self.plain(db)
        db.file(BACK)
        self.assertEqual(db.sql("select count(*) from pg_class where relname like 'plain_sync%'"), "0")
        self.assertEqual(db.sql("select count(*) from pg_proc where proname like 'plain_sync%'"), "0")
        self.assertEqual(self.plain(db), before)

    def test_the_draft_closes_writing_and_leaves_reading_and_erasing(self):
        db = self.filled()
        self.act(db, tracker(31))
        db.file(DRAFT)
        self.assertEqual(db.sql("select ops_private.plain_sync_writes_closed()"), "t")
        for write in (tracker(32), entry(33, 1), "update public.trackers set title = 'x'",
                      "update public.tracker_entries set note = 'x'",
                      f"insert into public.user_categories (user_id, name) values ('{A}', 'x')",
                      f"insert into public.user_entries (user_id) values ('{A}')"):
            with self.assertRaisesRegex(replay.Failed, "42501.*permission denied"):
                self.act(db, write)
        self.assertEqual(self.act(db, "select count(*) from public.trackers"), "7")
        self.assertEqual(self.act(db, f"select public.erase_tracker_records(array['{record(1)}']::uuid[])"), "t")
        self.assertEqual([n for n in self.plain(db) if n in ("1", "11", "12")], [])
        db.sql("grant insert, update on public.trackers, public.tracker_entries to authenticated")
        self.assertEqual(db.sql("select ops_private.plain_sync_writes_closed()"), "f")
        with self.assertRaisesRegex(replay.Failed, "plain rows can still be written"):
            self.remove(db, "0")
        self.act(db, tracker(32))


if __name__ == "__main__":
    unittest.main()
