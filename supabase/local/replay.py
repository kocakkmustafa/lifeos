#!/usr/bin/env python3
"""L2-106: replay the migrations in a throwaway PostgreSQL with the default rights of a hosted project.

The local stack starts without automatic grants (config.toml, auto_expose_new_tables = false), so a
migration that forgets to close a function by name still looks closed there. This replay starts from
the other side (replay_stubs.sql) and then runs the contracts that need no other fixture:
function_execute_contract.sql and final_rights_contract.sql (L2-107).

Own cluster in a temporary folder, UNIX socket only: no container, no network, no saved project, and
no other local server is used. Needs initdb, pg_ctl and psql (PATH, or /usr/lib/postgresql/<n>/bin).

usage: python3 -I supabase/local/replay.py [migrations folder]
exit:  0 passed, 1 failed, 77 PostgreSQL server tools not found
"""
import os
import pathlib
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parents[2]
MIGRATIONS = ROOT / "supabase/migrations"
CONTRACTS = [ROOT / "supabase/tests" / name for name in ("function_execute_contract.sql", "final_rights_contract.sql",
                                                            "function_default_rights_contract.sql",
                                                            "service_stop_contract.sql")]


def server_tools():
    """The folder that holds initdb and pg_ctl, or None."""
    places = [pathlib.Path(p) for p in os.environ.get("PATH", "").split(os.pathsep) if p]
    # Debian and Ubuntu keep the server tools out of PATH; newest version first.
    places += sorted(pathlib.Path("/usr/lib/postgresql").glob("*/bin"),
                     key=lambda p: int(re.sub(r"\D", "", p.parent.name) or 0), reverse=True)
    return next((p for p in places if all((p / tool).exists() for tool in ("initdb", "pg_ctl", "psql"))), None)


class Failed(Exception):
    pass


class Replay:
    """`with Replay(tools) as db:` a running empty cluster with the stubs applied."""

    def __init__(self, tools, connections=20):
        self.tools = tools
        self.connections = connections
        # Nothing from the caller's PG* settings may choose another server.
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("PG")}
        self.env["LC_ALL"] = "C"

    def __enter__(self):
        self.dir = pathlib.Path(tempfile.mkdtemp(prefix="lifeos-replay-"))
        try:
            self._run([self.tools / "initdb", "-D", self.dir / "pg", "-A", "trust", "-U", "postgres",
                       "-E", "UTF8", "--no-locale"])
            self.start()
            self.file(ROOT / "supabase/local/replay_stubs.sql")
        except BaseException:
            self.__exit__()
            raise
        return self

    def start(self):
        self._run([self.tools / "pg_ctl", "-D", self.dir / "pg", "-l", self.dir / "log", "-w", "-o",
                   f"-h '' -k '{self.dir}' -c fsync=off -c max_connections={self.connections}", "start"])

    def __exit__(self, *_):
        subprocess.run([self.tools / "pg_ctl", "-D", self.dir / "pg", "-m", "immediate", "stop"],
                       env=self.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        shutil.rmtree(self.dir, ignore_errors=True)

    def _run(self, command):
        # pg_ctl leaves a server behind that would hold a pipe open: output goes to a file.
        with open(self.dir / "out", "w+", encoding="utf-8") as out:
            done = subprocess.run([str(c) for c in command], env=self.env, stdin=subprocess.DEVNULL,
                                  stdout=out, stderr=subprocess.STDOUT)
            out.seek(0)
            text = out.read()
        if done.returncode:
            raise Failed(text.strip()[-2000:])
        return text.strip()

    def _psql(self, *arguments):
        return self._run([self.tools / "psql", "-X", "-q", "-h", self.dir, "-U", "postgres", "-d", "postgres",
                          "-v", "ON_ERROR_STOP=1", *arguments])

    def sql(self, text):
        return self._psql("-At", "-c", text)

    def file(self, path):
        return self._psql("-f", path)

    def migrate(self, folder=MIGRATIONS, after="", until="~"):
        """Apply *.sql whose version is above `after` and not above `until`; returns the names."""
        names = sorted(p.name for p in pathlib.Path(folder).glob("*.sql"))
        names = [n for n in names if after < n.split("_")[0] <= until]
        for name in names:
            try:
                self._psql("--single-transaction", "-f", pathlib.Path(folder) / name)
            except Failed as error:
                raise Failed(f"{name}: {error}") from None
        return names

    def gate(self):
        """A new start gate: its name. Clients wait at it, open_gate() lets all of them go at once."""
        self.sql("create schema if not exists start_gate;"
                 "create table if not exists start_gate.here(gate text not null);"
                 "create table if not exists start_gate.opened(gate text primary key, at timestamptz not null)")
        self.gates = getattr(self, "gates", 0) + 1
        return f"gate-{self.gates}"

    @staticmethod
    def at_gate(name, delay=0.0):
        """The first steps of a client (before any `set role`): say 'connected', wait for the start and `delay` seconds."""
        return ["-c", f"insert into start_gate.here values ('{name}')",
                "-c", "do $$ declare start timestamptz; begin"
                      " for i in 1..18000 loop"
                      f" select at into start from start_gate.opened where gate = '{name}'; exit when found;"
                      " perform pg_sleep(0.01); end loop;"
                      " if start is null then raise exception 'the start never came'; end if;"
                      f" perform pg_sleep_until(start + interval '{delay} seconds'); end $$"]

    def open_gate(self, name, clients):
        """Open when every client is connected, however long the machine needs for it; returns the moment of the start."""
        limit = time.monotonic() + 120
        while int(self.sql(f"select count(*) from start_gate.here where gate = '{name}'")) < len(clients):
            if time.monotonic() > limit or any(c.poll() is not None for c in clients):
                break  # The clients' own answers say what went wrong.
            time.sleep(0.05)
        return self.sql(f"insert into start_gate.opened values ('{name}', clock_timestamp() + interval '0.3 seconds') returning at")


def stop(*_):
    """SIGTERM ends like an error, so that __exit__ stops the server and removes the folder."""
    signal.signal(signal.SIGTERM, signal.SIG_IGN)
    sys.exit(143)


def main(argv):
    tools = server_tools()
    if tools is None:
        print("UNRUN(initdb/pg_ctl yok)")
        return 77
    folder = pathlib.Path(argv[1]) if len(argv) > 1 else MIGRATIONS
    signal.signal(signal.SIGTERM, stop)
    try:
        with Replay(tools) as db:
            names = db.migrate(folder)
            if not names:
                raise Failed(f"no migration in {folder}")
            for contract in CONTRACTS:
                db.file(contract)
    except Failed as error:
        print(f"❌ replay with hosted default rights: {error}", file=sys.stderr)
        return 1
    print(f"✅ replay with hosted default rights: {len(names)} migrations, all rights as listed")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
