#!/usr/bin/env python3
"""L2-220a: the marks of the first month (20261224900000) on a throwaway PostgreSQL.

supabase/tests/usage_counts_contract.sql holds the rules: a mark only with the account's own current
consent, gone at once with a withdrawal, with the account and after 90 days; no number about fewer than
10 people in the report. Here the way back and forward again, and each protection of the migration taken out once: the
contract must fail then.
"""
import importlib.util
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

KEY = "20261224900000"
BEFORE = str(int(KEY) - 1)
MIGRATION = ROOT / f"supabase/migrations/{KEY}_usage_counts.sql"
BACK = ROOT / f"supabase/rollbacks/{KEY}_usage_counts.sql"
CONTRACT = ROOT / "supabase/tests/usage_counts_contract.sql"
RETENTION = ROOT / "supabase/tests/server_record_retention_contract.sql"
A = "a2200000-0000-4000-8000-0000000000aa"

MUTATIONS = [
    # no mark without the account's consent
    ("  if not ai_gateway_private.consent_active(uid, 'usage_count')\n    or exists",
     "  if exists"),
    # taken back once: not counted again, also after a new consent
    ("d.purpose = 'usage_count' and not d.granted) then", "false) then"),
    # a withdrawal and a new consent in one call
    ("  if not new.granted or not ai_gateway_private", "  if not ai_gateway_private"),
    # a withdrawal removes the marks
    ("    delete from ai_gateway_private.usage_marks where user_id = new.user_id;", "    null;"),
    # only the own account
    ("  if p_account is distinct from uid then", "  if false then"),
    # no guest
    ("    select 1 from auth.users u where u.id = uid and u.is_anonymous = false",
     "    select 1 from auth.users u where u.id = uid"),
    # a return only after a first entry of the same week
    ("    if not exists (select 1 from ai_gateway_private.usage_marks m",
     "    if false and not exists (select 1 from ai_gateway_private.usage_marks m"),
    # never before its day, by the server's day less one
    ("    if fits = 'too_early' then", "    if false then"),
    ("p_today < p_cohort_week + d.after_days - 1 then", "p_today < p_cohort_week + d.after_days then"),
    ("p_today < p_cohort_week + d.after_days - 1 then", "p_today < p_cohort_week + d.after_days - 2 then"),
    # the week of a first entry is a Monday, at most 57 days ago, a day ahead of us at most
    ("  if fits = 'invalid_mark' then", "  if false then"),
    ("p_cohort_week > p_today + 1 or", "p_cohort_week > p_today or"),
    ("p_cohort_week > p_today + 1 or", "p_cohort_week > p_today + 2 or"),
    ("p_cohort_week < p_today - 57 then", "p_cohort_week < p_today - 56 then"),
    ("p_cohort_week < p_today - 57 then", "p_cohort_week < p_today - 58 then"),
    # an old account is no new person; a second phone is told
    ("::date < p_cohort_week - 7) then", "::date < p_cohort_week - 8) then"),
    ("      return 'already';", "      return 'counted';"),
    # the arrival without a time of day
    ("default pg_catalog.date_trunc('day', pg_catalog.now(), 'UTC')\n"
     "    check (recorded_at = pg_catalog.date_trunc('day', recorded_at, 'UTC')),", "default pg_catalog.now(),"),
    # the account removed, its marks go
    ("references auth.users(id) on delete cascade,", "references auth.users(id),"),
    # 90 days
    ("('usage_marks', interval '90 days', 'recorded_at')", "('usage_marks', interval '900 days', 'recorded_at')"),
    # the job removes them
    ("  delete from ai_gateway_private.usage_marks d using due\n   where d.user_id = due.user_id and d.event = due.event;",
     "  delete from ai_gateway_private.usage_marks d using due\n   where false and d.user_id = due.user_id;"),
    # no number about fewer than 10 people: a week, those who came back, those who did not
    ("                when w.people < 10 then 'small group' end as closed,", "                end as closed,"),
    ("           w.d1 >= 10 and w.people - w.d1 >= 10 as show_1,", "           w.people - w.d1 >= 10 as show_1,"),
    ("           w.d1 >= 10 and w.people - w.d1 >= 10 as show_1,", "           w.d1 >= 10 as show_1,"),
    ("           w.d7 >= 10 and w.people - w.d7 >= 10 as show_7,", "           w.people - w.d7 >= 10 as show_7,"),
    ("           w.d7 >= 10 and w.people - w.d7 >= 10 as show_7,", "           w.d7 >= 10 as show_7,"),
    ("           w.d30 >= 10 and w.people - w.d30 >= 10 as show_30", "           w.people - w.d30 >= 10 as show_30"),
    ("           w.d30 >= 10 and w.people - w.d30 >= 10 as show_30", "           w.d30 >= 10 as show_30"),
    # nor through the difference between those who agreed and the weeks shown
    ("case when a.n - s.shown >= 10 then a.n end", "case when a.n >= 10 then a.n end"),
    # only a final week, and none whose first marks are gone
    ("p_today < w.cohort_week + 58 then", "p_today < w.cohort_week + 57 then"),
    ("p_today >= w.cohort_week + 89 then", "p_today >= w.cohort_week + 90 then"),
    ("                when p_today >= w.cohort_week + 89 then 'over'\n", ""),
]


