#!/usr/bin/env python3
"""Drives integration_test/device_trial_android_test.dart on a booted emulator.

Usage: android_device_trial.py app-debug.apk OUTPUT_DIR

The app is installed fresh and started once per phase, so the second start
finds only what the first one stored. The test asks for the pictures; this
script takes them. Invented data only.
"""

import pathlib
import shutil
import subprocess
import sys
import time

PACKAGE = "com.mustafakaankocak.lifeos"
ACTIVITY = f"{PACKAGE}/.MainActivity"
DOCUMENTS = "app_flutter"  # getApplicationDocumentsDirectory on Android
STEP_TIMEOUT = 600


def adb(*args, check=True, binary=False):
    # The app's log may hold bytes that are no text: they never end the run.
    text = {} if binary else {"text": True, "errors": "replace"}
    done = subprocess.run(["adb", *args], capture_output=True, **text)
    if check and done.returncode != 0:
        # The reason stands in adb's own words, not only its exit code.
        raise SystemExit(
            f"::error::adb {' '.join(args)} ended with {done.returncode}: "
            f"{done.stderr} {'' if binary else done.stdout}"
        )
    return done.stdout if binary else done.stdout.strip()


def as_app(command):
    """Runs a shell command as the app, inside its own data folder."""
    return adb("shell", f"run-as {PACKAGE} sh -c '{command}'", check=False)


def read(name):
    return as_app(f"cat {DOCUMENTS}/{name} 2>/dev/null")


def screenshot(path):
    path.write_bytes(adb("exec-out", "screencap", "-p", binary=True))


def step(phase, out):
    """One start of the app; returns when it wrote its result."""
    adb("shell", "am", "force-stop", PACKAGE)
    as_app(
        f"mkdir -p {DOCUMENTS} && rm -f {DOCUMENTS}/trial_result "
        f"{DOCUMENTS}/trial_shot && echo {phase} > {DOCUMENTS}/trial_phase"
    )
    if read("trial_phase") != phase:
        raise SystemExit("could not write into the app's folder")
    adb("logcat", "-c", check=False)
    adb("shell", "am", "start", "-W", "-n", ACTIVITY)
    deadline = time.monotonic() + STEP_TIMEOUT
    try:
        while time.monotonic() < deadline:
            shot = read("trial_shot")
            if shot:
                time.sleep(2)
                screenshot(out / f"{shot}.png")
                print(f"     picture {shot}", flush=True)
                as_app(f"rm {DOCUMENTS}/trial_shot")
            result = read("trial_result")
            if result == "PASS":
                print(f"ok   {phase}")
                return True
            if result.startswith("FAIL"):
                print(f"::error::{phase}: {result.splitlines()[0]}")
                print(result)
                return False
            time.sleep(1)
        screenshot(out / f"timeout-{phase}.png")
        print(f"::error::{phase}: no result within {STEP_TIMEOUT} s")
        return False
    finally:
        log = adb("logcat", "-d", "-s", "flutter:*", "AndroidRuntime:E", check=False)
        (out / f"{phase}.log").write_text(log)
        if read("trial_result") != "PASS":
            # The job's own log must say why; the data is invented.
            print(f"--- end of the app log, {phase} ---")
            print("\n".join(log.splitlines()[-150:]))
        adb("shell", "am", "force-stop", PACKAGE)


def main():
    apk, out = sys.argv[1], pathlib.Path(sys.argv[2])
    if shutil.which("adb") is None:
        print("::error::adb is not on the PATH")
        return 1
    out.mkdir(parents=True, exist_ok=True)
    adb("uninstall", PACKAGE, check=False)
    adb("install", "-t", apk)
    # No system dialog may cover the app.
    adb("shell", "pm", "grant", PACKAGE, "android.permission.POST_NOTIFICATIONS")
    # The second phase always runs, so one run shows every fault.
    results = [step(phase, out) for phase in ("main", "restarted")]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
