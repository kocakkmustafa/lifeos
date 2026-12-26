#!/usr/bin/env python3
"""L2-140: run every contract of "Gate extras · sql" with the rights CI has, in a throwaway cluster.

CI starts the local stack (`supabase db start`: migrations, then seed.sql) and runs each
supabase/tests/*.sql in name order as the role postgres, which is not a superuser there and owns
nothing of the platform schemas (auth, storage, cron, graphql). replay.py runs everything as a superuser, so
a contract that creates a trigger on a platform table or changes its owner passes there and fails
in CI. This run starts from ci_rights_stubs.sql as the superuser supabase_admin and then works as
postgres only, like CI.

Own cluster in a temporary folder, UNIX socket only: no container, no network, no saved project, and
no other local server is used. Needs initdb, pg_ctl and psql (PATH, or /usr/lib/postgresql/<n>/bin).

Not the same as CI (say so where a result depends on it): only the contracts (the CI step also
runs migration_proof.py and the replay; run those yourself); no pg_cron extension (cron.job is absent,
so the job list is asserted only in CI), auth, storage and GraphQL are reduced stand-ins (GraphQL only
on PostgreSQL 18 and newer), no other platform schema. A contract that fails here for one of these reasons fails on main in the same way: compare
with the same run on main (a checkout of main, same command) before calling a red one new.

usage: python3 -I supabase/local/ci_rights_run.py [contract.sql ...]
       (no argument: every supabase/tests/*.sql, in the order CI uses)
exit:  0 all passed, 1 a migration or a contract failed, 77 PostgreSQL server tools not found
"""
import os
import pathlib
import re
import shutil
import signal
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from replay import Failed, server_tools  # noqa: E402 (the path above must be set first)

ROOT = pathlib.Path(__file__).resolve().parents[2]


class Cluster:
    def __init__(self, tools):
        self.tools = tools
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("PG")}
        self.env["LC_ALL"] = "C"

    def __enter__(self):
        self.dir = pathlib.Path(tempfile.mkdtemp(prefix="lifeos-ci-rights-"))
        try:
            self._run([self.tools / "initdb", "-D", self.dir / "pg", "-A", "trust", "-U", "supabase_admin",
                       "-E", "UTF8", "--no-locale"])
            self._run([self.tools / "pg_ctl", "-D", self.dir / "pg", "-l", self.dir / "log", "-w", "-o",
                       f"-h '' -k '{self.dir}' -c fsync=off -c max_connections=20{self._extensions()}", "start"])
            self.file(ROOT / "supabase/local/ci_rights_stubs.sql", user="supabase_admin")
            # CI runs PostgreSQL 15 or 17; the rules of role membership differ by version.
            print(self._run([self.tools / "postgres", "--version"]))
        except BaseException:
            self.__exit__()
            raise
        return self

    def _extensions(self):
        # Stand-ins of platform extensions (PostgreSQL 18 on); the server reads <dir>/extension.
        major = int(re.search(r"\) (\d+)", self._run([self.tools / "postgres", "--version"])).group(1))
        if major < 18:
            print(f"PostgreSQL {major}: no GraphQL stand-in, the GraphQL rights are asserted only in CI")
            return ""
        return f" -c extension_control_path='$system:{ROOT / 'supabase/local/platform_extensions'}'"

    def __exit__(self, *_):
        subprocess.run([self.tools / "pg_ctl", "-D", self.dir / "pg", "-m", "immediate", "stop"],
                       env=self.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        shutil.rmtree(self.dir, ignore_errors=True)

    def _run(self, command):
        with open(self.dir / "out", "w+", encoding="utf-8") as out:
            done = subprocess.run([str(c) for c in command], env=self.env, stdin=subprocess.DEVNULL,
                                  stdout=out, stderr=subprocess.STDOUT)
            out.seek(0)
            text = out.read()
        if done.returncode:
            raise Failed(text.strip()[-1500:])
        return text.strip()

    def file(self, path, user="postgres", single=False):
        extra = ["--single-transaction"] if single else []
        return self._run([self.tools / "psql", "-X", "-q", "-h", self.dir, "-U", user, "-d", "postgres",
                          "-v", "ON_ERROR_STOP=1", *extra, "-f", path])


def main(argv):
    tools = server_tools()
    if tools is None:
        print("UNRUN(initdb/pg_ctl yok)")
        return 77
    contracts = [pathlib.Path(a).resolve() for a in argv[1:]] or sorted((ROOT / "supabase/tests").glob("*.sql"))
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(143))
    failed = []
    try:
        with Cluster(tools) as db:
            names = sorted((ROOT / "supabase/migrations").glob("*.sql"))
            for m in names:
                try:
                    db.file(m, single=True)
                except Failed as error:
                    print(f"❌ migration {m.name} as postgres: {error}", file=sys.stderr)
                    return 1
            seed = ROOT / "supabase/seed.sql"
            if seed.exists():
                db.file(seed)
            for c in contracts:
                try:
                    db.file(c)
                    print(f"ok    {c.name}")
                except Failed as error:
                    failed.append(c.name)
                    lines = [line.strip() for line in str(error).splitlines() if line.strip()]
                    first = next((line for line in lines if "ERROR:" in line), lines[-1] if lines else "")
                    print(f"FAIL  {c.name}: {first[-400:]}")
    except Failed as error:
        print(f"❌ cluster: {error}", file=sys.stderr)
        return 1
    print(f"{len(contracts) - len(failed)} of {len(contracts)} contracts green with the rights of CI "
          f"({len(names)} migrations as postgres)")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