class UsageCounts(unittest.TestCase):
    migrations = None

    def setUp(self):
        self.tools = replay.server_tools()
        if self.tools is None:
            self.skipTest("no Postgres server tools")

    def database(self):
        db = replay.Replay(self.tools)
        db.__enter__()
        self.addCleanup(db.__exit__)
        if self.migrations is None:
            db.migrate(until=KEY)
        else:
            db.migrate(until=BEFORE)
            db.migrate(self.migrations, after=BEFORE)
        return db

    def test_the_contract(self):
        self.database().file(CONTRACT)

    def test_the_way_back_and_forward_again(self):
        db = self.database()
        db.sql(f"insert into auth.users (id, is_anonymous) values ('{A}', false);"
               " insert into ai_gateway_private.consent_decisions"
               " (user_id, purpose, granted, text_version, scope_version, decided_at)"
               f" values ('{A}', 'usage_count', true, 'usage-v1', 1, now());"
               " insert into ai_gateway_private.usage_marks (user_id, event, cohort_week)"
               f" values ('{A}', 'first_entry', date_trunc('week', now())::date)")
        db.file(BACK)
        self.assertEqual(db.sql("select to_regclass('ai_gateway_private.usage_marks') is null"), "t")
        self.assertEqual(db.sql("select count(*) from public.server_record_periods() where kind = 'usage_marks'"), "0")
        self.assertEqual(db.sql("select ai_gateway_private.consent_is_current('usage_count', 'usage-v1', 1)"), "f")
        # What a person chose stays as proof; the job runs without the kind.
        self.assertEqual(db.sql("select count(*) from ai_gateway_private.consent_decisions"
                                " where purpose = 'usage_count'"), "1")
        self.assertNotIn("usage_marks", db.sql("select public.purge_expired_server_records()"))
        # A phone sends all its decisions together: the others are still recorded.
        db.sql(f"set request.jwt.claims = '{{\"sub\": \"{A}\", \"role\": \"authenticated\"}}';"
               " set role authenticated;"
               f" select public.consent_record('{A}', jsonb_build_array("
               "jsonb_build_object('purpose', 'usage_count', 'granted', true, 'textVersion', 'usage-v1',"
               " 'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - interval '2 hours'),"
               "jsonb_build_object('purpose', 'external_access', 'granted', false, 'textVersion', 'external-v1',"
               " 'scopeVersion', 1, 'scope', '[]'::jsonb, 'decidedAt', now() - interval '1 hour')))")
        self.assertEqual(db.sql("select count(*) from ai_gateway_private.consent_decisions"
                                " where purpose = 'external_access' and not granted"), "1")
        db.file(MIGRATION)
        db.sql(f"delete from auth.users where id = '{A}'")
        db.file(CONTRACT)
        # The retention contract asks for the newest state (a client with its country): the later migrations first.
        db.migrate(after=KEY)
        db.file(CONTRACT)
        db.file(RETENTION)


class EachProtectionCounts(unittest.TestCase):
    def test_each_protection_taken_out_makes_the_contract_fail(self):
        if replay.server_tools() is None:
            self.skipTest("no Postgres server tools")
        text = MIGRATION.read_text(encoding="utf-8")
        # Untouched it passes; otherwise every change below would look noticed.
        whole = unittest.TestResult()
        UsageCounts("test_the_contract").run(whole)
        self.assertTrue(whole.wasSuccessful(), (whole.failures + whole.errors)[:1])
        for old, new in MUTATIONS:
            with self.subTest(old=old.strip()[:60]), tempfile.TemporaryDirectory(prefix="lifeos-l2-220a-") as folder:
                self.assertEqual(text.count(old), 1, old)
                pathlib.Path(folder, MIGRATION.name).write_text(text.replace(old, new), encoding="utf-8")
                mutated = type("Mutated", (UsageCounts,), {"migrations": pathlib.Path(folder)})
                result = unittest.TestResult()
                mutated("test_the_contract").run(result)
                self.assertEqual(result.skipped, [], "skipped")
                self.assertGreaterEqual(len(result.failures) + len(result.errors), 1, f"not noticed: {old!r}")
                problem = (result.failures + result.errors)[0][1]
                self.assertIn("usage_counts_contract.sql", problem, f"broke elsewhere: {old!r}\n{problem[-600:]}")


if __name__ == "__main__":
    unittest.main(verbosity=2)
