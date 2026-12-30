#!/usr/bin/env python3
"""Make one encrypted copy of the database. Settings and steps: README.md beside this file.

usage: python3 -I supabase/ops/backup/backup.py
exit:  0 the copy is whole, 1 no copy was made, 3 a setting is missing or not allowed (nothing started),
       2 the copy is whole and stays, but old copies were not removed or the copy was not reported

It asks nothing, so a timer can run it. It only reads, except that LIFEOS_BACKUP_REPORT=yes calls
ops_private.backup_done() at the end. The rows go from pg_dump straight into age; nothing readable
is written to the disk, and the key that opens the copy is not needed here.
"""
import datetime
import fcntl
import json
import os
import pathlib
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from shared import (APP, FILES, MANIFEST, PLATFORM, Database, Failed, Refused, Session, age, names, quiet_env,  # noqa: E402
                    setting, sha256, tool, value)

NAME = re.compile(r"lifeos-(\d{8}T\d{6}Z)")
PARTS = {  # in the order of a restore
    "auth.dump.age": ["--data-only", "--schema=auth", "--exclude-table-data=auth.schema_migrations"],
    "app.dump.age": [f"--schema={s}" for s in APP],
    "auth-rules.dump.age": ["--schema-only", "--schema=auth"],
}


def recipients():
    path = setting("LIFEOS_BACKUP_RECIPIENTS")
    try:
        lines = [l.strip() for l in pathlib.Path(path).read_text(encoding="utf-8").splitlines()]
    except (OSError, UnicodeDecodeError):
        raise Refused("LIFEOS_BACKUP_RECIPIENTS cannot be read") from None
    keys = [l for l in lines if l and not l.startswith("#")]
    if not keys or not all(k.startswith(("age1", "ssh-ed25519 ", "ssh-rsa ")) for k in keys):
        raise Refused("LIFEOS_BACKUP_RECIPIENTS must hold a public key (age1...) and nothing else")
    return path


def target_folder():
    folder = pathlib.Path(setting("LIFEOS_BACKUP_DIR")).expanduser().resolve()
    if any((p / ".git").exists() for p in (folder, *folder.parents)):
        raise Refused("LIFEOS_BACKUP_DIR lies in a repository")
    return folder


def keep_days():
    days = setting("LIFEOS_BACKUP_KEEP_DAYS", needed=False)
    if days and not re.fullmatch(r"[1-9][0-9]{0,4}", days):
        raise Refused("LIFEOS_BACKUP_KEEP_DAYS must be a whole number of days, 1 or more")
    return int(days) if days else None


def seal(source, path, keys):
    """Everything `source` gives goes to age; age writes `path`."""
    with open(os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "wb") as out:
        done = subprocess.run([age(), "--encrypt", "-R", keys], stdin=source, stdout=out, stderr=subprocess.DEVNULL,
                              env=quiet_env())
        os.fsync(out.fileno())
    if done.returncode:
        raise Failed("age could not write the copy (is the disk full?)")


def dump(database, snapshot, options, path, keys):
    args = [tool("pg_dump"), "--format=custom", "--no-password", "--lock-wait-timeout=60000", f"--snapshot={snapshot}",
            *options]
    with tempfile.TemporaryFile() as errors:
        with subprocess.Popen(args, env=database.env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                              stderr=errors) as source:
            seal(source.stdout, path, keys)
        if source.returncode:
            errors.seek(0)
            raise Failed(database.clean(errors.read().decode("utf-8", "replace")))


