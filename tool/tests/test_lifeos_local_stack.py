#!/usr/bin/env python3
"""L2-106 — yerel stack betiklerinin sözleşmesi (sahte docker/supabase/psql/python3; kapsayıcı ve ağ yok).

tool/tests/test_local_gate_patterns.sh içinden koşar. Kullanım: python3 -I tool/tests/test_lifeos_local_stack.py
"""
import importlib.util
import json
import os
import pathlib
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import time
import unittest

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "supabase/local/lifeos-local-stack.sh"
COMMANDS = ("up", "migrations", "test", "functions", "sessions", "prove", "status", "down")


def load(name, folder="local"):
    spec = importlib.util.spec_from_file_location(name, ROOT / f"supabase/{folder}/{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


proof, probe, replay = load("migration_proof"), load("functions_probe"), load("replay")
ops = load("end_sessions", "ops")
refusals = load("mcp_refusals")

FAKES = {
    # FAKE_DB: yes = LifeOS veritabanı ayakta · no = değil · once = yalnız ilk soruda ayakta
    "docker": """
case "$1 $2" in
  "port supabase_db"*) echo "0.0.0.0:${FAKE_PORT:-3111}" ;;
  "port supabase_kong"*) echo "0.0.0.0:${FAKE_API_PORT:-3110}" ;;
  "context inspect") echo "${FAKE_CONTEXT_HOST:-unix:///fake.sock}" ;;
  "ps --format")
    echo supabase_db_someone-else
    case "${FAKE_DB:-yes}" in
      yes) echo supabase_db_lifeos-local; [ -n "${FAKE_NO_API:-}" ] || echo supabase_kong_lifeos-local ;;
      once) [ -e "$FAKE/asked" ] || echo supabase_db_lifeos-local; : > "$FAKE/asked" ;;
    esac ;;
  "exec "*) echo "\\\\restrict $RANDOM$RANDOM"; echo "CREATE TABLE a;" ;;
esac""",
    "supabase": """
env | grep -E '^(SUPABASE_|PG|DOCKER_)' | sort | sed 's/^/ENV /' >> "$FAKE/log"
case "$1 $2" in
  "status -o")
    for _ in $(seq 100); do grep -q ENVFILE "$FAKE/log" && break; sleep 0.1; done
    printf '{"API_URL":"%s","ANON_KEY":"a","SERVICE_ROLE_KEY":"s"}' "${FAKE_API:-http://127.0.0.1:3110}" ;;
  "functions serve") [ "$3" = --env-file ] && [ -f "$4" ] && echo "ENVFILE [$(cat "$4")]" >> "$FAKE/log"; exec sleep 30 ;;
esac""",
    "psql": "",
}
# `prove` için: işlev denemesi yerine sayaçlı bir yanıt yazar; migration kanıtı sabittir.
FAKE_PYTHON = """
case "$2" in
  *functions_probe.py)
    cat > /dev/null
    echo x >> "$FAKE/rounds"
    if [ -n "${FAKE_DRIFT:-}" ]; then wc -l < "$FAKE/rounds" > "$3"; else echo same > "$3"; fi ;;
  *) echo "migration kanıtı" ;;
esac"""


class ExternalAccessCases(unittest.TestCase):
    def test_only_cases_that_ran_count(self):
        for output, ran in (
                ("ok | 1 passed (45 steps) | 0 failed (3s)\n", True),
                ("ok | 2 passed | 0 failed (3s)\n", True),
                ("ok | 0 passed | 0 failed | 1 ignored (2ms)\n", False),
                ("ok | 1 passed (44 steps) | 0 failed | 0 ignored (1 step) (3s)\n", False),
                ("ok | 0 passed | 0 failed (0ms)\n", False),
                ("FAILED | 1 passed | 1 failed (3s)\n", False),
                ("", False)):
            with self.subTest(output):
                self.assertEqual(refusals.all_ran(output), ran)


class Stack(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dir = pathlib.Path(self.tmp.name)
        for name, body in FAKES.items():
            self.fake(name, body)

    def fake(self, name, body):
        path = self.dir / name
        path.write_text(f'#!/usr/bin/env bash\necho "{name} $*" >> "$FAKE/log"\n{body}\nexit 0\n', encoding="utf-8")
        path.chmod(0o755)

    def run_stack(self, command, script=SCRIPT, **env):
        (self.dir / "log").write_text("")
        clean = {k: v for k, v in os.environ.items() if not k.startswith(("SUPABASE_", "PG", "DOCKER_", "LIFEOS_"))}
        done = subprocess.run(["bash", str(script), command], capture_output=True, text=True, timeout=60,
                              env={**clean, "PATH": f"{self.dir}:{os.environ['PATH']}", "FAKE": str(self.dir),
                                   "TMPDIR": str(self.dir), **env})
        self.log = (self.dir / "log").read_text(encoding="utf-8")
        return done

    def calls(self, tool):
        return [l[len(tool) + 1:] for l in self.log.splitlines() if l.startswith(tool + " ")]

    def test_every_command_refuses_a_remote_database_before_any_tool(self):
        for command in COMMANDS:
            for url in ("postgresql://postgres@db.example.com:5432/postgres",
                        "postgresql://u@evil.example/?x=@127.0.0.1:1",
                        "postgresql://postgres@127.0.0.1:3111/postgres?host=db.example.com"):
                with self.subTest(command=command, url=url):
                    self.assertEqual(self.run_stack(command, SUPABASE_DB_URL=url).returncode, 3)
                    self.assertEqual(self.log, "")

    def test_every_command_refuses_a_remote_docker(self):
        remote = ({"DOCKER_HOST": "tcp://10.0.0.1:2375"}, {"DOCKER_HOST": "ssh://u@example.com"},
                  {"FAKE_CONTEXT_HOST": "ssh://u@example.com"},
                  {"FAKE_CONTEXT_HOST": "tcp://127.0.0.1:2375", "LIFEOS_DOCKER_CONTEXT": "x"})
        for command in COMMANDS:
            for env in remote:
                with self.subTest(command=command, env=env):
                    self.assertEqual(self.run_stack(command, **env).returncode, 3)
                    self.assertEqual(self.calls("supabase") + self.calls("psql"), [])

    def test_foreign_settings_never_reach_the_cli(self):
        foreign = {"SUPABASE_PROJECT_ID": "someone-else", "SUPABASE_ACCESS_TOKEN": "x", "SUPABASE_WORKDIR": "/x",
                   "SUPABASE_DB_PORT": "5432", "PGHOSTADDR": "10.0.0.1", "DOCKER_CONTEXT": "other"}
        for command in ("up", "status", "down"):
            with self.subTest(command=command):
                self.run_stack(command, **foreign)
                seen = {l for l in self.log.splitlines() if l.startswith("ENV ")}
                self.assertEqual(seen, {"ENV DOCKER_HOST=unix:///fake.sock", f"ENV SUPABASE_DB_URL={probe.DB_URL}"})

    def test_up_resets_only_the_local_database_and_fails_on_an_empty_history(self):
        done = self.run_stack("up")
        self.assertEqual(self.calls("supabase"), ["start", "db reset --local"])
        self.assertEqual(done.returncode, 1)  # sahte psql hiçbir migration döndürmez
        self.assertIn("uygulanmamış: 20260101_baseline_trackers_schema.sql", done.stderr)

    def test_no_reset_when_our_database_did_not_start(self):
        self.assertEqual(self.run_stack("up", FAKE_DB="once").returncode, 2)
        self.assertEqual(self.calls("supabase"), ["start"])

    def test_a_foreign_service_on_our_port_stops_up(self):
        with socket.socket() as busy:
            busy.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)  # TIME_WAIT bind'i düşürmesin
            try:
                busy.bind(("127.0.0.1", 3110))
                busy.listen()
            except OSError:
                pass  # port zaten dolu: sonuç aynı olmalı
            self.assertEqual(self.run_stack("up", FAKE_DB="no").returncode, 6)
        self.assertEqual(self.calls("supabase"), [])

    def test_the_api_port_is_checked_while_our_database_is_up(self):
        for command in ("up", "functions", "sessions"):
            with self.subTest(command=command):
                self.assertEqual(self.run_stack(command, FAKE_API_PORT="55321").returncode, 6)
                self.assertEqual(self.calls("supabase"), [])
        with socket.socket() as busy:  # veritabanı bizim, API kapımız kapalı, 3110 başkasında
            busy.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            try:
                busy.bind(("127.0.0.1", 3110))
                busy.listen()
            except OSError:
                pass
            self.assertEqual(self.run_stack("up", FAKE_NO_API="1").returncode, 6)
        self.assertEqual(self.calls("supabase"), [])

    def copy_of_the_stack(self):
        root = self.dir / "copy"
        (root / "supabase/local").mkdir(parents=True)
        for name in ("supabase/config.toml", "supabase/local/lifeos-local-stack.sh"):
            (root / name).write_bytes((ROOT / name).read_bytes())
        return root

    def test_an_env_file_that_sets_supabase_names_stops_every_start(self):
        root, value = self.copy_of_the_stack(), "do-not-print-me"
        script = root / "supabase/local/lifeos-local-stack.sh"
        for place in (".env", ".env.local", "supabase/.env", "supabase/.env.development", "supabase/functions/.env"):
            for line in (f"SUPABASE_PROJECT_ID={value}", f"  export SUPABASE_URL = {value}", f"SUPABASE_X: {value}",
                         f"A=1\r\nSUPABASE_URL={value}\r\n"):
                (root / place).parent.mkdir(exist_ok=True)
                (root / place).write_text(line, encoding="utf-8", newline="")
                with self.subTest(place=place, line=line):
                    done = self.run_stack("up", script=script)
                    self.assertEqual(done.returncode, 7)
                    self.assertIn(place, done.stderr)
                    self.assertNotIn(value, done.stdout + done.stderr)
                    self.assertEqual(self.log, "")
                (root / place).unlink()
        (root / ".env").write_text(f"SUPABASE_URL={value}")
        for command in COMMANDS:
            with self.subTest(command=command):
                # `down` hedefini --project-id ile verir; durdurma engellenmez.
                self.assertEqual(self.run_stack(command, script=script).returncode, 0 if command == "down" else 7)

    def test_env_files_without_supabase_names_and_the_example_do_not_stop_it(self):
        root = self.copy_of_the_stack()
        (root / ".env.example").write_text("SUPABASE_URL=x")
        (root / "supabase/.env.example").write_text("SUPABASE_URL=x")
        (root / ".env").write_text("# SUPABASE_URL=x\nOTHER=SUPABASE_URL=x\nMY_SUPABASE_URL=x\n")
        self.assertEqual(self.run_stack("status", script=root / "supabase/local/lifeos-local-stack.sh").returncode, 0)

    def test_commands_that_need_our_database_do_not_run_without_it(self):
        for command in ("migrations", "test", "functions", "sessions"):
            with self.subTest(command=command):
                self.assertEqual(self.run_stack(command, FAKE_DB="no").returncode, 2)
                self.assertEqual(self.calls("supabase") + self.calls("psql"), [])

    def test_a_database_of_ours_on_another_port_is_refused(self):
        for command in ("up", "migrations", "test", "functions", "sessions"):
            with self.subTest(command=command):
                self.assertEqual(self.run_stack(command, FAKE_PORT="5432").returncode, 6)
                self.assertEqual(self.calls("psql"), [])
                self.assertNotIn("db reset --local", self.calls("supabase"))

    def test_down_stops_only_our_project_and_keeps_its_volume(self):
        self.assertEqual(self.run_stack("down").returncode, 0)
        self.assertEqual(self.calls("supabase"), ["stop --project-id lifeos-local"])

    def test_functions_gives_no_provider_key_and_refuses_a_foreign_api(self):
        done = self.run_stack("functions", FAKE_API="https://abc.example.com", ANTHROPIC_API_KEY="x")
        self.assertEqual(done.returncode, 3, done.stderr)
        # Only made-up values (L2-110), and never the key of the calling shell.
        given = self.log.split("ENVFILE [")[1].split("]")[0].split("\n")
        self.assertEqual(len(given), 8)
        self.assertEqual({line.split("=", 1)[1] for line in given}, {"synthetic"})
        self.assertNotIn("ANTHROPIC_API_KEY", self.log)
        self.assertIn("rm -f supabase_edge_runtime_lifeos-local", self.calls("docker"))
        self.assertEqual([c for c in self.calls("docker") if c.split()[0] in ("stop", "volume", "system", "rm")],
                         ["rm -f supabase_edge_runtime_lifeos-local"])

    def test_sessions_refuses_a_foreign_api(self):
        done = self.run_stack("sessions", FAKE_API="https://abc.example.com")
        self.assertEqual(done.returncode, 2, done.stderr)  # no signing secret in that answer either
        self.assertEqual(self.calls("psql"), [])

    def test_prove_runs_two_rounds_and_fails_when_they_differ(self):
        self.fake("python3", FAKE_PYTHON)
        done = self.run_stack("prove")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(self.calls("supabase").count("db reset --local"), 2)
        self.assertIn("iki tur aynı", done.stdout)
        (self.dir / "rounds").unlink()
        done = self.run_stack("prove", FAKE_DRIFT="1")
        self.assertEqual(done.returncode, 1)
        self.assertIn("ikinci tur birinciden farklı", done.stderr)


class MigrationProof(unittest.TestCase):
    FILES = ["1_a.sql", "2_b.sql", "3_c.sql"]
    APPLIED = [("1", "a"), ("2", "b"), ("3", "c")]

    def problems(self, files=None, applied=None, drafts=("DRAFT_share.sql.pending",)):
        return proof.compare(files or self.FILES, self.APPLIED if applied is None else applied, list(drafts))

    def test_same_list_passes(self):
        self.assertEqual(self.problems(), [])

    def test_each_difference_is_named(self):
        cases = {
            "uygulanmamış: 3_c.sql": dict(applied=self.APPLIED[:2]),
            # sayı aynı, liste farklı
            "dosyası olmayan uygulanmış migration: 4_d": dict(applied=[*self.APPLIED[:2], ("4", "d")]),
            "TASLAK uygulanmış: DRAFT_share.sql.pending (sürüm 9, ad share)": dict(applied=[*self.APPLIED, ("9", "share")]),
            "uygulama sırası farklı; ilk fark 2. sırada: beklenen 2_b, uygulanan 3_c":
                dict(applied=[("1", "a"), ("3", "c"), ("2", "b")]),
            "CLI bu adı uygulamaz (<sürüm>_<ad>.sql değil): DRAFT_x.sql": dict(files=[*self.FILES, "DRAFT_x.sql"]),
            "aynı sürüm iki dosyada: 3_d.sql": dict(files=[*self.FILES, "3_d.sql"]),
        }
        for message, change in cases.items():
            with self.subTest(message):
                self.assertIn(message, self.problems(**change))

    def test_a_renamed_draft_is_named_even_when_its_file_is_active(self):
        found = self.problems(files=[*self.FILES, "9_share.sql"], applied=[*self.APPLIED, ("9", "share")])
        self.assertEqual(found, ["TASLAK uygulanmış: DRAFT_share.sql.pending (sürüm 9, ad share)"])

    def test_draft_objects_are_looked_up_in_the_database(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = pathlib.Path(tmp)
            (folder / "1_a.sql").write_text("create table public.kept (id int);")
            (folder / "DRAFT_s.sql.pending").write_text(
                "-- CREATE TABLE public.comment_only\nCREATE TABLE IF NOT EXISTS public.kept (id int);\n"
                "CREATE OR REPLACE FUNCTION public.only_draft() returns int;")
            fake = folder / "psql"
            fake.write_text('#!/usr/bin/env bash\ncase "$*" in *schema_migrations*) echo "1|a" ;;\n'
                            "*public.kept*|*comment_only*) exit 9 ;;\n*only_draft*) echo \"$FOUND\" ;; esac\n")
            fake.chmod(0o755)
            for found, code in (("function public.only_draft", 1), ("", 0)):
                done = subprocess.run(
                    [sys.executable, "-I", str(ROOT / "supabase/local/migration_proof.py"), probe.DB_URL, tmp],
                    env={**os.environ, "PATH": f"{tmp}:{os.environ['PATH']}", "FOUND": found},
                    capture_output=True, text=True)
                self.assertEqual(done.returncode, code, done.stderr)
                self.assertEqual("DRAFT_s.sql.pending → function public.only_draft" in done.stderr, bool(found))

    def test_remote_address_is_refused(self):
        for url in ("postgresql://postgres@db.example.com/postgres", f"{probe.DB_URL}?host=db.example.com"):
            self.assertEqual(proof.main(["x", url]), 3)

    def test_repository_drafts_define_objects_the_proof_can_see(self):
        folder = ROOT / "supabase/migrations"
        read = lambda p: proof.created_objects(p.read_text(encoding="utf-8"))
        active = {o for p in folder.glob("*.sql") for o in read(p)}
        for draft in folder.glob("*.pending"):
            self.assertTrue(read(draft) - active, draft.name)


@unittest.skipUnless(replay.server_tools(), "initdb/pg_ctl yok")
class HostedDefaultRights(unittest.TestCase):
    """Sunucu varsayılanı: postgres'in açtığı fonksiyonu anon ve authenticated çağırabilir."""

    def check(self, migration):
        with replay.Replay(replay.server_tools()) as db:
            db.sql("create function public.%s returns int language sql as 'select 1'; %s" % migration)
            try:
                db.file(ROOT / "supabase/tests/function_execute_contract.sql")
            except replay.Failed as error:
                return str(error)
        return ""

    def test_revoke_from_public_alone_is_not_enough(self):
        found = self.check(("left_open()", "revoke all on function public.left_open() from public"))
        self.assertIn("anon -> public.left_open(); authenticated -> public.left_open()", found)

    def test_revoke_by_name_closes_it(self):
        found = self.check(("closed()", "revoke all on function public.closed() from public, anon, authenticated"))
        self.assertNotIn("closed", found)
        self.assertIn("listed function right(s) missing", found)  # liste iki yönlü


@unittest.skipUnless(replay.server_tools(), "initdb/pg_ctl yok")
class ReplayStopped(unittest.TestCase):
    def test_sigterm_stops_the_server_and_removes_the_folder(self):
        # /tmp: the socket path must stay short.
        work = pathlib.Path(tempfile.mkdtemp(prefix="l2-106-", dir="/tmp"))
        self.addCleanup(shutil.rmtree, work, ignore_errors=True)
        (work / "sql").mkdir()
        started = work / "started"
        (work / "sql/20260101_slow.sql").write_text(
            f"\\! touch {started}\nselect pg_sleep(60);\n", encoding="utf-8")
        run = subprocess.Popen(
            [sys.executable, "-I", str(ROOT / "supabase/local/replay.py"), str(work / "sql")],
            env={**os.environ, "TMPDIR": str(work)}, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.addCleanup(run.kill)
        for _ in range(600):
            if started.exists() or run.poll() is not None:
                break
            time.sleep(0.1)
        self.assertTrue(started.exists(), "the slow migration never started")
        folder = next(work.glob("lifeos-replay-*"))
        server = int((folder / "pg/postmaster.pid").read_text().split()[0])
        self.addCleanup(self.kill, server)
        run.send_signal(signal.SIGTERM)
        self.assertEqual(run.wait(timeout=60), 143)
        self.assertEqual(list(work.glob("lifeos-replay-*")), [])
        with self.assertRaises(ProcessLookupError):
            os.kill(server, 0)

    @staticmethod
    def kill(pid):
        try:
            os.kill(pid, signal.SIGQUIT)
        except ProcessLookupError:
            pass


class EndSessions(unittest.TestCase):
    """supabase/ops/end_sessions.py: what it runs, and where it never runs."""

    ACCOUNT = "00000000-0000-4000-8000-000000000001"
    REF = "abcdefghijklmnopqrst"

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dir = pathlib.Path(self.tmp.name)
        for tool in ("psql", "supabase", "curl"):
            path = self.dir / tool
            path.write_text(f'#!/bin/bash\nenv | grep ^PG >> "{self.dir}/log"\necho "{tool} $*" >> "{self.dir}/log"\n'
                            "cat > /dev/null\n", encoding="utf-8")
            path.chmod(0o755)

    def run_ops(self, *argv):
        (self.dir / "log").write_text("")
        done = subprocess.run([sys.executable, "-I", str(ROOT / "supabase/ops/end_sessions.py"), *argv],
                              env={"PATH": f"{self.dir}:/usr/bin:/bin", "PGHOST": "db.example.com", "PGSERVICE": "live",
                                   "SUPABASE_DB_URL": "postgresql://db.example.com/postgres"},
                              capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=60)
        self.log = (self.dir / "log").read_text(encoding="utf-8")
        return done

    def test_without_a_valid_target_or_scope_nothing_runs(self):
        for argv in (("end", "--all"), ("guard-on",), ("end", "--target", "local"), ("count", "--target", "local"),
                     ("end", "--all", "--target", ""), ("end", "--all", "--target", "production"),
                     ("end", "--all", "--target", "postgresql://db.example.com/postgres"),
                     ("end", "--all", "--account", self.ACCOUNT, "--target", "local"),
                     ("end", "--account", "' or true --", "--target", "local"),
                     ("guard-on", "--account", self.ACCOUNT, "--target", "local")):
            with self.subTest(argv=argv):
                done = self.run_ops(*argv)
                self.assertEqual((done.returncode, done.stdout, self.log), (2, "", ""))

    def test_a_hosted_project_only_gets_its_sql_printed(self):
        for step in ops.STEPS:
            scope = ("--all",) if step in ("count", "end") else ()
            with self.subTest(step=step):
                done = self.run_ops(step, *scope, "--target", self.REF)
                self.assertEqual((done.returncode, self.log), (0, ""), done.stderr)
                self.assertIn(self.REF, done.stdout.splitlines()[0])
                self.assertTrue(done.stdout.endswith(ops.sql_for(step, everyone=bool(scope))))

    def test_local_goes_to_the_fixed_address_whatever_the_shell_says(self):
        self.assertEqual(self.run_ops("end", "--account", self.ACCOUNT, "--target", "local").returncode, 0)
        self.assertEqual(self.log.splitlines(), [f"psql -X {probe.DB_URL} -v ON_ERROR_STOP=1 -q -A -t -1"])

    def test_counting_never_deletes(self):
        self.assertTrue(ops.sql_for("count", everyone=True).endswith("(null, true, false, false) as result;\n"))
        self.assertTrue(ops.sql_for("end", account=self.ACCOUNT)
                        .endswith(f"('{self.ACCOUNT}'::uuid, false, false, true) as result;\n"))


@unittest.skipUnless(replay.server_tools(), "initdb/pg_ctl yok")
class EndSessionsSql(unittest.TestCase):
    """The SQL of end_sessions.py on an own small PostgreSQL. Real tokens: `lifeos-local-stack.sh sessions`."""

    A, B, GUEST = (f"00000000-0000-4000-8000-00000000000{n}" for n in (1, 2, 3))
    OLD = "00000000-0000-4000-8000-0000000000a1"  # a session of A
    # The parts of the Auth and assistant tables the script touches, with their column types.
    TABLES = """
      create role authenticator nologin noinherit;
      alter table auth.users add confirmation_token varchar(255), add recovery_token varchar(255) default '',
        add email_change_token_current varchar(255) default '', add email_change_token_new varchar(255),
        add phone_change_token text default '', add reauthentication_token varchar(255) default '';
      create table auth.refresh_tokens (id bigserial primary key, user_id varchar(255),
        session_id uuid references auth.sessions(id) on delete cascade);
      create table auth.one_time_tokens (id uuid primary key default gen_random_uuid(),
        user_id uuid not null references auth.users(id) on delete cascade);
      create table auth.flow_state (id uuid primary key default gen_random_uuid(), user_id uuid);
      create schema mcp_private;
      create table mcp_private.tokens (token_id text primary key, user_id uuid not null,
        expires_at timestamptz not null, revoked_at timestamptz);
      create table mcp_private.snapshots (token_id text primary key references mcp_private.tokens);"""

    CODES = ("confirmation_token", "recovery_token", "email_change_token_current", "email_change_token_new",
             "phone_change_token", "reauthentication_token")

    def setUp(self):
        self.db = replay.Replay(replay.server_tools())
        self.db.__enter__()
        self.addCleanup(self.db.__exit__)
        self.db.sql(self.TABLES)
        for n, (who, guest) in enumerate(((self.A, "false"), (self.B, "false"), (self.GUEST, "true"))):
            session = f"00000000-0000-4000-8000-0000000000a{n + 1}"
            self.db.sql(f"""insert into auth.users(id, is_anonymous) values ('{who}', {guest});
              insert into auth.sessions(id, user_id) values ('{session}', '{who}'), (gen_random_uuid(), '{who}');
              insert into auth.refresh_tokens(user_id, session_id) values ('{who}', '{session}'), ('{who}', null);
              insert into auth.one_time_tokens(user_id) values ('{who}');
              update auth.users set {" = 'open', ".join(self.CODES)} = 'open' where id = '{who}';
              insert into auth.flow_state(user_id) values ('{who}');
              insert into mcp_private.tokens values ('t{n}', '{who}', now() + interval '1 day', null);
              insert into mcp_private.snapshots values ('t{n}')""")
        self.db.sql("insert into auth.flow_state(user_id) values (null)")

    def step(self, name, **scope):
        return self.db.sql(ops.sql_for(name, **scope)).splitlines()[-1]

    def left(self, who):
        return self.db.sql(f"""select
          (select count(*) from auth.sessions where user_id = '{who}') || ' ' ||
          (select count(*) from auth.refresh_tokens where user_id = '{who}') || ' ' ||
          (select count(*) from auth.one_time_tokens where user_id = '{who}') || ' ' ||
          (select count(*) from auth.users where id = '{who}' and '' <> concat({", ".join(self.CODES)})) || ' ' ||
          (select count(*) from auth.flow_state where user_id = '{who}') || ' ' ||
          (select count(*) from mcp_private.tokens where user_id = '{who}' and revoked_at is null) || ' ' ||
          (select count(*) from mcp_private.snapshots s join mcp_private.tokens t using (token_id)
            where t.user_id = '{who}')""")

    FULL, EMPTY = "2 2 1 1 1 1 1", "0 0 0 0 0 0 0"

    def test_one_account(self):
        counted = json.loads(self.step("count", account=self.A))
        self.assertEqual(self.left(self.A), self.FULL)
        ended = json.loads(self.step("end", account=self.A))
        for name in ("accounts", "sessions", "email_links", "email_codes", "open_sign_ins", "assistant_tokens"):
            self.assertEqual(counted[name], ended[name], name)
        self.assertEqual((ended["accounts"], ended["sessions"]), (1, 2))
        self.assertEqual([self.left(w) for w in (self.A, self.B, self.GUEST)], [self.EMPTY, self.FULL, self.FULL])
        self.assertEqual(self.db.sql("select count(*) from auth.users"), "3")

    def test_a_sign_in_under_way_is_ended_too(self):
        with open(self.db.dir / "open", "w", encoding="utf-8") as out:
            under_way = subprocess.Popen(
                [str(self.db.tools / "psql"), "-X", "-q", "-h", str(self.db.dir), "-U", "postgres", "-d", "postgres", "-c",
                 f"begin; insert into auth.sessions(id, user_id) values (gen_random_uuid(), '{self.A}'); "
                 "select pg_sleep(3); commit"], env=self.db.env, stdout=out, stderr=out)
        for _ in range(100):
            if self.db.sql("select count(*) from pg_stat_activity where wait_event = 'PgSleep'") == "1":
                break
            time.sleep(0.05)
        ended = json.loads(self.step("end", account=self.A))
        self.assertEqual(under_way.wait(timeout=30), 0)
        self.assertEqual((ended["sessions"], self.left(self.A)), (3, self.EMPTY))

    def test_all_accounts_and_the_guest_only_when_asked(self):
        self.assertEqual(json.loads(self.step("end", everyone=True))["anonymous_accounts_left_out"], 1)
        self.assertEqual([self.left(w) for w in (self.A, self.B, self.GUEST)], [self.EMPTY, self.EMPTY, self.FULL])
        self.assertEqual(self.db.sql("select count(*) from auth.flow_state where user_id is null"), "0")
        self.step("end", everyone=True, anonymous=True)
        self.assertEqual(self.left(self.GUEST), self.EMPTY)

    def test_an_unknown_or_anonymous_account_changes_nothing(self):
        for who, reason in ((self.GUEST, "anonymous"), (self.GUEST[:-1] + "9", "no such account")):
            with self.assertRaisesRegex(replay.Failed, reason):
                self.step("end", account=who)
        self.assertEqual([self.left(w) for w in (self.A, self.B, self.GUEST)], [self.FULL] * 3)

    def ask(self, role, claims):
        """A request as the API makes it: read-only, in the role of the token, the check first."""
        return self.db.sql(f"begin read only; set local role {role}; "
                           f"select set_config('request.jwt.claims', '{claims}', true); "
                           f"select {ops.HOOK}(); commit; select 'passed'").splitlines()[-1]

    def test_the_guard_refuses_only_tokens_without_a_session(self):
        self.step("guard-on")
        token = json.dumps({"role": "authenticated", "sub": self.A, "session_id": self.OLD})
        self.assertEqual(self.ask("authenticated", token), "passed")
        for role, claims in (("anon", ""), ("anon", '{"role":"anon"}'), ("service_role", '{"role":"service_role"}')):
            self.assertEqual(self.ask(role, claims), "passed")
        for claims in ({"role": "authenticated", "sub": self.A}, {"role": "authenticated"},
                       {"role": "authenticated", "sub": self.B, "session_id": self.OLD},
                       {"role": "other", "sub": self.A}):
            with self.subTest(claims=claims), self.assertRaisesRegex(replay.Failed, "session ended"):
                self.ask("authenticated", json.dumps(claims))
        self.step("end", account=self.A)
        with self.assertRaisesRegex(replay.Failed, "session ended"):
            self.ask("authenticated", token)

        broken = json.dumps({"role": "authenticated", "sub": self.B, "session_id": "x"})
        with self.assertRaises(replay.Failed):
            self.ask("authenticated", broken)

    def hook(self):
        return self.db.sql("select coalesce((select setconfig::text from pg_db_role_setting s "
                           "join pg_roles r on r.oid = s.setrole where rolname = 'authenticator'), '-')")

    def test_the_way_back_and_its_order(self):
        self.step("guard-on")
        self.assertEqual(self.hook(), "{pgrst.db_pre_request=%s}" % ops.HOOK)
        self.step("guard-on")  # twice does no harm
        with self.assertRaisesRegex(replay.Failed, "still on"):
            self.step("guard-clean")
        self.step("guard-off")
        self.assertEqual(self.hook(), "-")
        self.step("guard-clean")
        self.assertEqual(self.db.sql(f"select count(*) from pg_namespace where nspname = '{ops.SCHEMA}'"), "0")

    def test_somebody_elses_check_is_never_replaced_or_removed(self):
        self.db.sql("alter role authenticator set pgrst.db_pre_request = 'public.other'")
        for step in ("guard-on", "guard-off"):
            with self.assertRaisesRegex(replay.Failed, "nothing was changed"):
                self.step(step)
        self.assertEqual(self.hook(), "{pgrst.db_pre_request=public.other}")


class FunctionsProbe(unittest.TestCase):
    def test_every_declared_function_is_probed(self):
        self.assertEqual(probe.declared_functions(), set(probe.FUNCTIONS))

    def test_deno_may_reach_only_the_two_local_ports(self):
        for name in ("ai-gateway", "mcp"):
            command = probe.deno_command(name)
            self.assertEqual([a for a in command if a.startswith("--allow-") and "env" not in a],
                             ["--allow-net=127.0.0.1:3120,127.0.0.1:3121"])
            self.assertIn("--no-prompt", command)

    def test_deno_does_not_inherit_a_provider_key(self):
        os.environ["ANTHROPIC_API_KEY"] = "x"
        self.addCleanup(os.environ.pop, "ANTHROPIC_API_KEY")
        self.assertNotIn("ANTHROPIC_API_KEY", probe.DenoFunction("ai-gateway", {"SERVICE_ROLE_KEY": "s"}).env)

    def test_a_wrong_status_code_or_body_is_a_failure(self):
        results = probe.Results()
        answer = (401, {"error": "unauthorized"})
        results.check("edge", "mcp", "doğru", answer, 401, "unauthorized")
        self.assertEqual(results.failed, 0)
        results.check("edge", "mcp", "durum", answer, 503, "unauthorized")
        results.check("edge", "mcp", "kod", answer, 401, "other")
        results.check("edge", "mcp", "gövde", (200, {"ok": False}), 200, accept=lambda b: b["ok"])
        self.assertEqual(results.failed, 3)


if __name__ == "__main__":
    unittest.main()
