#!/usr/bin/env python3
"""Drill for backup.py and restore.py: made-up rows, two local databases, there and back again.

  python3 -I supabase/ops/backup/drill.py            everything; the local stack or `supabase db start` must run
  python3 -I supabase/ops/backup/drill.py Settings   only the cases that need no database

The copy is made from the local stack (port 3111). It is restored into a second, empty project that
the drill starts on port 3130 and removes at the end. The made-up rows are taken out of the local
stack again. The scheduled jobs of the local stack rest while the drill runs, because some of them change
or delete rows by age, and are switched on again at the end (after a hard kill:
`supabase db reset --local`). The PostgreSQL programs run from the image of the local database, so their version is
the right one. Needs docker, supabase, age and age-keygen. Nothing is skipped: what is missing fails.
"""
import difflib
import fcntl
import json
import os
import pathlib
import re
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import time
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SOURCE = "postgresql://postgres:postgres@127.0.0.1:3111/postgres"
TARGET = "postgresql://postgres:postgres@127.0.0.1:3130/postgres"
PROJECT = "lifeos-restore-drill"
APP = ("public", "ai_gateway_private", "mcp_private", "ops_private", "supabase_migrations")
MARK = "drill-marker-7f3a"
TOKEN = "d" * 32
A, B = "d0000000-0000-4000-8000-00000000000a", "d0000000-0000-4000-8000-00000000000b"

ROWS = f"""
begin;
insert into auth.users (id, instance_id, aud, role, email, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, is_anonymous)
values ('{A}', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '{MARK}-a@one.example', '{{}}', '{{"n": "Ayşe"}}', now(), now(), false),
       ('{B}', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '{MARK}-b@two.example', '{{}}', '{{}}', now(), now(), false);
insert into auth.identities (provider_id, user_id, identity_data, provider, created_at, updated_at)
values ('{A}', '{A}', '{{"sub": "{A}"}}', 'email', now(), now());
insert into auth.sessions (id, user_id, created_at, updated_at) values (gen_random_uuid(), '{A}', now(), now());
insert into auth.refresh_tokens (token, user_id, session_id, revoked)
select '{MARK}-token', '{A}', id, false from auth.sessions where user_id = '{A}';
insert into public.user_profiles (user_id, data) values ('{A}', jsonb_build_object('note', '{MARK} ''quoted'' ' || E'line\\nbreak\\ttab \\\\. ğüş 漢字 🌙'));
insert into public.trackers (id, user_id, title, scale_min) values ('{A}', '{A}', '{MARK}', 0.10), ('{B}', '{B}', '', null);
insert into public.tracker_entries (user_id, tracker_id, value_num, value_text)
select '{A}', '{A}', n / 7.0, case when n % 3 = 0 then null else 'v' || n end from generate_series(1, 500) n;
insert into ai_gateway_private.used_trials (key_hash, gone_at) values (sha256('{MARK}'), now());
insert into mcp_private.tokens (token_id, user_id, key_sha256, categories, label, expires_at, revoked_at)
values ('{TOKEN}', '{A}', repeat('a', 64), '{{health}}', 'drill', now() + interval '1 hour', now());
insert into mcp_private.access_log (token_id, tool, outcome) values ('{TOKEN}', 'drill', 'ok');
insert into ops_private.refused_calls (subject, slot, calls) values ('mcp', '2001-02-03 04:05+00', 7);
commit;
"""
CLEAN = f"""
delete from auth.users where id in ('{A}', '{B}');
delete from ai_gateway_private.used_trials where key_hash = sha256('{MARK}');
delete from ops_private.refused_calls where slot = '2001-02-03 04:05+00';
delete from public.tracker_erasure_markers where user_id in ('{A}', '{B}');
"""


def run(args, **more):
    return subprocess.run([str(a) for a in args], text=True, capture_output=True, **more)


def ok(args, **more):
    done = run(args, **more)
    if done.returncode:
        raise AssertionError(f"{pathlib.Path(str(args[0])).name} failed: {done.stderr[-1500:]}")
    return done.stdout


