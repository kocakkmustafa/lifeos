#!/usr/bin/env python3
"""L2-107: the rights contract notices every kind of new or widened object (no container, no network).

Each case changes a freshly built database in one point and expects final_rights_contract.sql to name it.
Called from tool/tests/test_local_gate_patterns.sh. Usage: python3 -I tool/tests/test_final_rights.py
"""
import importlib.util
import pathlib
import re
import sys
import unittest

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("replay", ROOT / "supabase/local/replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)

CONTRACT = ROOT / "supabase/tests/final_rights_contract.sql"
NARROW = "20261223000000"
BACK = ROOT / f"supabase/rollbacks/{NARROW}_narrow_job_role_rights.sql"
FUNCTIONS = "20261223010000"
GRANT = "20261223130000"
GRANT_BACK = ROOT / f"supabase/rollbacks/{GRANT}_mcp_code_grant.sql"
FUNCTIONS_BACK = ROOT / f"supabase/rollbacks/{FUNCTIONS}_narrow_server_function_rights.sql"

# (change, way back, what the contract has to say)
CASES = {
    "new table, closed": (
        "create table public.extra(id int); alter table public.extra enable row level security;"
        " revoke all on public.extra from anon, authenticated, service_role",
        "drop table public.extra", "table public.extra"),
    "new table without row rules": (
        "create table public.extra(id int)", "drop table public.extra", "table public.extra NO-ROW-SECURITY"),
    "new view with its owner's rights": (
        "create view public.extra as select 1 as x", "drop view public.extra", "view public.extra OWNER-RIGHTS"),
    "new sequence": ("create sequence public.extra", "drop sequence public.extra", "sequence public.extra"),
    "new schema": ("create schema extra", "drop schema extra", "schema extra"),
    "new function": (
        "create function public.extra() returns int language sql set search_path = '' as 'select 1';"
        " revoke all on function public.extra() from public, anon, authenticated, service_role",
        "drop function public.extra()", "function public.extra() caller-rights"),
    "function that lost its search path": (
        "alter function public.mcp_resolve(text,text) reset search_path",
        "alter function public.mcp_resolve(text,text) set search_path = ''",
        "function public.mcp_resolve(text,text) owner-rights OPEN-SEARCH-PATH service_role"),
    "second, open policy": (
        "create policy extra on public.trackers for select using (true)", "drop policy extra on public.trackers",
        "policy public.trackers extra SELECT public using true check -"),
    "policy that is gone": (
        "drop policy trackers_delete_own on public.trackers",
        "create policy trackers_delete_own on public.trackers for delete using (auth.uid() = user_id)",
        "Listed, not in the database:\n  policy public.trackers trackers_delete_own DELETE"),
    "row rules switched off": (
        "alter table public.webhook_events disable row level security",
        "alter table public.webhook_events enable row level security",
        "table public.webhook_events NO-ROW-SECURITY"),
    "column opened to accounts": (
        "grant select (raw_payload) on public.subscriptions to authenticated",
        "revoke select (raw_payload) on public.subscriptions from authenticated", "original_transaction_id,product_id,raw_payload"),
    "table opened to guests": (
        "grant select on public.user_profiles to anon", "revoke select on public.user_profiles from anon",
        "table public.user_profiles anon=r"),
    "right through PUBLIC": (
        "grant select on public.user_profiles to public", "revoke select on public.user_profiles from public",
        "table public.user_profiles anon=r authenticated=r"),
    "job role may empty a table": (
        "grant truncate on public.trackers to service_role", "revoke truncate on public.trackers from service_role",
        "table public.trackers authenticated=rawd service_role=D"),
    "right for a new role": (
        "create role extra_job; grant select on public.trackers to extra_job",
        "drop owned by extra_job; drop role extra_job", "other role extra_job on public.trackers"),
    "role inside a stronger role": (
        "grant service_role to authenticated", "revoke service_role from authenticated",
        "member authenticated of service_role"),
    "open default for new tables": (
        "alter default privileges for role postgres in schema public grant select on tables to anon",
        "alter default privileges for role postgres in schema public revoke select on tables from anon",
        "default tables anon=SELECT"),
    "guard switched off": (
        "alter table public.trackers disable trigger lifeos_erasure_guard",
        "alter table public.trackers enable trigger lifeos_erasure_guard",
        "public.lifeos_guard_erased_tracker_record() DISABLED-OR-CHANGED"),
    "guard that watches less": (
        "create or replace trigger subscriptions_reject_stale_notification before update on public.subscriptions"
        " for each row when (false) execute function public.subscriptions_reject_stale_notification()",
        "create or replace trigger subscriptions_reject_stale_notification before update on public.subscriptions"
        " for each row execute function public.subscriptions_reject_stale_notification()",
        "FOR EACH ROW WHEN (false) EXECUTE FUNCTION public.subscriptions_reject_stale_notification()"),
    "our function on a table of the platform": (
        "create trigger extra before insert on auth.users for each row execute function public.set_updated_at()",
        "drop trigger extra on auth.users", "trigger extra BEFORE INSERT ON auth.users"),
    "rewrite rule": (
        "create rule extra as on delete to public.trackers do instead nothing", "drop rule extra on public.trackers",
        "rule extra on public.trackers"),
    "our rows behind a schema of the platform": (
        "create schema graphql_public; create function graphql_public.extra() returns setof public.trackers"
        " language sql security definer set search_path = '' as 'select * from public.trackers'",
        "drop schema graphql_public cascade", "platform function graphql_public.extra() owner-rights"),
    "our rows behind the API, named without their schema": (
        "create schema graphql_public; create function graphql_public.extra() returns bigint language plpgsql"
        " security definer set search_path = public as 'begin return (select count(*) from trackers); end'",
        "drop schema graphql_public cascade", "platform function graphql_public.extra() owner-rights"),
    "any function behind the API": (
        "create schema graphql_public; create function graphql_public.extra() returns int language sql as 'select 1'",
        "drop schema graphql_public cascade", "platform function graphql_public.extra()"),
    "the platform's own function with its owner's rights": (
        "create schema graphql_public; create function graphql_public.graphql() returns int language sql"
        " security definer as 'select 1'",
        "drop schema graphql_public cascade", "platform function graphql_public.graphql() owner-rights"),
    "owner-rights function elsewhere, named without schema": (
        "create function storage.extra() returns bigint language plpgsql security definer set search_path = public"
        " as 'begin return (select count(*) from trackers); end'",
        "drop function storage.extra()", "platform function storage.extra() owner-rights"),
    "account list through a function in auth": (
        "create function auth.extra() returns bigint language sql security definer set search_path = auth"
        " as 'select count(*) from users'",
        "drop function auth.extra()", "platform function auth.extra() owner-rights"),
    "account list through a function elsewhere": (
        "create function storage.extra() returns bigint language sql security definer set search_path = ''"
        " as 'select count(*) from auth.users'",
        "drop function storage.extra()", "platform function storage.extra() owner-rights"),
    "copy of our rows behind the API": (
        "create schema graphql_public; create table graphql_public.extra as select * from public.trackers",
        "drop schema graphql_public cascade", "platform table graphql_public.extra"),
    "table of the platform opened to guests": (
        "create schema net; create table net.extra(id int); grant select on net.extra to anon",
        "drop schema net cascade", "platform table net.extra anon=SELECT"),
    "table of the platform opened to everyone": (
        "create schema net; create table net.extra(id int); grant select on net.extra to public",
        "drop schema net cascade", "platform table net.extra PUBLIC=SELECT"),
    "view on our rows in a schema of the platform": (
        "create view storage.extra as select * from public.trackers", "drop view storage.extra",
        "platform view storage.extra"),
    "account list opened to guests": (
        "grant select (id) on auth.users to anon", "revoke select (id) on auth.users from anon",
        "platform table auth.users anon=SELECT"),
    "extension behind the API": (
        "create extension pg_trgm schema public", "drop extension pg_trgm", "extension pg_trgm in public"),
    "changes sent out": (
        "create publication extra for table public.trackers", "drop publication extra", "publication extra sends public.trackers"),
    "role that passes the row rules": (
        "alter role authenticated bypassrls", "alter role authenticated nobypassrls", "role authenticated BYPASSRLS"),
    "new login inside the job role": (
        "create role extra_login login in role service_role", "drop role extra_login", "member extra_login of service_role"),
    "new login inside the owner": (
        "create role extra_login login in role postgres", "drop role extra_login", "member extra_login of postgres"),
    "new login that reads everything": (
        "create role extra_login login bypassrls in role pg_read_all_data", "drop role extra_login",
        "member extra_login of pg_read_all_data"),
    "new role that passes the row rules": (
        "create role extra_login bypassrls", "drop role extra_login", "role extra_login BYPASSRLS"),
    "guest that may log in": ("alter role anon login", "alter role anon nologin", "role anon LOGIN"),
    "guest that may copy the server": (
        "alter role anon replication", "alter role anon noreplication", "role anon REPLICATION"),
    "schema right that may be passed on": (
        "grant usage on schema mcp_private to service_role with grant option",
        "revoke grant option for usage on schema mcp_private from service_role", "schema mcp_private service_role=U*"),
    "right that may be passed on": (
        "grant select on public.trackers to authenticated with grant option",
        "revoke grant option for select on public.trackers from authenticated", "authenticated=r*awd"),
    "schema open to a new role": (
        "create role extra_job; grant usage on schema mcp_private to extra_job",
        "drop owned by extra_job; drop role extra_job", "other role extra_job on schema mcp_private"),
    "new file bucket": (
        "insert into storage.buckets(id, name) values ('extra', 'extra')", "delete from storage.buckets", "bucket extra"),
    "file policy": (
        "create policy extra on storage.objects for select using (true)", "drop policy extra on storage.objects",
        "policy storage.objects extra SELECT public using true check -"),
}

# pg_cron is not in the replay: a table of its shape, filled with what the migrations schedule.
CRON = "create schema cron; create table cron.job(jobname text, schedule text, command text, username text, active bool)"
SCHEDULED = re.compile(r"^\s*perform cron\.schedule\(\s*'([^']+)',\s*'([^']+)',\s*\$job\$(.*?)\$job\$", re.M | re.S)


@unittest.skipUnless(replay.server_tools(), "initdb/pg_ctl yok")
class FinalRights(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.db = replay.Replay(replay.server_tools())
        cls.db.__enter__()
        cls.addClassCleanup(cls.db.__exit__)
        cls.db.migrate()

    def complaint(self, db=None):
        db = db or self.db
        try:
            db.file(CONTRACT)
        except replay.Failed:
            return (db.dir / "out").read_text(encoding="utf-8")  # the error itself is cut to its end
        return ""

    def test_every_change_is_named_and_its_way_back_is_clean(self):
        self.assertEqual(self.complaint(), "")
        for name, (change, back, said) in CASES.items():
            with self.subTest(name):
                self.db.sql(change)
                try:
                    self.assertIn(said, self.complaint())
                finally:
                    self.db.sql(back)
        self.assertEqual(self.complaint(), "")

    def test_the_jobs_are_exactly_those_the_migrations_schedule(self):
        jobs = {}
        for path in sorted((ROOT / "supabase/migrations").glob("*.sql")):
            jobs.update({name: (at, what) for name, at, what in SCHEDULED.findall(path.read_text(encoding="utf-8"))})
        self.assertGreaterEqual(len(jobs), 2)
        self.db.sql(CRON)
        try:
            for name, (at, what) in jobs.items():
                self.db.sql(f"insert into cron.job values ('{name}', '{at}', $j${what}$j$, 'postgres', true)")
            self.assertEqual(self.complaint(), "")
            self.db.sql("insert into cron.job values ('extra', '* * * * *', 'select 1', 'postgres', true)")
            self.assertIn("job extra as postgres at * * * * *: select 1", self.complaint())
            self.db.sql("delete from cron.job where jobname = 'extra'; update cron.job set active = false")
            self.assertIn("as postgres SWITCHED-OFF at", self.complaint())
        finally:
            self.db.sql("drop schema cron cascade")

    def test_the_contract_leaves_nothing_behind(self):
        self.assertEqual(self.complaint(), "")
        self.assertEqual(self.db.sql("select count(*) from storage.objects"), "0")
        self.assertEqual(self.db.sql("select count(*) from storage.buckets"), "0")

    def test_without_the_narrowing_the_contract_fails_and_the_way_back_restores_exactly_that(self):
        with replay.Replay(replay.server_tools()) as db:
            db.migrate(until="20261222999999")
            before = self.complaint(db)
            for said in ("table public.trackers authenticated=rawd service_role=dD", "default sequences anon=UPDATE",
                         "function public.mcp_revoke(text) owner-rights authenticated service_role"):
                self.assertIn(said, before)
            db.migrate(after="20261222999999", until=NARROW)
            db.file(BACK)
            self.assertEqual(self.complaint(db), before)

    def test_the_way_back_of_the_server_function_rights_restores_exactly_the_earlier_state(self):
        with replay.Replay(replay.server_tools()) as db:
            db.migrate(until=NARROW + "~")
            before = self.complaint(db)
            self.assertIn("table public.subscriptions service_role=rawd", before)
            db.migrate(after=NARROW + "~", until=FUNCTIONS + "~")
            self.assertNotIn("table public.subscriptions service_role=rawd", self.complaint(db))
            db.file(FUNCTIONS_BACK)
            self.assertEqual(self.complaint(db), before)

    def test_the_way_back_of_the_code_grant_restores_exactly_the_earlier_state(self):
        shape = ("select string_agg(x, chr(10) order by x) from (select pg_get_functiondef(p.oid) as x from pg_proc p"
                 " where p.proname like 'mcp%' union all select pg_get_constraintdef(c.oid) from pg_constraint c"
                 " where c.connamespace = 'mcp_private'::regnamespace union all select attrelid::regclass || attname"
                 " from pg_attribute where attrelid::regclass::text like 'mcp_private.%' and attnum > 0"
                 " and not attisdropped) s")
        with replay.Replay(replay.server_tools()) as db:
            db.migrate(until=str(int(GRANT) - 1))
            before = self.complaint(db), db.sql(shape)
            user = "16600000-0000-4000-8000-00000000000a"
            db.sql(f"insert into auth.users(id) values ('{user}'); insert into mcp_private.tokens"
                   f" (token_id,user_id,key_sha256,categories,label,expires_at) values (repeat('a',32),'{user}',"
                   "repeat('0',64),'{life}','old',now() + interval '90 days'); insert into mcp_private.snapshots"
                   " (token_id,nonce,ciphertext,byte_size) values (repeat('a',32),repeat('n',16),'x',1)")
            db.migrate(after=str(int(GRANT) - 1), until=GRANT)
            closed = "select (select revoked_at is not null from mcp_private.tokens), (select count(*) from mcp_private.snapshots)"
            self.assertEqual(db.sql(closed), "t|0", "a token without a grant stays open")
            self.assertNotEqual((self.complaint(db), db.sql(shape)), before)
            db.file(GRANT_BACK)
            self.assertEqual((self.complaint(db), db.sql(shape)), before)


if __name__ == "__main__":
    unittest.main()
