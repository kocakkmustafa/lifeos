#!/usr/bin/env python3
"""Drives integration_test/course_trial_android_test.dart on a booted emulator.

Usage: android_course_trial.py app-debug.apk OUTPUT_DIR

Like android_device_trial.py, whose steps it uses: the app is installed fresh
and started once per phase. What each screen held is printed into the job's
log. The emulator's clock is set to noon first: the records are "today's", so
every phase has to run on one day and in one week. Invented data only.
"""

import pathlib
import shutil
import sys

from android_device_trial import PACKAGE, adb, step

# Each phase after the first finds only what the ones before it stored.
PHASES = ("undo", "record", "course", "last")


def set_noon():
    """Sets the emulator to 12:00 of its own day; returns that day."""
    adb("root")  # Setting the clock needs it; these system images allow it.
    adb("wait-for-device")
    # Else the network's time may come back in the middle of the walk.
    adb("shell", "settings", "put", "global", "auto_time", "0")
    day = adb("shell", "date +%Y-%m-%d")
    year, month, date = day.split("-")
    adb("shell", f"date {month}{date}1200{year}.00")
    now = adb("shell", "date '+%Y-%m-%d %H'")
    if now != f"{day} 12":
        raise SystemExit(f"::error::the clock could not be set to noon: {now}")
    print(f"trial: emulator clock set to {day} 12:00")
    return day


def main():
    apk, out = sys.argv[1], pathlib.Path(sys.argv[2])
    if shutil.which("adb") is None:
        print("::error::adb is not on the PATH")
        return 1
    out.mkdir(parents=True, exist_ok=True)
    day = set_noon()
    adb("uninstall", PACKAGE, check=False)
    adb("install", "-t", apk)
    # No system dialog may cover the app.
    adb("shell", "pm", "grant", PACKAGE, "android.permission.POST_NOTIFICATIONS")
    results = []
    # Every phase runs, so one run shows as much as it can.
    for phase in PHASES:
        results.append(step(phase, out))
        log = out / f"{phase}.log"
        for line in log.read_text(errors="replace").splitlines():
            if "trial: " in line:
                print(line[line.index("trial: ") :])
    after = adb("shell", "date +%Y-%m-%d")
    if after != day:
        print(f"::error::the day changed during the walk: {day}, then {after}")
        return 1
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
