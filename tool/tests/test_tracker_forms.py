#!/usr/bin/env python3
"""L2-006: an older form of the tracker tables and a fresh build end in the same schema and rules, no row lost.

Runs in throwaway PostgreSQL clusters (supabase/local/replay.py): no container, no network.
Called from tool/tests/test_local_gate_patterns.sh. Usage: python3 -I tool/tests/test_tracker_forms.py
"""
import importlib.util
import json
import pathlib
import re
import sys
import unittest

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

JOIN = "20261223190000"
BEFORE_JOIN = "20261223189999"
OLDER = ROOT / "supabase/local/older_tracker_form.sql"
BACK = ROOT / f"supabase/rollbacks/{JOIN}_join_tracker_table_forms.sql"
RULES = "20261224600000"
BEFORE_RULES = "20261224599999"
RULES_FILE = ROOT / f"supabase/migrations/{RULES}_tracker_tables_one_set_of_rules.sql"
RULES_BACK = ROOT / f"supabase/rollbacks/{RULES}_tracker_tables_one_set_of_rules.sql"
CONTRACT = ROOT / "supabase/tests/function_execute_contract.sql"
TABLES = ("trackers", "tracker_entries", "user_categories", "user_entries")
OBJECTS = ",".join(f"'public.{t}'::regclass" for t in (*TABLES, "v_tracker_daily_agg"))
USER = "a0000000-0000-4000-8000-000000000001"

# Everything that makes the form, without the column order, which no statement can change.
SCHEMA = f"""
select line from (
  select 'column ' || attrelid::regclass || '.' || attname || ' ' || format_type(atttypid, atttypmod) || ' '
      || attnotnull || ' ' || attgenerated::text || ' ' || coalesce(pg_get_expr(adbin, adrelid), '') as line
    from pg_attribute left join pg_attrdef on adrelid = attrelid and adnum = attnum
   where attrelid in ({OBJECTS}) and attnum > 0 and not attisdropped
  union all select 'constraint ' || conrelid::regclass || ' ' || conname || ' ' || pg_get_constraintdef(oid)
    from pg_constraint where conrelid in ({OBJECTS}) and contype <> 'n'
  union all select 'index ' || pg_get_indexdef(indexrelid) from pg_index where indrelid in ({OBJECTS})
  union all select 'trigger ' || pg_get_triggerdef(oid) from pg_trigger
    where tgrelid in ({OBJECTS}) and not tgisinternal
  union all select 'policy ' || polrelid::regclass || ' ' || polname || ' ' || polroles::regrole[]::text || ' '
      || polcmd::text || ' ' || polpermissive || ' ' || coalesce(pg_get_expr(polqual, polrelid), '') || ' '
      || coalesce(pg_get_expr(polwithcheck, polrelid), '') from pg_policy where polrelid in ({OBJECTS})
  union all select 'view ' || pg_get_viewdef('public.v_tracker_daily_agg'::regclass)
  union all select 'options ' || oid::regclass || ' ' || coalesce(reloptions::text, '') || ' ' || relrowsecurity
    from pg_class where oid in ({OBJECTS})
  union all select 'right ' || c.oid::regclass || ' ' || r || ' ' || p from pg_class c,
      unnest(array['anon','authenticated','service_role']) r,
      unnest(array['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER']) p
    where c.oid in ({OBJECTS}) and has_table_privilege(r, c.oid, p)
) x order by line collate "C"
"""


def schema(db):
    return db.sql(SCHEMA).splitlines()


def rows(db):
    """Every row as text values; a number keeps all its digits (no float in between)."""
    return {t: json.loads(db.sql(f"select coalesce(json_agg(to_jsonb(t) order by id), '[]') from public.{t} t"),
                          parse_float=str, parse_int=str) for t in TABLES}


