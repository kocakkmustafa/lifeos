#!/usr/bin/env python3
"""L2-223: one table of every server function and database function, made from the code.

Sources, all in this repository:
  supabase/tests/final_rights_contract.sql  every database function, who may call it, owner or caller rights
                                             (proven against a real database by that contract)
  supabase/migrations/*.sql                 the body of each function: which tables it reads and writes
  supabase/rollbacks/*.sql                  the way back of the migration that last defined it
  supabase/functions/_shared/authority.json what each server function does with its key
  supabase/config.toml                      whether the platform checks a signed-in session first
  supabase/rights.json                      what the code cannot say: who calls a server function, and the
                                             one-sentence reasons where something holds more than it needs

The "needs" column of a database function lists the tables its body names in insert, update, delete,
from and join; statements built at run time (execute) and calls to other functions (perform, select f())
are not followed, so the called function's own row says what it touches. Two functions of one name are
two rows, each with its own arguments.

usage: python3 -I tool/server_rights.py           write docs/SERVER_RIGHTS.md
       python3 -I tool/server_rights.py --check   exit 1 when the file is not what the code gives
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
CONTRACT = ROOT / "supabase/tests/final_rights_contract.sql"
MIGRATIONS = ROOT / "supabase/migrations"
ROLLBACKS = ROOT / "supabase/rollbacks"
AUTHORITY = ROOT / "supabase/functions/_shared/authority.json"
CONFIG = ROOT / "supabase/config.toml"
FUNCTIONS = ROOT / "supabase/functions"
HAND = ROOT / "supabase/rights.json"
OUT = ROOT / "docs/SERVER_RIGHTS.md"

LINE = re.compile(r"^function (\S+?)\((.*?)\) (owner-rights|caller-rights)((?: [a-z_]+)*)$")
NAME = r"[a-z_][a-z0-9_]*(?:\.[a-z_][a-z0-9_]*)?"
USES = [
    ("insert", re.compile(rf"\binsert\s+into\s+({NAME})\b", re.I)),
    ("update", re.compile(rf"\bupdate\s+({NAME})(?:\s+(?:as\s+)?[a-z_]+)?\s+set\b", re.I)),
    # An insert that updates the row it meets (on conflict ... do update) changes that table too.
    ("update", re.compile(rf"\binsert\s+into\s+({NAME})\b[^;]*?\bon\s+conflict\b[^;]*?\bdo\s+update\b", re.I | re.S)),
    ("delete", re.compile(rf"\bdelete\s+from\s+({NAME})\b", re.I)),
    ("read", re.compile(rf"\b(?:from|join)\s+({NAME})\b(?!\s*[(.])", re.I)),
]
NOT_TABLES = {"pg_catalog", "information_schema", "unnest", "jsonb_array_elements", "jsonb_each", "lateral",
              "generate_series", "regexp_split_to_table", "jsonb_to_recordset", "json_each", "only", "new", "old",
              "excluded", "pg_temp"}


class Wrong(Exception):
    pass


def contract_functions():
    text = CONTRACT.read_text(encoding="utf-8")
    body = text[text.index("$list$\n") + 7: text.index("$list$", text.index("$list$\n") + 7)]
    out = []
    for line in body.splitlines():
        if not line.startswith("function "):
            continue
        m = LINE.match(line.strip())
        if not m:
            raise Wrong(f"cannot read: {line}")
        out.append({"name": m[1], "args": m[2], "rights": m[3], "roles": m[4].split()})
    if not out:
        raise Wrong("no function in the rights contract")
    return out


def definitions(name):
    """(migration file, body) for every create of `name`, oldest first."""
    schema, short = name.split(".")
    start = re.compile(rf"create\s+(?:or\s+replace\s+)?function\s+(?:{schema}\.)?\"?{short}\"?\s*\(", re.I)
    found = []
    for path in sorted(MIGRATIONS.glob("*.sql")):
        text = path.read_text(encoding="utf-8")
        for m in start.finditer(text):
            if schema != "public" and not text[m.start():m.end()].lower().count(f"{schema}."):
                continue
            tag = re.compile(r"\bas\s+(\$[a-z_]*\$)", re.I).search(text, m.end())
            if not tag:
                continue
            end = text.find(tag[1], tag.end())
            found.append((path.name, text[tag.end(): end if end > 0 else len(text)]))
    return found


def uses(body):
    clean = re.sub(r"--[^\n]*", "", body)
    seen = {}
    for verb, pattern in USES:
        for m in pattern.finditer(clean):
            table = m[1].lower()
            if table.split(".")[0] in NOT_TABLES or table in NOT_TABLES:
                continue
            if "." not in table and verb == "read":
                continue  # a column list, a record or a cte, not a table we can name
            seen.setdefault(table, set()).add(verb)
    order = ["read", "insert", "update", "delete"]
    return "; ".join(f"{t} ({', '.join(v for v in order if v in seen[t])})" for t in sorted(seen)) or "no table"


def way_back(defs):
    last = defs[-1][0]
    key = last.split("_")[0]
    rollback = sorted(ROLLBACKS.glob(f"{key}_*.sql"))
    if rollback:
        return f"`rollbacks/{rollback[0].name}`"
    if len(defs) > 1:
        return f"no rollback file; the version before is in `{defs[-2][0]}`"
    return f"no rollback file; first version (`{last}`), drop it by hand"


def kind(f):
    client = any(r in ("anon", "authenticated", "public") for r in f["roles"])
    job = "service_role" in f["roles"]
    if f["rights"] == "owner-rights":
        return "owner-client" if client else "owner-job" if job else "owner-internal"
    return "caller-client" if client else "caller-job" if job else "caller-internal"


def callers(f):
    roles = [r for r in f["roles"]]
    if not roles:
        return "only the owner: a job, a trigger, another function, or by hand"
    return ", ".join(roles)


def verify_jwt():
    out, current = {}, None
    for line in CONFIG.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\[functions\.([a-z0-9-]+)\]", line)
        if m:
            current = m[1]
        elif current and re.match(r"^verify_jwt\s*=", line):
            out[current] = line.split("=")[1].strip() == "true"
    return out


def build():
    hand = json.loads(HAND.read_text(encoding="utf-8"))
    reasons = hand["reasons"]
    authority = {k: v for k, v in json.loads(AUTHORITY.read_text(encoding="utf-8")).items() if not k.startswith("_")}
    dirs = sorted(p.name for p in FUNCTIONS.iterdir() if p.is_dir() and not p.name.startswith("_"))
    if sorted(authority) != dirs or sorted(hand["serverFunctions"]) != dirs:
        raise Wrong(f"server functions differ: folders {dirs}, authority {sorted(authority)},"
                    f" rights.json {sorted(hand['serverFunctions'])}")
    jwt = verify_jwt()
    rows = []
    for name in dirs:
        a, h = authority[name], hand["serverFunctions"][name]
        if name not in jwt:
            raise Wrong(f"{name}: no verify_jwt in config.toml")
        need = [f"rpc {r}" for r in a["rpc"]]
        need += [f"{t} ({', '.join(ops)})" for t, ops in sorted(a["tables"].items())]
        if a["authAdmin"]:
            need.append("Auth admin: delete a sign-in")
        rows.append(f"| `{name}` | {h['caller']}{'; the platform checks the session first' if jwt[name] else ''} |"
                    f" its own key `{a['secretKeyName']}`, which the platform maps to `service_role` |"
                    f" {'; '.join(need)} | {h['back']} | {reasons['server-key']} |")
    table_db = []
    names = {}
    for f in contract_functions():
        defs = definitions(f["name"])
        if not defs:
            raise Wrong(f"{f['name']}: no migration creates it")
        override = hand.get("databaseFunctions", {}).get(f"{f['name']}({f['args']})", {})
        k = override.get("kind", kind(f))
        if k not in reasons and "reason" not in override:
            raise Wrong(f"{f['name']}: no reason for {k}")
        names[f["name"]] = names.get(f["name"], 0) + 1
        table_db.append(
            f"| `{f['name']}({f['args']})` | {callers(f)} |"
            f" {'owner (`postgres`)' if f['rights'] == 'owner-rights' else 'the caller'} |"
            f" {override.get('need', uses(defs[-1][1]))} | {way_back(defs)} | {override.get('reason', reasons.get(k))} |")
    unused = set(hand.get("databaseFunctions", {})) - {
        f"{f['name']}({f['args']})" for f in contract_functions()}
    if unused:
        raise Wrong(f"rights.json names functions that are gone: {sorted(unused)}")
    head = [
        "# Rights of every server function and database function",
        "",
        "Made by `tool/server_rights.py` from the code; do not edit by hand. `tool/tests/test_server_rights.py`",
        "fails when this file and the code differ. It says what the code allows, not what runs on a live",
        "project. Sources and how each column is read: the head of `tool/server_rights.py`.",
        "",
        "Columns: who may call it; which rights it runs with; what it needs at the least (for a server",
        "function its calls, for a database function the tables its body names, read from the last",
        "migration that defines it); its way back; and, where it holds more than it needs, why.",
        "",
        hand["decision"],
        "",
        "## Server functions",
        "",
        "| Function | Called by | Runs with | Needs at the least | Way back | More than it needs, because |",
        "|---|---|---|---|---|---|",
        *rows,
        "",
        f"## Database functions ({len(table_db)})",
        "",
        "| Function | Called by | Runs with | Needs at the least | Way back | More than it needs, because |",
        "|---|---|---|---|---|---|",
        *table_db,
        "",
    ]
    return "\n".join(head)


def main(argv):
    try:
        text = build()
    except Wrong as error:
        print(f"server_rights: {error}", file=sys.stderr)
        return 1
    if "--check" in argv:
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != text:
            print("server_rights: docs/SERVER_RIGHTS.md differs from the code; run python3 -I tool/server_rights.py",
                  file=sys.stderr)
            return 1
        print("server_rights: docs/SERVER_RIGHTS.md matches the code")
        return 0
    OUT.write_text(text, encoding="utf-8")
    print(f"server_rights: wrote {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