def make(database, folder, made, keys):
    with Session(database) as session:
        # One snapshot for the three parts and for the facts they are compared by.
        snapshot = session.ask("set idle_in_transaction_session_timeout = 0; "
                               "begin transaction isolation level repeatable read read only; "
                               "select pg_catalog.pg_export_snapshot();")[-1]
        facts = session.facts()
        unknown = [s for s in names(facts, "schema") if s not in APP + PLATFORM]
        if unknown:
            raise Failed("schemas nobody decided about: " + ", ".join(unknown) + " (shared.py, APP or PLATFORM)")
        if value(facts, "large objects") != "0":
            raise Failed("the database holds large objects; this copy would leave them out")
        for name, options in PARTS.items():
            dump(database, snapshot, options, folder / name, keys)
        session.ask("rollback;")
    manifest = {"format": 1, "made": made, "facts": facts,
                "files": {name: sha256(folder / name) for name in FILES}}
    reading, writing = os.pipe()
    with os.fdopen(reading, "rb") as source:
        # The manifest is larger than a pipe holds, so it is written beside age, not before it.

        def write():
            with os.fdopen(writing, "wb") as sink:
                sink.write(json.dumps(manifest).encode())
        writer = threading.Thread(target=write, daemon=True)
        writer.start()
        seal(source, folder / MANIFEST, keys)
        writer.join()
    return facts


def remove_old(folder, days, now):
    gone = 0
    for path in folder.iterdir():
        m = NAME.fullmatch(path.name)
        if m and path.is_dir() and not path.is_symlink():
            try:
                made = datetime.datetime.strptime(m[1], "%Y%m%dT%H%M%SZ").replace(tzinfo=datetime.timezone.utc)
            except ValueError:  # not a time, so not made by this program
                continue
            if now - made > datetime.timedelta(days=days):
                shutil.rmtree(path)
                gone += 1
    return gone


def reason(error):
    return error.strerror if isinstance(error, OSError) else error


def main():
    if len(sys.argv) > 1:
        print(__doc__)
        return 3
    os.umask(0o077)
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
    unfinished = None
    try:
        database, keys, folder, days = Database("BACKUP"), recipients(), target_folder(), keep_days()
        report = setting("LIFEOS_BACKUP_REPORT", needed=False) == "yes"
        age(), tool("psql"), tool("pg_dump")
        folder.mkdir(parents=True, exist_ok=True)
        if folder.stat().st_mode & 0o077:
            print("Note: other users of this computer can look into the folder of the copies.", file=sys.stderr)
        with open(folder / ".lock", "w") as lock:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                raise Failed("another copy is being made") from None
            now = datetime.datetime.now(datetime.timezone.utc)
            made = now.strftime("%Y%m%dT%H%M%SZ")
            final = folder / f"lifeos-{made}"
            for path in folder.glob("lifeos-*.unfinished"):  # nobody else holds the lock: left by a cut-off run
                shutil.rmtree(path)
            unfinished = folder / f"lifeos-{made}.unfinished"
            unfinished.mkdir()
            facts = make(database, unfinished, made, keys)
            unfinished.rename(final)
            unfinished = None
            # From here on the copy is whole, whatever happens; an exit of 1 would say that there is none.
            signal.signal(signal.SIGTERM, lambda *_: sys.exit(2))
            code = 0
            rows = sum(int(f[2]) for f in facts if f[0] == "count")
            if days:
                try:
                    print(f"Older than {days} days and removed: {remove_old(folder, days, now)}.")
                except OSError as error:
                    code = 2
                    print(f"The copy is whole, but old copies could not be removed: {reason(error)}.", file=sys.stderr)
            else:
                print("LIFEOS_BACKUP_KEEP_DAYS is not set: no old copy was removed.")
            if report:
                try:
                    with Session(database) as session:
                        session.ask("select ops_private.backup_done();")
                except (Failed, OSError) as error:
                    code = 2
                    print(f"The copy is whole, but it could not be reported: {reason(error)}.", file=sys.stderr)
            print(f"Copy made: {final.name}, {len(names(facts, 'count'))} tables, {rows} rows.")
        return code
    except Refused as error:
        print(f"Refused: {error}.", file=sys.stderr)
        return 3
    except (Failed, OSError) as error:
        print(f"Failed: {reason(error)}.", file=sys.stderr)
        return 1
    finally:
        if unfinished:
            shutil.rmtree(unfinished, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
