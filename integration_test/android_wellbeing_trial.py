#!/usr/bin/env python3
"""Drives integration_test/wellbeing_trial_android_test.dart.

Usage: android_wellbeing_trial.py build
       android_wellbeing_trial.py run OUTPUT_DIR

`build` starts a local stack without Docker and builds the app against it;
`run` needs that and a booted emulator. The app is installed fresh and started
once per phase, so a later start finds only what the earlier ones stored.
Invented accounts and records only; no mail is sent.
"""

import json
import os
import pathlib
import shutil
import subprocess
import sys
import urllib.request

import android_device_trial as device

APK = "build/app/outputs/flutter-apk/app-debug.apk"
ACCOUNTS = ("trial-first@example.com", "trial-wellbeing@example.com")
PASSWORD = "Sample-pass-1"
# Each phase is a start of its own, so a later one finds only what was stored.
PHASES = ("guest", "guest-restarted", "account", "account-restarted")


def stack(*args):
    env = {**os.environ, "SUPABASE_EXPERIMENTAL_STACK_ENABLED": "1"}
    return subprocess.run(
        ["supabase", *args], check=True, stdout=subprocess.PIPE, text=True, env=env
    ).stdout


def settings():
    return json.loads(stack("status", "--output-format", "json"))["env"]


def create(env, email):
    request = urllib.request.Request(
        f"{env['API_URL']}/auth/v1/admin/users",
        json.dumps({"email": email, "password": PASSWORD,
                    "email_confirm": True}).encode(),
        {"apikey": env["SECRET_KEY"],
         "Authorization": f"Bearer {env['SECRET_KEY']}",
         "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(request, timeout=30):
        pass


def build():
    stack("start", "--runtime", "native", "--eager",
          "-x", "realtime,storage,studio,mail,analytics,pooler")
    env = settings()
    subprocess.run(
        ["flutter", "build", "apk", "--debug", "--no-pub",
         "-t", "integration_test/wellbeing_trial_android_test.dart",
         f"--dart-define=SUPABASE_URL={env['API_URL']}",
         f"--dart-define=SUPABASE_ANON_KEY={env['PUBLISHABLE_KEY']}"],
        check=True,
    )


def run(out):
    out.mkdir(parents=True, exist_ok=True)
    env = settings()
    for email in ACCOUNTS:
        create(env, email)
    device.adb("uninstall", device.PACKAGE, check=False)
    device.adb("install", "-t", APK)
    # No system dialog may cover the app.
    device.adb("shell", "pm", "grant", device.PACKAGE,
               "android.permission.POST_NOTIFICATIONS")
    # The app's own address of the server leads to this machine.
    port = env["API_URL"].rsplit(":", 1)[1]
    device.adb("reverse", f"tcp:{port}", f"tcp:{port}")
    right = True
    for phase in PHASES:
        passed = device.step(phase, out)
        log = out / f"{phase}.log"
        # What was seen, as text: the pictures cannot be read in the log.
        if log.exists():
            for line in log.read_text(errors="replace").splitlines():
                if "trial: " in line:
                    print("     " + line[line.index("trial: "):])
        right = right and passed
        # A later start has nothing to look at without the earlier records.
        if not passed and not phase.endswith("restarted"):
            break
    return 0 if right else 1


def main():
    if shutil.which("supabase") is None:
        print("::error::supabase is not on the PATH")
        return 1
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
