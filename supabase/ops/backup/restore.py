#!/usr/bin/env python3
"""Bring one copy back into an empty database and compare it. Steps: README.md beside this file.

usage: python3 -I supabase/ops/backup/restore.py FOLDER     (one lifeos-<time> folder made by backup.py)
exit:  0 restored and equal, 1 not restored (the database is as before), 3 a setting is missing or not allowed

Everything happens in one transaction. It is kept only when the number of rows, the contents of the app's
tables, rights, row rules, triggers and functions are the same as in the copy; otherwise the database stays
empty. The tables of the auth schema are compared by the number of rows only: they belong to the platform,
and in a newer project they can have more columns.
"""
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from shared import (APP, COMPARED, FILES, MANIFEST, Database, Failed, Refused, Session, age, names, quiet_env,  # noqa: E402
                    setting, sha256, tool, value)

# A new project gives rights on new tables by itself. The copy brings its own, so these go first.
NO_AUTOMATIC_RIGHTS = """
do $$
declare d record;
begin
  for d in
    select distinct case a.defaclobjtype when 'r' then 'tables' when 'S' then 'sequences' when 'f' then 'functions'
                    when 'T' then 'types' end as things,
           case g.grantee when 0 then 'public' else pg_catalog.quote_ident(pg_catalog.pg_get_userbyid(g.grantee)) end as who
    from pg_catalog.pg_default_acl a cross join lateral pg_catalog.aclexplode(a.defaclacl) g
    where a.defaclrole = current_user::regrole and a.defaclnamespace = 'public'::regnamespace
  loop
    execute format('alter default privileges in schema public revoke all on %s from %s', d.things, d.who);
  end loop;
end $$;
"""
THINGS = {"r": "tables", "S": "sequences", "f": "functions", "T": "types", "n": "schemas"}


def wanted(part, line):
    """Which entries of a part are restored. The platform made the rest."""
    if part == "auth.dump.age":
        return True
    if part == "auth-rules.dump.age":
        return re.search(r"^\d+; \d+ \d+ (TRIGGER|POLICY) auth |^\d+; \d+ \d+ ACL auth COLUMN ", line)
    return not re.search(r"^\d+; \d+ \d+ (SCHEMA - public|DEFAULT ACL .* supabase_admin$)", line)


def everywhere(facts):
    """Default rights that hold in every schema; pg_dump leaves them out of a copy of single schemas."""
    quoted = lambda role: "public" if role is None else '"' + role.replace('"', '""') + '"'
    out = []
    for _, kind, text in (f for f in facts if f[0] == "everywhere"):
        things, given = THINGS[kind], json.loads(text)
        out.append(f"alter default privileges revoke all on {things} from public, current_user;")
        out += [f"alter default privileges grant {right} on {things} to {quoted(role)}"
                f"{' with grant option' if option else ''};" for role, right, option in given]
    return "\n".join(out)


class Copy:
    def __init__(self, folder, key):
        self.folder, self.key = folder, key
        for name in (MANIFEST, *FILES):
            if not (folder / name).is_file():
                raise Failed(f"{name} is missing in the copy")
        with self.open(MANIFEST) as source:
            text = source.stdout.read()
        if source.returncode:
            raise Failed("the copy cannot be opened: the key is another one, or manifest.age is broken")
        try:
            manifest = json.loads(text)
            if manifest["format"] != 1:
                raise Failed("the copy was made by another version of this program")
            self.facts, files = manifest["facts"], manifest["files"]
        except (ValueError, KeyError, TypeError):
            raise Failed("manifest.age is broken") from None
        for name in FILES:
            if sha256(folder / name) != files.get(name):
                raise Failed(f"{name} is broken or belongs to another copy")

    def open(self, name):
        return subprocess.Popen([age(), "--decrypt", "-i", self.key, str(self.folder / name)], stdout=subprocess.PIPE,
                                stderr=subprocess.DEVNULL, env=quiet_env())

    def read(self, name, args, sink):
        """The part through pg_restore, piece by piece into `sink`."""
        with self.open(name) as source:
            with subprocess.Popen([tool("pg_restore"), *args], stdin=source.stdout, stdout=subprocess.PIPE,
                                  stderr=subprocess.DEVNULL, env=quiet_env()) as reader:
                source.stdout.close()
                for piece in iter(lambda: reader.stdout.read(1 << 16), b""):
                    sink(piece)
        # -l stops after the list of contents, so age may be cut off there; the hash was checked before.
        if reader.returncode or (source.returncode and "-l" not in args):
            raise Failed(f"{name} could not be read")

    def load(self, name, session):
        pieces = []
        self.read(name, ["-l"], pieces.append)
        with tempfile.NamedTemporaryFile("w", suffix=".list") as chosen:  # names of tables and functions only
            chosen.writelines(l + "\n" for l in b"".join(pieces).decode().splitlines()
                              if not l.startswith(";") and wanted(name, l))
            chosen.flush()
            self.read(name, ["-f", "-", "-L", chosen.name], session.send)


