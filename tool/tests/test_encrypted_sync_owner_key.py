#!/usr/bin/env python3
"""L2-128: the new key of encrypted_sync_records with rows already there, and its way back.

The migration runs on a database that holds rows, the way back restores the old
key, and it stops without touching a row once two accounts share an id.
"""
import importlib.util
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

KEY = "20261223020000"
BEFORE = str(int(KEY) - 1)
BACK = ROOT / f"supabase/rollbacks/{KEY}_encrypted_sync_owner_record_key.sql"
A, B = (f"a1280000-0000-4000-8000-00000000000{n}" for n in (1, 2))
SHARED = "'a1280000-0000-4000-8000-0000000000ff'"


def put(owner, record, count):
    return ("insert into public.encrypted_sync_records (id, user_id, record_type, schema_version, key_version, nonce_b64,"
            " ciphertext_b64, content_hash, device_id, updated_at, deleted_at) select "
            f"{record}, '{owner}', 'entry', 1, 1, 'n' || n, 'c' || n, 'h' || n, 'd', now() - n * interval '1 day',"
            f" case when n % 5 = 0 then now() end from generate_series(1, {count}) n")


class OwnerKey(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if replay.server_tools() is None:
            raise unittest.SkipTest("no Postgres server tools")

    def rows(self, db):
        return db.sql("select count(*) || ' ' || md5(string_agg(r::text, '|' order by user_id, id))"
                      " from public.encrypted_sync_records r")

    def shape(self, db):
        """Constraints, indexes, rights, row rules and triggers of the table."""
        return db.sql("""
          select conname || ' ' || pg_get_constraintdef(oid) from pg_constraint
           where conrelid = 'public.encrypted_sync_records'::regclass
          union all select indexdef from pg_indexes where tablename = 'encrypted_sync_records'
          union all select relacl::text || relrowsecurity from pg_class
           where oid = 'public.encrypted_sync_records'::regclass
          union all select policyname || cmd || coalesce(qual, '') || coalesce(with_check, '') from pg_policies
           where tablename = 'encrypted_sync_records'
          union all select pg_get_triggerdef(oid) from pg_trigger
           where tgrelid = 'public.encrypted_sync_records'::regclass and not tgisinternal
          order by 1""")

    def test_rows_survive_the_move_and_the_way_back(self):
        with replay.Replay(replay.server_tools()) as db:
            db.migrate(until=BEFORE)
            db.sql(f"insert into auth.users (id) values ('{A}'), ('{B}')")
            db.sql(f"insert into auth.sessions (id, user_id) values (\'{A}\', \'{A}\'), (\'{B}\', \'{B}\')")
            db.sql(put(A, "gen_random_uuid()", 500))
            db.sql(put(B, "gen_random_uuid()", 500))
            db.sql(put(A, SHARED, 1))
            with self.assertRaisesRegex(replay.Failed, "duplicate key"):  # the defect itself
                db.sql(put(B, SHARED, 1))
            rows, old = self.rows(db), self.shape(db)
            self.assertTrue(rows.startswith("1001 "), rows)

            for _ in range(2):  # a second run changes nothing
                self.assertEqual(len(db.migrate(after=BEFORE, until=KEY)), 1)
                self.assertEqual(self.rows(db), rows)
                self.assertIn("encrypted_sync_records_pkey PRIMARY KEY (user_id, id)", self.shape(db))

            db.file(BACK)
            self.assertEqual((self.rows(db), self.shape(db)), (rows, old))

            # Once both hold it: the way back stops, names the number, keeps rows and key.
            db.migrate(after=BEFORE, until=KEY)
            db.sql(put(B, SHARED, 1))
            rows, new = self.rows(db), self.shape(db)
            with self.assertRaisesRegex(replay.Failed, "nothing changed: 1 record ids"):
                db.file(BACK)
            self.assertEqual((self.rows(db), self.shape(db)), (rows, new))

    def test_a_held_table_stops_the_move_instead_of_blocking_everyone(self):
        with replay.Replay(replay.server_tools()) as db:
            db.migrate(until=BEFORE)
            old = self.shape(db)
            reader = subprocess.Popen(
                [str(db.tools / "psql"), "-X", "-q", "-h", str(db.dir), "-U", "postgres", "-d", "postgres",
                 "-c", "begin; lock table public.encrypted_sync_records in access share mode;"
                       " set application_name = 'reader'; select pg_sleep(60)"],
                env=db.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            try:
                db.sql("do $$ begin for i in 1..200 loop exit when exists (select 1 from pg_locks where relation ="
                       " 'public.encrypted_sync_records'::regclass and pid <> pg_backend_pid());"
                       " perform pg_sleep(0.05); end loop; end $$")
                # Without a transaction around it, as psql -f runs a file.
                with self.assertRaisesRegex(replay.Failed, "lock timeout"):
                    db.file(next((ROOT / "supabase/migrations").glob(f"{KEY}_*.sql")))
            finally:
                reader.terminate()
                reader.wait()
            self.assertEqual(self.shape(db), old)

    def test_the_draft_that_removes_old_deletions_still_fits(self):
        with replay.Replay(replay.server_tools()) as db:
            db.migrate()
            # The draft's own contract signs in with the older, single claim.
            db.sql("create or replace function auth.uid() returns uuid language sql stable as"
                   " $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$")
            # A record deleted before the draft comes: the draft stamps it.
            owner = "eeeeeeee-0000-0000-0000-0000000000ee"
            db.sql(f"insert into auth.users (id) values ('{owner}')")
            db.sql(f"insert into auth.sessions (id, user_id) values (\'{owner}\', \'{owner}\')")
            db.sql(f"begin; set local request.jwt.claim.sub = '{owner}';"
                   " insert into public.encrypted_sync_records (id, user_id, record_type, schema_version, key_version,"
                   " nonce_b64, ciphertext_b64, content_hash, device_id, updated_at, deleted_at) values"
                   f" (gen_random_uuid(), '{owner}', 'tombstone', 1, 1, '', 'x', '', '', now(), now()); commit")
            db.file(ROOT / "supabase/migrations/DRAFT_encrypted_sync_tombstone_purge.sql.pending")
            self.assertEqual(db.sql("select count(*) from public.encrypted_sync_records"
                                    " where server_deleted_at is not null"), "1")
            self.assertIn("TOMBSTONE PURGE CONTRACT OK", db.file(ROOT / "supabase/drafts/encrypted_sync_tombstone_purge_contract.sql"))


if __name__ == "__main__":
    unittest.main()
