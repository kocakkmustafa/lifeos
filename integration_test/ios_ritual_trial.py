#!/usr/bin/env python3
"""Drives integration_test/ritual_trial_test.dart on a booted iPhone simulator.

Usage: ios_ritual_trial.py UDID OUTPUT_DIR

Builds the app twice with that file as its entry point: as released, for the
steps of a guest, and with E2E=true, whose sign-in is the app's own stand-in,
for the steps of an account. Each step is one start of the app; TZ sets the
hour the app reads. Invented data only.
"""

import datetime
import os
import pathlib
import shutil
import subprocess
import sys

from ios_device_trial import BUNDLE, Failed, Trial, simctl

TARGET = "integration_test/ritual_trial_test.dart"
BUILT = pathlib.Path("build/ios/iphonesimulator/Runner.app")
MORNING, EVENING = 9, 20
ENGLISH = ("-AppleLanguages", "(en)", "-AppleLocale", "en_US")


def build(out, name, *defines):
    subprocess.run(
        ["flutter", "build", "ios", "--simulator", "--debug", "--no-pub",
         "-t", TARGET, *defines],
        check=True,
    )
    kept = out / f"{name}.app"
    shutil.rmtree(kept, ignore_errors=True)
    shutil.copytree(BUILT, kept, symlinks=True)
    return kept


def zone_at(hour):
    """A POSIX time zone in which it is now [hour] o'clock."""
    now = datetime.datetime.now(datetime.timezone.utc)
    ahead = (hour - now.hour + 11) % 24 - 11
    # POSIX counts west of Greenwich as positive.
    return f"<{ahead:+03d}>{-ahead}"


def step(trial, name, phase, hour):
    os.environ["SIMCTL_CHILD_TZ"] = zone_at(hour)
    trial.step(name, phase, *ENGLISH)


def guest(trial, _):
    trial.fresh_install()
    step(trial, "1-guest", "guest-morning", MORNING)
    step(trial, "2-guest-restart", "guest-stays-off", MORNING)
    step(trial, "3-evening", "guest-evening", EVENING)


def account(trial, released):
    """An invented account, its erase, and the phone as a guest again."""
    trial.fresh_install()
    step(trial, "4-account", "account", MORNING)
    # Installed over it, so the phone keeps what the erase left.
    simctl("install", trial.udid, str(released))
    step(trial, "5-after-erase", "after-erase", MORNING)
    step(trial, "6-after-erase-restart", "after-erase-kept", MORNING)


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    apps = out.parent / "ritual-apps"
    apps.mkdir(parents=True, exist_ok=True)
    released = build(apps, "released")
    stand_in = build(apps, "stand-in", "--dart-define=E2E=true")
    failures = []
    # Both parts always run, so one run shows every fault.
    for part, app in ((guest, released), (account, stand_in)):
        try:
            part(Trial(udid, str(app), out), released)
        except (Failed, subprocess.CalledProcessError) as error:
            failures.append(f"{part.__name__}: {error}")
    for line in failures:
        print(f"::error::{line}")
    simctl("uninstall", udid, BUNDLE, check=False)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