def app_row(tracker, title, scale):
    """The columns TrackerDto.toRow writes, as the signed-in owner."""
    return (f"insert into auth.sessions (id, user_id) values ('{USER}', '{USER}') on conflict do nothing; "
            f"set request.jwt.claims = '{{\"sub\": \"{USER}\", \"session_id\": \"{USER}\"}}'; set role authenticated; "
            "insert into public.trackers (id, user_id, title, icon, color, sort_order, is_archived, value_type, unit,"
            " scale_min, scale_max, device_id, created_at, updated_at) values "
            f"('{tracker}', '{USER}', '{title}', 'i', '#000', 1, false, 'scale', '', {scale}, 5, 'dev', now(), now())")


@unittest.skipUnless(replay.server_tools(), "initdb/pg_ctl yok")
class TrackerForms(unittest.TestCase):
    maxDiff = None

    def database(self, older=False, until="~"):
        db = replay.Replay(replay.server_tools())
        db.__enter__()
        self.addCleanup(db.__exit__)
        if older:
            db.file(OLDER)
        db.migrate(until=until)
        return db

    def test_both_forms_end_in_one_schema_and_no_row_or_value_changes(self):
        older, fresh = self.database(older=True, until=BEFORE_JOIN), self.database(until=BEFORE_JOIN)
        before, at_start = rows(older), schema(older)
        self.assertNotEqual(at_start, schema(fresh), "the fixture is no other form any more")
        with self.assertRaisesRegex(replay.Failed, "device_id"):
            older.sql(app_row("b0000000-0000-4000-8000-0000000000aa", "New", 0.5))

        self.assertEqual(older.migrate(after=BEFORE_JOIN), fresh.migrate(after=BEFORE_JOIN))
        self.assertEqual(schema(older), schema(fresh))
        after = rows(older)
        for table in TABLES:
            self.assertEqual(len(after[table]), len(before[table]))
            self.assertGreater(len(before[table]), 0)
            for old, new in zip(before[table], after[table]):
                added = {k: new.pop(k) for k in set(new) - set(old)}
                self.assertEqual(new, old, table)
                self.assertEqual(set(added.values()) - {None}, set())
        # No column of either form is gone.
        columns = lambda lines: {l.split()[1] for l in lines if l.startswith("column ")}
        self.assertLessEqual(columns(at_start) | {"trackers.device_id", "tracker_entries.device_id",
                             "v_tracker_daily_agg.value_sum", "v_tracker_daily_agg.value_avg"}, columns(schema(older)))
        older.sql(app_row("b0000000-0000-4000-8000-0000000000aa", "New", 0.5))
        for db in (older, fresh):
            db.file(CONTRACT)

    def test_way_back_restores_the_older_form_and_can_go_forward_again(self):
        db = self.database(older=True, until=BEFORE_JOIN)
        form, data = schema(db), rows(db)
        db.migrate(after=BEFORE_JOIN, until=JOIN)
        joined = schema(db)
        db.file(BACK)
        self.assertEqual((schema(db), rows(db)), (form, data))
        db.migrate(after=BEFORE_JOIN, until=JOIN)
        self.assertEqual(schema(db), joined)

    def test_way_back_refuses_to_lose_new_information(self):
        db = self.database(older=True)
        joined = schema(db)
        for change, undo, reason in (
                ("trackers set device_id = 'd'", "trackers set device_id = null", "trackers with a device_id: 3"),
                ("tracker_entries set device_id = 'd'", "tracker_entries set device_id = null",
                 "tracker_entries with a device_id: 4"),
                ("trackers set scale_min = 0.5", "trackers set scale_min = null", "scale that is no integer: 3"),
                ("tracker_entries set value_num = 0.12345678901234567890123", "tracker_entries set value_num = 1",
                 "finer than double precision: 4"),
                ("tracker_entries set value_num = 1e400", "tracker_entries set value_num = 1",
                 "finer than double precision: 4"),
                ("trackers set title = 'Same' where user_id = '%s'" % USER, "trackers set title = id::text",
                 "repeated tracker titles of one user: 1")):
            with self.subTest(reason):
                db.sql(f"update public.{change}")
                with self.assertRaisesRegex(replay.Failed, re.escape(reason)):
                    db.file(BACK)
                self.assertEqual(schema(db), joined)
                db.sql(f"update public.{undo}")

    def test_rows_that_break_the_stricter_form_stop_the_migration_unchanged(self):
        db = self.database(until=BEFORE_JOIN)
        db.sql(f"insert into auth.users(id) values ('{USER}')")
        form = schema(db)
        for insert, reason in (
                ("trackers(user_id) values ('%s')", "trackers without title: 1"),
                ("trackers(user_id, title, value_type) values ('%s', 'x', 'odd')", "unknown value_type: 1"),
                ("trackers(user_id, title, value_type) values ('%s', 'x', null)", "unknown value_type: 1"),
                ("trackers(user_id, title, value_type, created_at) values ('%s', 'x', 'number', null)",
                 "trackers without a time: 1"),
                ("tracker_entries(user_id, occurred_at) values ('%s', now())", "tracker_entries without tracker_id: 1"),
                ("tracker_entries(user_id, occurred_at, created_at) values ('%s', now(), null)",
                 "tracker_entries without a time: 1"),
                ("user_categories(user_id) values ('%s')", "user_categories rows without content: 1"),
                ("user_entries(user_id) values ('%s')", "user_entries rows without content: 1")):
            with self.subTest(reason):
                db.sql("insert into public." + insert.replace("%s", USER))
                data = rows(db)
                with self.assertRaisesRegex(replay.Failed, re.escape(reason)):
                    db.migrate(after=BEFORE_JOIN, until=JOIN)
                self.assertEqual((schema(db), rows(db)), (form, data))
                db.sql(f"delete from public.{insert.split('(')[0]}")

    def test_two_trackers_with_one_title_keep_both_rows_in_either_form(self):
        for older in (True, False):
            with self.subTest(older=older):
                db = self.database(older=older, until=BEFORE_JOIN)
                if not older:
                    db.sql(f"insert into auth.users(id) values ('{USER}')")
                    db.sql(f"insert into public.trackers(user_id, title, value_type) values ('{USER}', 'Water', 'number')")
                db.migrate(after=BEFORE_JOIN)
                # The app does not ask for another title, and sync writes by id.
                db.sql(app_row("b0000000-0000-4000-8000-0000000000bb", "Water", 1))
                self.assertEqual(db.sql(f"select count(*) from public.trackers where user_id = '{USER}'"
                                        " and title = 'Water'"), "2")

    def test_every_later_migration_runs_on_the_older_form_and_a_repeat_changes_nothing(self):
        db = self.database(older=True)
        state = schema(db), rows(db)
        JOIN_FILE = next((ROOT / "supabase/migrations").glob(f"{JOIN}_*.sql"))
        db.file(JOIN_FILE)
        self.assertEqual((schema(db), rows(db)), state)
        # The functions of the later migrations, on that database.
        for name in ("function_execute_contract.sql", "final_rights_contract.sql",
                     "function_default_rights_contract.sql", "tracker_erasure_contract.sql"):
            with self.subTest(name):
                db.file(ROOT / "supabase/tests" / name)

    def test_way_back_of_the_rules_restores_the_older_rules_and_can_go_forward_again(self):
        db = self.database(older=True, until=BEFORE_RULES)
        form, data = schema(db), rows(db)
        db.migrate(after=BEFORE_RULES, until=RULES)
        ruled = schema(db)
        self.assertNotEqual(ruled, form)
        db.file(RULES_BACK)
        self.assertEqual((schema(db), rows(db)), (form, data))
        db.migrate(after=BEFORE_RULES, until=RULES)
        self.assertEqual(schema(db), ruled)

    def test_updated_at_stays_the_time_its_author_wrote_in_either_form(self):
        for older in (True, False):
            with self.subTest(older=older):
                db = self.database(older=older)
                db.sql(app_row("b0000000-0000-4000-8000-0000000000cc", "Kept", 1)
                       if older else f"insert into auth.users(id) values ('{USER}'); " +
                       app_row("b0000000-0000-4000-8000-0000000000cc", "Kept", 1))
                db.sql("update public.trackers set title = 'Changed', updated_at = '2026-03-01 00:00+00'"
                       " where id = 'b0000000-0000-4000-8000-0000000000cc'")
                self.assertEqual(db.sql("select updated_at = '2026-03-01 00:00+00' from public.trackers"
                                        " where id = 'b0000000-0000-4000-8000-0000000000cc'"), "t")

    def test_a_change_time_function_left_without_a_trigger_goes_and_a_shared_one_stays(self):
        db = self.database(until=BEFORE_RULES)
        db.sql("create function public.stamp_row() returns trigger language plpgsql as"
               " $$ begin new.updated_at = now(); return new; end $$;"
               " create function public.stamp_shared() returns trigger language plpgsql as"
               " $$ begin new.updated_at = now(); return new; end $$;"
               " create trigger trg_trackers_updated before update on public.trackers"
               " for each row execute function public.stamp_row();"
               " create trigger trg_entries_updated before update on public.tracker_entries"
               " for each row execute function public.stamp_shared();"
               " create trigger other_stamp before update on public.user_entries"
               " for each row execute function public.stamp_shared();"
               " create trigger trg_categories_updated_at before update on public.user_categories"
               " for each row execute function public.set_updated_at();")
        db.migrate(after=BEFORE_RULES, until=RULES)
        self.assertEqual(db.sql("select string_agg(proname, ',' order by proname) from pg_proc"
                                " where pronamespace = 'public'::regnamespace"
                                " and proname in ('stamp_row', 'stamp_shared', 'set_updated_at')"),
                         "set_updated_at,stamp_shared")
        self.assertEqual(db.sql("select string_agg(tgname, ',' order by tgname) from pg_trigger"
                                " where tgname in ('trg_trackers_updated', 'trg_entries_updated',"
                                " 'trg_categories_updated_at', 'other_stamp')"), "other_stamp")
        db.sql("drop trigger other_stamp on public.user_entries; drop function public.stamp_shared()")
        # A second run finds nothing left to take away.
        before = schema(db)
        db.file(RULES_FILE)
        self.assertEqual(schema(db), before)

    def test_a_policy_of_these_names_with_another_condition_stops_the_migration_unchanged(self):
        db = self.database(until=BEFORE_RULES)
        db.sql("create policy entries_select_own on public.user_entries for select to authenticated using (true);"
               " create trigger trg_trackers_updated before update on public.trackers"
               " for each row execute function public.set_updated_at()")
        form = schema(db)
        with self.assertRaisesRegex(replay.Failed, re.escape("another condition: entries_select_own on user_entries")):
            db.migrate(after=BEFORE_RULES, until=RULES)
        self.assertEqual(schema(db), form)

    def test_missing_values_of_the_fresh_form_get_the_column_default(self):
        db = self.database(until=BEFORE_JOIN)
        db.sql(f"insert into auth.users(id) values ('{USER}'); insert into public.trackers"
               "(user_id, title, value_type, sort_order, is_archived, created_at, updated_at) values "
               f"('{USER}', 'x', 'scale', null, null, '2026-02-01 00:00+00', '2026-03-01 00:00+00')")
        db.migrate(after=BEFORE_JOIN)
        self.assertEqual(db.sql("select title, sort_order, is_archived, value_type, created_at = '2026-02-01 00:00+00',"
                                " updated_at = '2026-03-01 00:00+00' from public.trackers"), "x|0|f|scale|t|t")


if __name__ == "__main__":
    unittest.main()
