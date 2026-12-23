#!/usr/bin/env python3
"""L2-166: the external access function against a real database, with every wrong caller.

Own throwaway cluster like supabase/local/replay.py: no container, no network, no saved project. The
cases are in supabase/functions/mcp/refusals_local_test.ts; here the cluster is built, and at the end its
log is searched for the private words the test sent and for the row of a broken rule.

usage: python3 -I supabase/local/mcp_refusals.py
exit:  0 passed, 1 failed, 77 PostgreSQL server tools not found
"""
import pathlib
import re
import signal
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import replay  # noqa: E402

FUNCTION = "supabase/functions/mcp"


def main():
    tools = replay.server_tools()
    if tools is None:
        print("UNRUN(initdb/pg_ctl yok)")
        return 77
    signal.signal(signal.SIGTERM, replay.stop)
    test = replay.ROOT / FUNCTION / "refusals_local_test.ts"
    private = re.search(r'const PRIVATE = "([^"]+)"', test.read_text(encoding="utf-8")).group(1)
    try:
        with replay.Replay(tools) as db:
            db.migrate()
            psql = str(db.tools / "psql")
            done = subprocess.run(
                ["deno", "test", "--frozen", "--no-prompt", f"--allow-run={psql}",
                 "--allow-env=LIFEOS_REPLAY_SOCKET,LIFEOS_REPLAY_PSQL",
                 "--config", f"{FUNCTION}/deno.json", str(test)],
                cwd=replay.ROOT, env={**db.env, "LIFEOS_REPLAY_SOCKET": str(db.dir), "LIFEOS_REPLAY_PSQL": psql})
            log = (db.dir / "log").read_text(encoding="utf-8", errors="replace")
            leaked = private in log or "Failing row contains" in log
    except replay.Failed as error:
        print(f"❌ {error}", file=sys.stderr)
        return 1
    if leaked:
        print("❌ the database wrote private words or a refused row into its log", file=sys.stderr)
    return 1 if done.returncode or leaked else 0


if __name__ == "__main__":
    sys.exit(main())
