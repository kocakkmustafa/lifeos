"""What backup.py and restore.py share: settings, the address, and running the PostgreSQL programs."""
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import tempfile
import threading
import queue
import urllib.parse

HERE = pathlib.Path(__file__).resolve().parent
APP = ("public", "ai_gateway_private", "mcp_private", "ops_private", "supabase_migrations")
# Made and kept by the platform. A schema in neither list stops the copy: nobody decided about it yet.
PLATFORM = ("_analytics", "_realtime", "auth", "cron", "extensions", "graphql", "graphql_public", "net", "pgbouncer",
            "pgsodium", "pgsodium_masks", "realtime", "storage", "supabase_functions", "vault")
FILES = ("auth.dump.age", "app.dump.age", "auth-rules.dump.age")
MANIFEST = "manifest.age"
# Compared before and after. The rest of the facts is only read.
COMPARED = ("count", "content", "number", "owner", "right", "everywhere", "function", "row rules", "rule", "trigger",
            "definition")
LOCAL = ("127.0.0.1", "localhost", "[::1]")


class Refused(Exception):
    """A setting is missing or not allowed; nothing was started. Exit 3."""


class Failed(Exception):
    """The work itself did not succeed. Exit 1."""


def setting(name, needed=True):
    value = os.environ.get(name, "")
    if needed and not value:
        raise Refused(f"{name} is not set")
    return value


class Database:
    """One address, taken apart. It is handed to programs in their environment, never as an argument."""

    def __init__(self, side):
        # Never repeat the address in a message: it carries a password.
        m = re.fullmatch(r"postgres(?:ql)?://(?:([^:@/?#,\s]+)(?::([^@/?#,\s]*))?@)?"
                         r"(\[::1\]|[A-Za-z0-9.-]+)(?::([0-9]{1,5}))?/([A-Za-z0-9_]+)", setting(f"LIFEOS_{side}_DB_URL"))
        live = setting(f"LIFEOS_{side}_TARGET", needed=False) == "live"
        if not m:
            hosts = re.sub(r"^[^/]*//([^@/]*@)?", "", setting(f"LIFEOS_{side}_DB_URL"))
            if "," in hosts and not live:
                raise Refused("the address is not local, and it names more than one server")
            raise Refused(f"the address in LIFEOS_{side}_DB_URL does not have the form "
                          "postgresql://user:password@host:port/name (nothing after the name)")
        user, password, host, port, name = m.groups()
        self.user = urllib.parse.unquote(user or "postgres")
        self.password = urllib.parse.unquote(password or "")
        self.host, self.port, self.name = host.strip("[]"), port or "5432", name
        self.env = {k: os.environ[k] for k in ("PATH", "HOME", "TMPDIR") if k in os.environ}
        self.env.update(LC_ALL="C", PGHOST=self.host, PGPORT=self.port, PGUSER=self.user, PGPASSWORD=self.password,
                        PGDATABASE=self.name, PGCONNECT_TIMEOUT="20", PGPASSFILE=os.devnull,
                        PGAPPNAME=f"lifeos-{side.lower()}")
        if host not in LOCAL:
            if not live:
                raise Refused(f"the address is not local. Only LIFEOS_{side}_TARGET=live allows that")
            if self.port == "6543":
                raise Refused("port 6543 gives every statement another connection; use the session port 5432")
            ca = setting(f"LIFEOS_{side}_CA")
            if not os.path.isfile(ca):
                raise Refused(f"LIFEOS_{side}_CA is not a file")
            self.env.update(PGSSLMODE="verify-full", PGSSLROOTCERT=os.path.abspath(ca))

    def clean(self, text):
        """The first error of a program without the address, the password or a stored value."""
        lines = [l for l in text.splitlines() if re.search(r"error|fatal|panic", l, re.I)] or text.splitlines()[:1]
        line = re.sub(r"connection to server .*? failed:", "no connection:", lines[0] if lines else "no reason given")
        line = re.split("[\"'“]", line)[0]  # a quoted part can be a stored value
        for part in (self.password, self.host, self.user if self.user != "postgres" else ""):
            if part:
                line = line.replace(part, "***")
        return re.sub(r"\b\d+(\.\d+){3}\b", "***", line).strip()


def tool(name):
    """A PostgreSQL program: from LIFEOS_PG_BIN, else the newest that is installed."""
    folder = setting("LIFEOS_PG_BIN", needed=False)
    if folder:
        found = pathlib.Path(folder) / name
    else:
        places = [p for pattern in ("usr/lib/postgresql/*/bin", "opt/homebrew/opt/postgresql@*/bin")
                  for p in pathlib.Path("/").glob(pattern) if (p / name).exists()]
        places.sort(key=lambda p: int(re.search(r"(\d+)/bin$", str(p))[1]))
        found = places[-1] / name if places else shutil.which(name)
    if not found or not os.access(found, os.X_OK):
        raise Refused(f"{name} was not found; name its folder in LIFEOS_PG_BIN")
    return str(found)


def age():
    found = shutil.which("age")
    if not found:
        raise Refused("age is not installed")
    return found


def quiet_env():
    """For programs that do not talk to the database: no address, no password."""
    return {k: v for k, v in os.environ.items() if not k.startswith(("PG", "LIFEOS_"))}


def sha256(path):
    digest = hashlib.sha256()
    with open(path, "rb") as body:
        for part in iter(lambda: body.read(1 << 20), b""):
            digest.update(part)
    return digest.hexdigest()


class Session:
    """One psql that stays open, so that one transaction can span several steps."""

    def __init__(self, database):
        self.database = database
        self.errors = tempfile.TemporaryFile()
        self.psql = subprocess.Popen([tool("psql"), "-X", "-q", "-At", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=terse",
                                      "-v", "app={" + ",".join(APP) + "}"], env=database.env, stdin=subprocess.PIPE,
                                     stdout=subprocess.PIPE, stderr=self.errors)
        self.lines = queue.Queue()
        threading.Thread(target=self._read, daemon=True).start()

    def _read(self):
        for line in self.psql.stdout:
            self.lines.put(line.decode("utf-8").rstrip("\n"))
        self.lines.put(None)

    def __enter__(self):
        return self

    def __exit__(self, *_):
        # The end of the input without a commit takes everything back.
        try:
            self.psql.stdin.close()
        except BrokenPipeError:
            pass
        try:
            self.psql.wait(timeout=60)
        except subprocess.TimeoutExpired:
            self.psql.kill()
            self.psql.wait()
        self.errors.close()

    def failed(self):
        self.psql.wait()
        self.errors.seek(0)
        return Failed(self.database.clean(self.errors.read().decode("utf-8", "replace")))

    def send(self, data):
        try:
            self.psql.stdin.write(data)
            self.psql.stdin.flush()
        except BrokenPipeError:
            raise self.failed() from None

    def ask(self, sql):
        """Run it, wait until it is done, and give back the lines it printed."""
        self.send(f"{sql}\n\\echo =done=\n".encode())
        out = []
        while True:
            line = self.lines.get()
            if line is None:
                raise self.failed()
            if line == "=done=":
                return out
            out.append(line)

    def facts(self):
        return [json.loads(line) for line in self.ask((HERE / "facts.sql").read_text(encoding="utf-8"))
                if line.startswith("[")]


def names(facts, kind):
    return [f[1] for f in facts if f[0] == kind]


def value(facts, kind, name=""):
    return next((f[2] for f in facts if f[0] == kind and f[1] == name), None)
