#!/usr/bin/env python3
"""Updates an installed 1.6.1 to the app of this tree on a booted emulator.

Usage: android_update_trial.py build APKS    before the emulator starts
       android_update_trial.py run APKS OUTPUT_DIR

`build` makes three apps against the local stack (`supabase start`): 1.6.1
from its own source with app_update_old.dart as entry point, this tree with
app_update_test.dart, and the same once more with the single store on.
`run` lets a guest and two invented accounts write in 1.6.1, installs the
other two over it and starts one phase at a time; the phases and what they
check are described in app_update_test.dart. Invented data only.
"""

import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request

import android_device_trial
from android_device_trial import DOCUMENTS, PACKAGE, adb, step

ROOT = pathlib.Path(__file__).resolve().parent.parent
RELEASED = "faf7c0d7b6dea006938706adbd4175ebc63acce9"  # the tag v1.6.1-30
SINGLE_STORE = ("LIFEOS_LEGACY_COPY", "LIFEOS_LEGACY_HANDOVER")
PHASES = {
    "old.apk": ("guest", "a", "b", "last"),
    "new.apk": ("first", "again", "b", "guest"),
    "single-store.apk": (
        "enter-a", "store-a", "enter-b", "store-b", "enter-guest", "store-guest",
    ),
}


def sh(*command, cwd=ROOT):
    subprocess.run(command, cwd=cwd, check=True)


def stack():
    """Address and keys of the running local stack."""
    done = subprocess.run(
        ["supabase", "status", "--output-format", "json"],
        cwd=ROOT, check=True, stdout=subprocess.PIPE, text=True,
        env={**os.environ, "SUPABASE_EXPERIMENTAL_STACK_ENABLED": "1"},
    )
    return json.loads(done.stdout)["env"]


def build(apks):
    apks.mkdir(parents=True, exist_ok=True)
    server = stack()

    def apk(tree, entry, name, *switches):
        defines = [
            f"SUPABASE_URL={server['API_URL']}",
            f"SUPABASE_ANON_KEY={server['PUBLISHABLE_KEY']}",
            *(f"{switch}=true" for switch in switches),
        ]
        sh(
            "flutter", "build", "apk", "--debug", "--no-pub",
            "--target-platform", "android-x64", "-t", f"integration_test/{entry}",
            *(f"--dart-define={define}" for define in defines), cwd=tree,
        )
        made = tree / "build/app/outputs/flutter-apk/app-debug.apk"
        shutil.copy(made, apks / name)

    known = ["git", "cat-file", "-e", f"{RELEASED}^{{commit}}"]
    if subprocess.run(known, cwd=ROOT, stderr=subprocess.DEVNULL).returncode:
        sh("git", "fetch", "--no-tags", "--depth", "1", "origin", RELEASED)
    with tempfile.TemporaryDirectory() as place:
        old = pathlib.Path(place) / "released"
        sh("git", "worktree", "add", "--detach", str(old), RELEASED)
        try:
            (old / "integration_test/helpers").mkdir(parents=True, exist_ok=True)
            for name in ("app_update_old.dart", "helpers/app_update.dart"):
                shutil.copy(ROOT / "integration_test" / name,
                            old / "integration_test" / name)
            sh("flutter", "pub", "get", "--enforce-lockfile", cwd=old)
            apk(old, "app_update_old.dart", "old.apk")
        finally:
            sh("git", "worktree", "remove", "--force", str(old))
    apk(ROOT, "app_update_test.dart", "new.apk")
    apk(ROOT, "app_update_test.dart", "single-store.apk", *SINGLE_STORE)


def two_accounts(server):
    """Makes the accounts on the local stack; they are new for every run."""
    people = {"password": "Sample-pass-1"}
    for who in ("a", "b"):
        people[who] = f"trial-{who}-{int(time.time())}@example.com"
        request = urllib.request.Request(
            f"{server['API_URL']}/auth/v1/admin/users",
            json.dumps({
                "email": people[who],
                "password": people["password"],
                "email_confirm": True,
            }).encode(),
            {
                "apikey": server["SECRET_KEY"],
                "Authorization": f"Bearer {server['SECRET_KEY']}",
                "Content-Type": "application/json",
            },
        )
        urllib.request.urlopen(request, timeout=60).close()
    return people


def run(apks, out):
    out.mkdir(parents=True, exist_ok=True)
    # The first start with the single store copies all of the old one.
    android_device_trial.STEP_TIMEOUT = 900
    server = stack()
    people = two_accounts(server)
    # The phone reaches the stack under the same address as this machine.
    port = f"tcp:{urllib.parse.urlsplit(server['API_URL']).port}"
    adb("reverse", port, port)
    adb("uninstall", PACKAGE, check=False)
    for apk, phases in PHASES.items():
        adb("install", "-r", "-t", str(apks / apk))
        if apk == "old.apk":
            # No system dialog may cover the app.
            adb("shell", "pm", "grant", PACKAGE,
                "android.permission.POST_NOTIFICATIONS")
            subprocess.run(
                ["adb", "exec-in", f"run-as {PACKAGE} sh -c "
                 f"'mkdir -p {DOCUMENTS} && cat > {DOCUMENTS}/trial_people'"],
                input=json.dumps(people).encode(), check=True,
            )
        for phase in phases:
            # Every phase stands on the one before it: the first fault ends it.
            if not step(phase, out):
                return 1
    return 0


def main():
    apks = pathlib.Path(sys.argv[2]).resolve()
    if sys.argv[1] == "build":
        return build(apks)
    return run(apks, pathlib.Path(sys.argv[3]))


if __name__ == "__main__":
    sys.exit(main())