class Base(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dir = pathlib.Path(tempfile.mkdtemp(prefix="lifeos-drill-"))
        cls.addClassCleanup(shutil.rmtree, cls.dir)
        for name in ("key", "other"):
            ok(["age-keygen", "-o", cls.dir / f"{name}.txt"])
            (cls.dir / f"{name}.pub").write_text(ok(["age-keygen", "-y", cls.dir / f"{name}.txt"]))

    def script(self, name, settings, *args):
        env = {k: v for k, v in os.environ.items() if not k.startswith(("PG", "LIFEOS_"))}
        env.update({k: str(v) for k, v in settings.items()})
        done = run([sys.executable, "-I", HERE / name, *args], env=env)
        self.said = done.stdout + done.stderr
        return done.returncode

    def backup(self, **settings):
        given = {"LIFEOS_BACKUP_DB_URL": SOURCE, "LIFEOS_BACKUP_DIR": self.dir / "copies",
                 "LIFEOS_BACKUP_RECIPIENTS": self.dir / "key.pub", "LIFEOS_PG_BIN": self.dir / "bin", **settings}
        return self.script("backup.py", {k: v for k, v in given.items() if v is not None})

    def restore(self, folder, **settings):
        given = {"LIFEOS_RESTORE_DB_URL": TARGET, "LIFEOS_RESTORE_KEY": self.dir / "key.txt",
                 "LIFEOS_PG_BIN": self.dir / "bin", **settings}
        return self.script("restore.py", {k: v for k, v in given.items() if v is not None}, folder)


class Settings(Base):
    """What is refused before any program is started."""

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        # Programs that only leave a trace: a refusal must come before the first of them.
        (cls.dir / "bin").mkdir()
        for tool in ("psql", "pg_dump", "pg_restore"):
            path = cls.dir / "bin" / tool
            path.write_text(f"#!/bin/sh\necho \"$@\" >> '{cls.dir}/called'\nexit 9\n")
            path.chmod(0o755)

    def refused(self, code, needle):
        self.assertEqual(code, 3, self.said)
        self.assertIn(needle, self.said)
        for part in ("remote.example", "s3cr3t", "someone"):
            self.assertNotIn(part, self.said)
        self.assertFalse((self.dir / "called").exists(), "a program was started")
        self.assertFalse((self.dir / "copies").exists())

    def test_address_that_is_not_local_needs_the_word_live(self):
        far = "postgresql://someone:s3cr3t@remote.example:5432/postgres"
        for address in (far, far.replace("remote.example", "127.0.0.1.remote.example"),
                        "postgresql://someone:s3cr3t@127.0.0.1:3111,remote.example:5432/postgres"):
            for word in (None, "", "yes", "LIVE "):
                with self.subTest(word=word):
                    self.refused(self.backup(LIFEOS_BACKUP_DB_URL=address, LIFEOS_BACKUP_TARGET=word), "not local")
                    self.refused(self.restore(self.dir, LIFEOS_RESTORE_DB_URL=address, LIFEOS_RESTORE_TARGET=word),
                                 "not local")
        # The word given for a copy does not open the way for a restore.
        self.refused(self.restore(self.dir, LIFEOS_RESTORE_DB_URL=far, LIFEOS_BACKUP_TARGET="live"), "not local")

    def test_address_with_extra_parts_is_refused(self):
        for tail in ("?host=remote.example", "?sslmode=disable", "#x"):
            self.refused(self.backup(LIFEOS_BACKUP_DB_URL=SOURCE + tail), "address")
        self.refused(self.backup(LIFEOS_BACKUP_DB_URL=None), "LIFEOS_BACKUP_DB_URL")

    def test_live_needs_a_certificate_and_a_session_port(self):
        far = "postgresql://someone:s3cr3t@remote.example:%d/postgres"
        self.refused(self.backup(LIFEOS_BACKUP_DB_URL=far % 5432, LIFEOS_BACKUP_TARGET="live"), "LIFEOS_BACKUP_CA")
        self.refused(self.backup(LIFEOS_BACKUP_DB_URL=far % 6543, LIFEOS_BACKUP_TARGET="live",
                                 LIFEOS_BACKUP_CA=self.dir / "key.pub"), "6543")

    def test_a_secret_key_is_not_taken_as_the_public_one(self):
        self.refused(self.backup(LIFEOS_BACKUP_RECIPIENTS=self.dir / "key.txt"), "public key")
        self.assertNotIn("AGE-SECRET", self.said)

    def test_copies_are_not_put_into_a_repository(self):
        self.refused(self.backup(LIFEOS_BACKUP_DIR=ROOT / "build/copies"), "repository")

    def test_days_must_be_a_whole_number(self):
        for days in ("0", "-1", "x", "1.5"):
            self.refused(self.backup(LIFEOS_BACKUP_KEEP_DAYS=days), "LIFEOS_BACKUP_KEEP_DAYS")

    def test_one_copy_at_a_time(self):
        folder = self.dir / "busy"
        folder.mkdir(mode=0o700)
        with open(folder / ".lock", "w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            self.assertEqual(self.backup(LIFEOS_BACKUP_DIR=folder), 1)
        self.assertIn("another copy", self.said)
        self.assertFalse((self.dir / "called").exists())


class RoundTrip(Base):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        image = ok(["docker", "inspect", "-f", "{{.Config.Image}}", "supabase_db_lifeos-local"]).strip()
        (cls.dir / "bin").mkdir()
        (cls.dir / "tmp").mkdir()
        cls.addClassCleanup(os.environ.pop, "TMPDIR", None)
        os.environ["TMPDIR"] = str(cls.dir / "tmp")
        names = "PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE PGSSLMODE PGCONNECT_TIMEOUT PGAPPNAME PGPASSFILE".split()
        for tool in ("psql", "pg_dump", "pg_restore"):
            path = cls.dir / "bin" / tool
            path.write_text("#!/bin/sh\nexec docker run --rm -i --network host "
                            f"-v '{cls.dir}/tmp:{cls.dir}/tmp:ro' {' '.join('-e ' + n for n in names)} "
                            f"--entrypoint {tool} '{image}' \"$@\"\n")
            path.chmod(0o755)
        work = cls.dir / "project"
        (work / "supabase").mkdir(parents=True)
        (work / "supabase/config.toml").write_text(
            f'project_id = "{PROJECT}"\n[db]\nport = 3130\nshadow_port = 3131\nmajor_version = 17\n')
        with socket.socket() as probe:
            if probe.connect_ex(("127.0.0.1", 3130)) == 0:
                raise AssertionError("port 3130 is in use")
        cls.addClassCleanup(run, ["supabase", "stop", "--no-backup", "--workdir", work])
        ok(["supabase", "db", "start", "--workdir", work])
        # A real job, but every second: were the jobs not at rest, every run would show it, at any minute.
        forget = "select cron.unschedule(jobid) from cron.job where jobname = 'drill-every-second';"
        cls.sql(SOURCE, forget + "select cron.schedule('drill-every-second', '1 seconds', 'select ops_private.check_alarms()');")
        cls.addClassCleanup(cls.sql, SOURCE, forget)
        cls.rest_jobs()
        cls.addClassCleanup(cls.sql, SOURCE, CLEAN)
        cls.sql(SOURCE, CLEAN + ROWS)

    @classmethod
    def sql(cls, address, text):
        env = {k: v for k, v in os.environ.items() if not k.startswith("PG")}
        return ok(["psql", "-X", "-q", "-At", "-v", "ON_ERROR_STOP=1", address], input=text, env=env).strip()

    @classmethod
    def rest_jobs(cls):
        """No job may change the source between the copy and the comparison, whatever the clock says."""
        def switch(jobs, on):
            cls.sql(SOURCE, "".join(f"select cron.alter_job({job}, active := {on});" for job in jobs))
        jobs = cls.sql(SOURCE, "select jobid from cron.job where active order by jobid;").split()
        cls.addClassCleanup(switch, jobs, "true")
        switch(jobs, "false")
        # The scheduler reads the list again within a second or so; a run that has begun may still finish.
        for _ in range(60):
            time.sleep(1)
            if cls.sql(SOURCE, """select count(*) from cron.job_run_details
                where status in ('starting', 'running', 'sending', 'connecting')
                   or coalesce(end_time, start_time) > clock_timestamp() - interval '2 seconds';""") == "0":
                return
        raise AssertionError("a scheduled job of the local stack does not end")

    def schema(self, port):
        env = {"PATH": os.environ["PATH"], "PGHOST": "127.0.0.1", "PGPORT": port, "PGUSER": "postgres",
               "PGPASSWORD": "postgres", "PGDATABASE": "postgres"}
        text = ok([self.dir / "bin/pg_dump", "--schema-only", *(f"--schema={s}" for s in APP)], env=env)
        # The \restrict word is random; the platform's own default rights are the project's, not ours.
        # PostgreSQL writes some conditions with other brackets, and 'x'::text as 'x'::text AS text, once they were
        # read back. Both are left out here.
        return [re.sub(r"(::(\w+)) AS \2\b", r"\1", re.sub(r"[()]", "", l)) for l in text.splitlines() if not re.match(r"\\(un)?restrict |ALTER DEFAULT .* supabase_admin ", l)]

    def content(self, address):
        out = {}
        for table in ("auth.users", "auth.identities", "auth.sessions", "auth.refresh_tokens", "public.user_profiles",
                      "public.trackers", "public.tracker_entries", "ai_gateway_private.used_trials",
                      "ai_gateway_private.trial_key_secret", "mcp_private.tokens", "mcp_private.access_log",
                      "ops_private.refused_calls", "ops_private.accepted_rights", "supabase_migrations.schema_migrations"):
            out[table] = self.sql(address, f"set timezone = 'UTC'; select t from {table} t order by t::text;")
        return out

    def copies(self):
        return sorted(p for p in (self.dir / "copies").iterdir() if not p.name.startswith("."))

    def target_is_untouched(self):
        self.assertEqual(self.sql(TARGET, "select count(*) from auth.users;"), "0")
        self.assertEqual(self.sql(TARGET, "select count(*) from pg_class where relnamespace = 'public'::regnamespace;"), "0")
        self.assertEqual(self.sql(TARGET, "select count(*) from pg_namespace where nspname = 'ops_private';"), "0")

    def changed_copy(self, name, change):
        folder = self.dir / name / self.copy.name
        shutil.copytree(self.copy, folder)
        change(folder)
        return folder

    def test_there_and_back(self):
        rows = self.content(SOURCE)
        self.assertIn("(mcp,", rows["ops_private.refused_calls"])

        # -- the copy
        folder = self.dir / "copies"
        folder.mkdir(mode=0o700)
        for name in ("lifeos-20010101T000000Z", "lifeos-20010101T000000Z-mine", "lifeos-20019999T999999Z", "other"):
            (folder / name).mkdir()
            (folder / name / "x.age").write_text("x")
        (folder / "lifeos-20010102T000000Z.unfinished").mkdir()  # left by a run that was cut off
        self.assertEqual(self.backup(LIFEOS_BACKUP_KEEP_DAYS="30"), 0, self.said)
        self.assertNotIn("127.0.0.1", self.said)
        self.assertRegex(self.said.splitlines()[-1], "^Copy made")
        names = [p.name for p in self.copies()]
        self.assertNotIn("lifeos-20010101T000000Z", names, "older than the setting")
        self.assertNotIn("lifeos-20010102T000000Z.unfinished", names)
        self.assertEqual([n for n in names if n in ("lifeos-20010101T000000Z-mine", "lifeos-20019999T999999Z", "other")],
                         ["lifeos-20010101T000000Z-mine", "lifeos-20019999T999999Z", "other"])
        type(self).copy = next(p for p in self.copies() if re.fullmatch(r"lifeos-20[2-9]\d{5}T\d{6}Z", p.name))
        self.assertEqual(self.copy.stat().st_mode & 0o777, 0o700)
        for path in self.copy.iterdir():
            self.assertEqual(path.stat().st_mode & 0o777, 0o600)
            body = path.read_bytes()
            self.assertTrue(body.startswith(b"age-encryption.org/v1"), path.name)
            self.assertNotIn(MARK.encode(), body)
        self.assertEqual(list((self.dir / "tmp").iterdir()), [], "something was left in the temporary folder")

        # -- restores that must fail and leave the empty project as it was
        with self.subTest("an extension is missing"):
            self.assertEqual(self.restore(self.copy), 1)
            self.assertIn("pg_cron", self.said)
            self.target_is_untouched()
        self.sql(TARGET, "create extension pg_cron;")
        with self.subTest("wrong key"):
            self.assertEqual(self.restore(self.copy, LIFEOS_RESTORE_KEY=self.dir / "other.txt"), 1)
            self.assertIn("key", self.said)
            self.target_is_untouched()
        for file in ("app.dump.age", "auth.dump.age", "auth-rules.dump.age", "manifest.age"):
            def flip(folder):
                body = bytearray((folder / file).read_bytes())
                body[len(body) * 2 // 3] ^= 1
                (folder / file).write_bytes(body)

            def cut(folder):
                body = (folder / file).read_bytes()
                (folder / file).write_bytes(body[:-100])
            for kind, change in (("changed", flip), ("cut", cut), ("gone", lambda f: (f / file).unlink())):
                with self.subTest(f"{file} {kind}"):
                    self.assertEqual(self.restore(self.changed_copy(f"{file}-{kind}", change)), 1)
                    self.assertRegex(self.said, "broken|missing|key")
                    self.target_is_untouched()

        def other_facts(change):
            def rewrite(folder):
                path = folder / "manifest.age"
                manifest = json.loads(ok(["age", "-d", "-i", self.dir / "key.txt", path]))
                before = len(manifest["facts"])
                change(manifest["facts"])
                self.assertTrue(before)
                ok(["age", "-R", self.dir / "key.pub", "-o", path], input=json.dumps(manifest))
            return rewrite

        def one_row_more(facts):
            next(f for f in facts if f[:2] == ["count", "public.trackers"])[2] = "3"

        def one_right_less(facts):
            facts.remove(next(f for f in facts if f[0] == "right" and "public.trackers" in f[1] and "authenticated" in f[1]))
        for name, change, needle in (("a row is missing", one_row_more, "public.trackers"),
                                     ("a right is too much", one_right_less, "authenticated")):
            with self.subTest(name):
                self.assertEqual(self.restore(self.changed_copy(name.replace(" ", "-"), other_facts(change))), 1)
                self.assertIn(needle, self.said)
                self.assertNotIn(MARK, self.said)
                self.target_is_untouched()

        # -- the way back
        self.assertEqual(self.restore(self.copy), 0, self.said)
        self.assertIn("ops-alarm-check", self.said, "jobs that have to be made again are named")
        self.assertNotIn(MARK, self.said)
        self.maxDiff = 3000
        self.assertEqual(self.content(SOURCE), rows, "something changed the source while the drill ran")
        self.assertEqual(self.content(TARGET), rows)
        apart = [l for l in difflib.unified_diff(self.schema("3111"), self.schema("3130"), lineterm="", n=0)]
        self.assertEqual("\n".join(apart), "")
        rules = "select tgname from pg_trigger where not tgisinternal and tgrelid = 'auth.users'::regclass order by 1;"
        self.assertEqual(self.sql(TARGET, rules), self.sql(SOURCE, rules))
        # The next row gets a new number, not a used one.
        self.sql(TARGET, f"insert into mcp_private.access_log (token_id, tool, outcome) values ('{TOKEN}', 'next', 'ok');")
        with self.subTest("the database is no longer empty"):
            self.assertEqual(self.restore(self.copy), 1)
            self.assertIn("not empty", self.said)

    def test_copy_that_cannot_be_whole_is_not_kept(self):
        folder = self.dir / "none"
        self.addCleanup(self.sql, SOURCE, "drop schema if exists drill_unknown cascade;")
        self.sql(SOURCE, "create schema drill_unknown; create table drill_unknown.t (a int);")
        self.assertEqual(self.backup(LIFEOS_BACKUP_DIR=folder), 1)
        self.assertIn("drill_unknown", self.said)
        self.sql(SOURCE, "drop schema drill_unknown cascade;")
        self.assertEqual(self.backup(LIFEOS_BACKUP_DIR=folder, LIFEOS_BACKUP_DB_URL=SOURCE.replace(":postgres@", ":wr0ng@")), 1)
        self.assertIn("password", self.said)
        self.assertNotIn("wr0ng", self.said)
        self.assertNotIn("127.0.0.1", self.said)
        self.assertEqual([p.name for p in folder.iterdir() if p.name != ".lock"], [])

    def test_the_time_is_written_only_when_asked(self):
        read = "select coalesce(finished_at::text, 'null') from ops_private.backup_state;"
        before = self.sql(SOURCE, read)
        self.addCleanup(self.sql, SOURCE, "update ops_private.backup_state set finished_at = "
                        + ("null;" if before == "null" else f"'{before}';"))
        self.assertEqual(self.backup(LIFEOS_BACKUP_DIR=self.dir / "told"), 0, self.said)
        self.assertRegex(self.said.splitlines()[-1], "^Copy made")
        self.assertEqual(self.sql(SOURCE, read), before)
        time.sleep(1)
        self.assertEqual(self.backup(LIFEOS_BACKUP_DIR=self.dir / "told", LIFEOS_BACKUP_REPORT="yes"), 0, self.said)
        self.assertNotEqual(self.sql(SOURCE, read), before)

    def whole_copies(self, folder):
        return [p for p in folder.iterdir() if re.fullmatch(r"lifeos-20[2-9]\d{5}T\d{6}Z", p.name)
                and len(list(p.iterdir())) == 4]

    def test_a_whole_copy_stays_when_only_the_report_fails(self):
        folder = self.dir / "unreported"
        name = "alter function ops_private.%s(timestamptz) rename to %s;"
        self.addCleanup(self.sql, SOURCE, name % ("backup_done_away", "backup_done"))
        self.sql(SOURCE, name % ("backup_done", "backup_done_away"))
        self.assertEqual(self.backup(LIFEOS_BACKUP_DIR=folder, LIFEOS_BACKUP_REPORT="yes"), 2, self.said)
        self.assertIn("The copy is whole, but it could not be reported", self.said)
        self.assertIn("Copy made", self.said)
        self.assertEqual(len(self.whole_copies(folder)), 1)

    def test_a_whole_copy_stays_when_only_an_old_one_cannot_be_removed(self):
        folder = self.dir / "stuck"
        (folder / "lifeos-20010101T000000Z").mkdir(parents=True)
        # backup.py as it is, but the removal of a folder fails as it would on a broken disk.
        code = ("import runpy, shutil, sys\ndef rmtree(*a, **k): raise OSError(5, 'Input/output error')\n"
                "shutil.rmtree = rmtree\nsys.argv = sys.argv[1:]\nrunpy.run_path(sys.argv[0], run_name='__main__')")
        env = {"PATH": os.environ["PATH"], "TMPDIR": os.environ["TMPDIR"], "LIFEOS_BACKUP_DB_URL": SOURCE,
               "LIFEOS_BACKUP_DIR": str(folder), "LIFEOS_BACKUP_RECIPIENTS": str(self.dir / "key.pub"),
               "LIFEOS_PG_BIN": str(self.dir / "bin"), "LIFEOS_BACKUP_KEEP_DAYS": "30"}
        done = run([sys.executable, "-I", "-c", code, HERE / "backup.py"], env=env)
        self.assertEqual(done.returncode, 2, done.stdout + done.stderr)
        self.assertIn("The copy is whole, but old copies could not be removed", done.stderr)
        self.assertRegex(done.stdout.splitlines()[-1], "^Copy made")
        self.assertEqual(len(self.whole_copies(folder)), 1)


def stop(*_):
    raise KeyboardInterrupt


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, stop)
    try:
        unittest.main(verbosity=2)
    finally:
        # After Ctrl-C or a stop unittest leaves these out: the rows, the jobs, the second project, the folder.
        for case in (RoundTrip, Settings):
            case.doClassCleanups()
