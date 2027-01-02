#!/usr/bin/env python3
"""Drives integration_test/mail_link_test.dart on a booted iPhone simulator.

Usage: ios_mail_link_trial.py UDID OUTPUT_DIR

Starts a local stack without Docker (auth and database), builds the app
against it and opens the links of sign-up and password reset in the app's own
link form. No mail is sent: the stack's admin call hands out the token.
Invented accounts only.
"""

import json
import os
import pathlib
import subprocess
import sys
import threading
import time
import urllib.request

import ios_device_trial
from ios_device_trial import BUNDLE, Failed, Trial, simctl

APP = "build/ios/iphonesimulator/Runner.app"
A, B = "trial-a@example.com", "trial-b@example.com"
OLD, NEW = "Sample-pass-1", "Sample-pass-2"
LINKS = {"confirm-a": ("signup", A), "confirm-b": ("signup", B), "reset-a": ("recovery", A)}


def stack(*args):
    env = {**os.environ, "SUPABASE_EXPERIMENTAL_STACK_ENABLED": "1"}
    return subprocess.run(
        ["supabase", *args], check=True, stdout=subprocess.PIPE, text=True, env=env
    ).stdout


class Stack:
    def __init__(self):
        stack("start", "--runtime", "native", "--eager",
              "-x", "realtime,storage,functions,studio,mail,analytics,pooler")
        env = json.loads(stack("status", "--output-format", "json"))["env"]
        self.url, self.key = env["API_URL"], env["PUBLISHABLE_KEY"]
        self.admin = env["SECRET_KEY"]
        self.made = {}

    def post(self, path, key, body):
        request = urllib.request.Request(
            self.url + path,
            json.dumps(body).encode(),
            {"apikey": key, "Authorization": f"Bearer {key}",
             "Content-Type": "application/json"},
        )
        with urllib.request.urlopen(request, timeout=30) as answer:
            return json.load(answer)

    def link(self, name):
        """The same link each time it is asked for, so a used one stays used."""
        if name not in self.made:
            kind, email = LINKS[name]
            body = {"type": kind, "email": email, "password": OLD}
            token = self.post("/auth/v1/admin/generate_link", self.admin, body)
            self.made[name] = (
                "io.supabase.lifeos://login-callback"
                f"?token_hash={token['hashed_token']}&type={kind}"
            )
        return self.made[name]

    def signs_in(self, email, password):
        try:
            self.post("/auth/v1/token?grant_type=password", self.key,
                      {"email": email, "password": password})
        except urllib.error.HTTPError:
            return False
        return True


def open_on_request(udid, documents, server, stop):
    """Opens a link when the running test asks for it."""
    request = documents / "trial_open"
    while not stop.wait(0.5):
        if request.exists():
            time.sleep(1)
            simctl("openurl", udid, server.link(request.read_text()))
            request.unlink()


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    server = Stack()
    subprocess.run(
        ["flutter", "build", "ios", "--simulator", "--debug", "--no-pub",
         "-t", "integration_test/mail_link_test.dart",
         f"--dart-define=SUPABASE_URL={server.url}",
         f"--dart-define=SUPABASE_ANON_KEY={server.key}"],
        check=True,
    )
    # Without this iOS asks before it hands a link to the app.
    simctl("spawn", udid, "defaults", "write",
           "com.apple.launchservices.schemeapproval",
           "com.apple.CoreSimulator.CoreSimulatorBridge-->io.supabase.lifeos",
           "-string", BUNDLE)
    trial = Trial(udid, APP, out.resolve())
    trial.fresh_install()
    documents = trial.data() / "Documents"
    documents.mkdir(parents=True, exist_ok=True)
    (documents / "trial_accounts").write_text(f"{A}\n{B}")
    stop = threading.Event()
    threading.Thread(
        target=open_on_request, args=(udid, documents, server, stop), daemon=True
    ).start()

    def cold(name, phase, link):
        """A step whose start is the link itself, the app not running."""
        def start(*args, **kwargs):
            if args[0] == "launch":
                args = ("openurl", udid, server.link(link))
            return simctl(*args, **kwargs)

        ios_device_trial.simctl = start
        try:
            trial.step(name, phase)
        finally:
            ios_device_trial.simctl = simctl

    english = ("-AppleLanguages", "(en)")
    try:
        trial.step("1-gates", "gates", *english)
        cold("2-confirm-cold", "confirm", "confirm-a")
        trial.step("3-switch", "switch", *english)
        trial.step("4-reset", "reset", *english)
        if not server.signs_in(A, NEW) or server.signs_in(A, OLD):
            raise Failed("the new password is not the one of the link's account")
        if not server.signs_in(B, OLD):
            raise Failed("the other account's password changed")
        cold("5-used-cold", "used", "confirm-a")
    except (Failed, subprocess.CalledProcessError) as error:
        print("::error::" + str(error).replace("\n", " "))
        return 1
    finally:
        stop.set()
        stack("stop")
    return 0


if __name__ == "__main__":
    sys.exit(main())