def ready(copy, there):
    """The database must be empty and must have what the copy leans on."""
    full = [s for s in names(there, "schema") if s in APP and s != "public"]
    if value(there, "objects in public") != "0":
        full.append("public")
    full += [f[1] for f in there if f[0] == "count" and f[1].startswith("auth.") and f[2] != "0"]
    if full:
        raise Failed("the database is not empty: " + ", ".join(full))
    missing = [e for e in names(copy, "extension") if e not in names(there, "extension")]
    if missing:
        raise Failed("switch these extensions on first: " + ", ".join(missing))
    used = {f[2] for f in copy if f[0] == "owner"} | {re.search(r": (\S+) \S", f[1])[1] for f in copy if f[0] == "right"}
    missing = sorted(used - {"PUBLIC"} - set(names(there, "role")))
    if missing:
        raise Failed("make these roles first: " + ", ".join(missing))
    if int(value(there, "server")) // 10000 < int(value(copy, "server")) // 10000:
        raise Failed("the database server is older than the one of the copy")


def differences(copy, there):
    """One line for each fact that is not the same; names and counts, never a stored value."""
    a, b = ({(f[0], f[1]): f[2] for f in facts if f[0] in COMPARED} for facts in (copy, there))
    out = []
    for kind, name in sorted(a.keys() | b.keys()):
        old, new = a.get((kind, name)), b.get((kind, name))
        # A number generator can have moved on between the facts and the copy; it must not be behind.
        if old == new or kind == "number" and old is not None and new is not None and int(new) >= int(old):
            continue
        state = "missing" if new is None else "too much" if old is None else \
            f"{old} in the copy, {new} here" if kind in ("count", "number", "owner") else "different"
        out.append(f"  {kind}: {name}: {state}")
    return out


def main():
    if len(sys.argv) != 2 or sys.argv[1].startswith("-"):
        print(__doc__)
        return 3
    os.umask(0o077)
    try:
        database, key = Database("RESTORE"), setting("LIFEOS_RESTORE_KEY")
        if not os.path.isfile(key):
            raise Refused("LIFEOS_RESTORE_KEY is not a file")
        age(), tool("psql"), tool("pg_restore")
        copy = Copy(pathlib.Path(sys.argv[1]).resolve(), os.path.abspath(key))
        with Session(database) as session:
            session.ask("set idle_in_transaction_session_timeout = 0; set client_min_messages = warning; begin;")
            ready(copy.facts, session.facts())
            session.ask(NO_AUTOMATIC_RIGHTS)
            for name in FILES:
                copy.load(name, session)
                session.ask("")
            session.ask(everywhere(copy.facts))
            there = session.facts()
            wrong = differences(copy.facts, there)
            if wrong:
                more = [f"  and {len(wrong) - 40} more"] if len(wrong) > 40 else []
                raise Failed("\n".join(["the result is not the same as the copy, so nothing was kept", *wrong[:40], *more]))
            session.ask("commit;")
        rows = sum(int(f[2]) for f in copy.facts if f[0] == "count")
        print(f"Restored and equal: {len(names(copy.facts, 'count'))} tables, {rows} rows, "
              f"{len(names(copy.facts, 'right'))} rights.")
        hand = [n for n in names(copy.facts, "by hand") if n not in names(there, "by hand")]
        if hand:
            print("Not in the copy, to be made again by hand:", *hand, sep="\n  ")
        return 0
    except Refused as error:
        print(f"Refused: {error}.", file=sys.stderr)
        return 3
    except (Failed, OSError) as error:
        print(f"Failed: {error if isinstance(error, Failed) else error.strerror}.", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
