#!/usr/bin/env python3
"""Drives integration_test/ritual_trial_test.dart on a booted iPhone simulator.

Usage: ios_ritual_trial.py UDID OUTPUT_DIR

Builds the app twice with that file as its entry point: as released, for the
steps of a guest, and with E2E=true, whose sign-in is the app's own stand-in,
for the steps of an account. Each step is one start of the app; TZ sets the
date and hour the app reads. Invented data only.
"""

import datetime
import math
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


def zone_at(hour, day, now):
    """A POSIX time zone in which it is, at the UTC moment [now], [hour]:00
    on the date [day]. The offset may pass 14 hours; POSIX allows up to 24.
    """
    wanted = datetime.datetime.combine(
        day, datetime.time(hour), datetime.timezone.utc
    )
    # Rounded up: the clock never reads a minute before the wanted hour.
    ahead = math.ceil((wanted - now).total_seconds() / 60)
    hours, minutes = divmod(abs(ahead), 60)
    sign, posix = ("+", "-") if ahead >= 0 else ("-", "+")
    # POSIX counts west of Greenwich as positive.
    return f"<{sign}{hours:02d}{minutes:02d}>{posix}{hours}:{minutes:02d}"


def step(trial, name, phase, hour, day):
    now = datetime.datetime.now(datetime.timezone.utc)
    os.environ["SIMCTL_CHILD_TZ"] = zone_at(hour, day, now)
    trial.step(name, phase, *ENGLISH)


def guest(trial, _, day):
    trial.fresh_install()
    step(trial, "1-guest", "guest-morning", MORNING, day)
    step(trial, "2-guest-restart", "guest-stays-off", MORNING, day)
    step(trial, "3-evening", "guest-evening", EVENING, day)


def account(trial, released, day):
    """An invented account, its erase, and the phone as a guest again."""
    trial.fresh_install()
    step(trial, "4-account", "account", MORNING, day)
    # Installed over it, so the phone keeps what the erase left.
    simctl("install", trial.udid, str(released))
    step(trial, "5-after-erase", "after-erase", MORNING, day)
    step(trial, "6-after-erase-restart", "after-erase-kept", MORNING, day)


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    apps = out.parent / "ritual-apps"
    apps.mkdir(parents=True, exist_ok=True)
    released = build(apps, "released")
    stand_in = build(apps, "stand-in", "--dart-define=E2E=true")
    # One date for every step, whatever hour the run starts at: what the app
    # keeps "for today" in one step is still today's in the next.
    day = datetime.datetime.now(datetime.timezone.utc).date()
    failures = []
    # Both parts always run, so one run shows every fault.
    for part, app in ((guest, released), (account, stand_in)):
        try:
            part(Trial(udid, str(app), out), released, day)
        except (Failed, subprocess.CalledProcessError) as error:
            failures.append(f"{part.__name__}: {error}")
    for line in failures:
        print(f"::error::{line}")
    simctl("uninstall", udid, BUNDLE, check=False)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
