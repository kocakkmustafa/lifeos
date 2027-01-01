#!/usr/bin/env python3
"""Drives integration_test/language_walk_android_test.dart on an emulator.

Usage: android_language_walk.py app-debug.apk OUTPUT_DIR

The app is installed fresh with Android's font size at its largest step and
started several times, a few languages each, so that every start ends well
within the time one start may take. The test asks for the pictures; the helpers of
android_device_trial.py take them. Invented data only.
"""

import pathlib
import shutil
import sys

import android_device_trial as trial

# The largest step of Android's own font size setting (Android 14 and later).
LARGEST_FONT = "2.0"
# The same count as _starts in language_walk_android_test.dart.
STARTS = 5


def main():
    apk, out = sys.argv[1], pathlib.Path(sys.argv[2])
    if shutil.which("adb") is None:
        print("::error::adb is not on the PATH")
        return 1
    out.mkdir(parents=True, exist_ok=True)
    trial.adb("uninstall", trial.PACKAGE, check=False)
    trial.adb("install", "-t", apk)
    # No system dialog may cover the app.
    trial.adb("shell", "pm", "grant", trial.PACKAGE,
              "android.permission.POST_NOTIFICATIONS")
    trial.adb("shell", "settings", "put", "system", "font_scale", LARGEST_FONT)
    # Every start runs, so one run shows every fault.
    results = [trial.step(f"walk{n}", out) for n in range(1, STARTS + 1)]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
