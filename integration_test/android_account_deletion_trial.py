#!/usr/bin/env python3
"""Drives integration_test/account_deletion_android_test.dart.

Usage: android_account_deletion_trial.py build
       android_account_deletion_trial.py run OUTPUT_DIR

`build` starts a local stack without Docker (database, auth and the server
function that deletes an account) and builds the app against it; `run` needs
that and a booted emulator. The app talks to the stack through this script,
which can keep an answer back. Invented accounts only; no mail is sent.
"""

import http.client
import http.server
import json
import os
import pathlib
import subprocess
import sys
import threading
import urllib.error
import urllib.request

import android_device_trial as device

APK = "build/app/outputs/flutter-apk/app-debug.apk"
PORT = 3190
FIRST, LEAVING = "trial-first@example.com", "trial-leaving@example.com"
PASSWORD = "Sample-pass-1"
DELETE, ACCOUNT = "/functions/v1/delete-account", "/auth/v1/user"
# What the server does in each start of the app:
#   open    everything reaches the stack
#   silent  nothing reaches the stack, every answer is a 503
#   lost    the deletion reaches the stack, its answer does not come back;
#           everything else as in silent
PHASES = {
    "records": "open",
    "unclear": "silent",
    "silent": "silent",
    "exists": "open",
    "lost": "lost",
    "gone": "open",
}


def stack(*args):
    # The repository's own settings leave the functions off for a local stack.
    env = {
        **os.environ,
        "SUPABASE_EXPERIMENTAL_STACK_ENABLED": "1",
        "SUPABASE_EDGE_RUNTIME_ENABLED": "true",
    }
    return subprocess.run(
        ["supabase", *args], check=True, stdout=subprocess.PIPE, text=True, env=env
    ).stdout


def settings():
    return json.loads(stack("status", "--output-format", "json"))["env"]


class Stack:
    def __init__(self):
        env = settings()
        self.address = env["API_URL"].split("://")[1]
        self.key, self.admin = env["PUBLISHABLE_KEY"], env["SECRET_KEY"]

    def post(self, path, key, body):
        request = urllib.request.Request(
            f"http://{self.address}{path}",
            json.dumps(body).encode(),
            {"apikey": key, "Authorization": f"Bearer {key}",
             "Content-Type": "application/json"},
        )
        with urllib.request.urlopen(request, timeout=30) as answer:
            return json.load(answer)

    def create(self, email):
        self.post("/auth/v1/admin/users", self.admin,
                  {"email": email, "password": PASSWORD, "email_confirm": True})

    def exists(self, email):
        try:
            self.post("/auth/v1/token?grant_type=password", self.key,
                      {"email": email, "password": PASSWORD})
        except urllib.error.HTTPError as error:
            if error.code != 400:
                raise
            return False
        return True


class Between(http.server.ThreadingHTTPServer):
    """Stands between the app and the stack."""

    def __init__(self, server, out):
        super().__init__(("127.0.0.1", PORT), Handler)
        self.stack, self.out = server, out
        self.start("open")

    def start(self, mode):
        self.mode, self.asked, self.deletions = mode, 0, 0


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    def reply(self, status, body=b"", headers=()):
        self.send_response(status)
        for name, value in headers:
            self.send_header(name, value)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def forward(self, body):
        link = http.client.HTTPConnection(self.server.stack.address, timeout=60)
        try:
            # Asked for uncompressed and closed after one answer, so that the
            # answer can be passed on as it is.
            headers = {k: v for k, v in self.headers.items()
                       if k.lower() not in ("host", "accept-encoding", "connection")}
            link.request(self.command, self.path, body, headers)
            answer = link.getresponse()
            return answer.status, answer.read(), [
                (k, v) for k, v in answer.getheaders()
                if k.lower() not in ("content-length", "transfer-encoding",
                                     "connection", "keep-alive", "date")]
        finally:
            link.close()

    def handle_any(self):
        between = self.server
        body = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        path = self.path.split("?")[0]
        if path.startswith("/trial/picture/"):
            name = pathlib.PurePath(path).name
            device.screenshot(between.out / f"{name}.png")
            print(f"     picture {name}", flush=True)
            return self.reply(200)
        if path == "/trial/asked":
            return self.reply(200, str(between.asked).encode())
        if path == DELETE:
            between.deletions += 1
            if between.mode == "lost":
                status, answer, _ = self.forward(body)
                print(f"     the stack answered the deletion with {status}", flush=True)
                self.close_connection = True
                return None
        status, answer, headers = (
            self.forward(body) if between.mode == "open" else (503, b"", ()))
        self.reply(status, answer, headers)
        if path == ACCOUNT and self.command == "GET":
            between.asked += 1
        return None

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = do_HEAD = handle_any


def build():
    stack("start", "--runtime", "native", "--eager",
          "-x", "realtime,storage,studio,mail,analytics,pooler")
    subprocess.run(
        ["flutter", "build", "apk", "--debug", "--no-pub",
         "-t", "integration_test/account_deletion_android_test.dart",
         f"--dart-define=SUPABASE_URL=http://127.0.0.1:{PORT}",
         f"--dart-define=SUPABASE_ANON_KEY={settings()['PUBLISHABLE_KEY']}"],
        check=True,
    )


def on_the_server(phase, between):
    """What must be true on the server after [phase]; None when it is."""
    first, leaving = (between.stack.exists(e) for e in (FIRST, LEAVING))
    if not first:
        return "the other account is gone from the server"
    if leaving != (phase not in ("lost", "gone")):
        return f"the account to delete is {'still' if leaving else 'not'} there"
    wanted = 1 if phase in ("unclear", "lost") else 0
    if between.deletions != wanted:
        return f"{between.deletions} deletion requests instead of {wanted}"
    return None


def run(out):
    out.mkdir(parents=True, exist_ok=True)
    server = Stack()
    for email in (FIRST, LEAVING):
        server.create(email)
    between = Between(server, out)
    threading.Thread(target=between.serve_forever, daemon=True).start()
    device.adb("uninstall", device.PACKAGE, check=False)
    device.adb("install", "-t", APK)
    # No system dialog may cover the app.
    device.adb("shell", "pm", "grant", device.PACKAGE,
               "android.permission.POST_NOTIFICATIONS")
    # The app's own address of the server leads to this script.
    device.adb("reverse", f"tcp:{PORT}", f"tcp:{PORT}")
    right = True
    for phase, mode in PHASES.items():
        between.start(mode)
        passed = device.step(phase, out)
        fault = on_the_server(phase, between)
        if fault:
            print(f"::error::{phase}: {fault}")
        right = right and passed and not fault
        # Without the records the other starts have nothing to look at; else
        # all of them run, so that one run shows every fault.
        if phase == "records" and not right:
            break
    return 0 if right else 1


def main():
    if sys.argv[1:] == ["build"]:
        return build()
    if len(sys.argv) == 3 and sys.argv[1] == "run":
        try:
            return run(pathlib.Path(sys.argv[2]))
        finally:
            stack("stop")
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
