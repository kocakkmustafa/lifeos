#!/usr/bin/env python3
"""Drives integration_test/import_trial_android_test.dart on a booted emulator.

Usage: android_import_trial.py app-debug.apk OUTPUT_DIR

Like android_device_trial.py, whose adb helpers it uses. It also puts an
invented Daylio export into the emulator's Downloads and, when the test asks,
chooses it in Android's own file window.
"""

import pathlib
import re
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ElementTree

from android_device_trial import (
    ACTIVITY,
    DOCUMENTS,
    PACKAGE,
    STEP_TIMEOUT,
    adb,
    as_app,
    read,
    screenshot,
)

FILE = "invented-daylio.csv"
EXPORT = """full_date,date,weekday,time,mood,activities,note_title,note
2026-11-04,4 November,Wednesday,21:00,rad,walk,,Invented walk in the sun
2026-11-03,3 November,Tuesday,19:00,good,,,Invented quiet evening
2026-11-03,3 November,Tuesday,08:00,meh,,,
2026-11-02,2 November,Monday,07:30,meh,,,Invented slow morning
not-a-day,?,?,10:00,good,,,
"""
PICK_TIMEOUT = 45
STORAGE_TIMEOUT = 120
DUMP = "/sdcard/trial_window.xml"


def wait_for_storage():
    """Returns once the shell can create a file in Downloads.

    sys.boot_completed can be set before the shared storage takes writes; a
    push then ends with "remote couldn't create file".
    """
    probe = "/sdcard/Download/.trial-probe"
    started = time.monotonic()
    while True:
        done = subprocess.run(
            ["adb", "shell", f"touch {probe} && rm {probe}"],
            capture_output=True,
            text=True,
            errors="replace",
        )
        waited = time.monotonic() - started
        if done.returncode == 0:
            print(f"     storage takes files after {waited:.0f} s", flush=True)
            return
        if waited >= STORAGE_TIMEOUT:
            break
        time.sleep(2)
    # What the emulator says about its storage, for the job's log.
    for command in (
        "getprop ro.build.version.sdk",
        "getprop sys.user.0.ce_available",
        "sm list-volumes all",
        "ls -ld /sdcard /sdcard/Download",
        "id",
    ):
        said = adb("shell", f"{command} 2>&1", check=False)
        print(f"$ {command}\n{said}")
    raise SystemExit(
        f"::error::/sdcard/Download took no file within {STORAGE_TIMEOUT} s: "
        f"{done.stderr.strip() or done.stdout.strip()}"
    )


def window():
    """The nodes on the screen now; none while the screen is not at rest."""
    adb("shell", "rm", "-f", DUMP, check=False)
    adb("shell", "uiautomator", "dump", DUMP, check=False)
    xml = adb("shell", f"cat {DUMP} 2>/dev/null", check=False)
    try:
        return list(ElementTree.fromstring(xml).iter("node"))
    except ElementTree.ParseError:
        return []


def tap(node):
    left, top, right, bottom = map(int, re.findall(r"\d+", node.get("bounds")))
    adb("shell", "input", "tap", str((left + right) // 2), str((top + bottom) // 2))


def window_open():
    """Whether the system's file window still lies on top."""
    focus = adb("shell", "dumpsys window | grep mCurrentFocus", check=False)
    return "documentsui" in focus


def pick(name):
    """Chooses [name] in the system's file window.

    A new file shows under "Recent" at once; else it is looked for under
    "Downloads", through the window's menu.
    """
    deadline = time.monotonic() + PICK_TIMEOUT
    menu_opened = False
    seen = []
    while time.monotonic() < deadline:
        # Only the system's window is read and touched, never the app's.
        nodes = [n for n in window() if "documentsui" in n.get("package", "")]
        seen = [n.get("text") or n.get("content-desc") for n in nodes] or seen
        files = [n for n in nodes if n.get("text") == name]
        menu = [n for n in nodes if n.get("content-desc") == "Show roots"]
        downloads = [n for n in nodes if n.get("text") == "Downloads"]
        if files:
            tap(files[0])
            # A window that is still settling can lose the tap.
            time.sleep(3)
            if not window_open():
                return True
            continue
        if menu_opened and downloads:
            tap(downloads[-1])
            menu_opened = False
        elif menu:
            tap(menu[0])
            menu_opened = True
        time.sleep(1)
    print(f"::error::{name} could not be chosen in the file window")
    print("on the screen: " + " | ".join(t for t in seen if t))
    return False


def step(phase, out):
    """One start of the app; returns when it wrote its result."""
    adb("shell", "am", "force-stop", PACKAGE)
    as_app(
        f"mkdir -p {DOCUMENTS} && rm -f {DOCUMENTS}/trial_result "
        f"{DOCUMENTS}/trial_shot {DOCUMENTS}/trial_pick && "
        f"echo {phase} > {DOCUMENTS}/trial_phase"
    )
    if read("trial_phase") != phase:
        raise SystemExit("could not write into the app's folder")
    adb("logcat", "-c", check=False)
    adb("shell", "am", "start", "-W", "-n", ACTIVITY)
    deadline = time.monotonic() + STEP_TIMEOUT
    picks = 0
    try:
        while time.monotonic() < deadline:
            wanted = read("trial_pick")
            if wanted:
                if not pick(wanted):
                    screenshot(out / f"no-pick-{phase}.png")
                    return False
                picks += 1
                print(f"     chose {wanted} ({picks})", flush=True)
                as_app(f"rm {DOCUMENTS}/trial_pick")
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
    export = out / FILE
    export.write_text(EXPORT)
    wait_for_storage()
    adb("push", str(export), f"/sdcard/Download/{FILE}")
    adb("uninstall", PACKAGE, check=False)
    adb("install", "-t", apk)
    # No system dialog may cover the app.
    adb("shell", "pm", "grant", PACKAGE, "android.permission.POST_NOTIFICATIONS")
    # The second phase always runs, so one run shows every fault.
    results = [step(phase, out) for phase in ("main", "restarted")]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
