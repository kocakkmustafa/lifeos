#!/usr/bin/env python3
"""Screen test of the chat drafts over a stop of the app, on a booted iPhone
simulator.

Usage: ios_draft_stop_trial.py UDID OUTPUT_DIR

Builds the app with integration_test/draft_stop_trial_test.dart as its entry
point, installs it once and starts it once per step. Every step ends with the
app still running; it is then stopped from outside, and the next start finds
only what the app had kept. Invented data only.
"""

import datetime
import pathlib
import subprocess
import sys
import time

from ios_device_trial import Failed, Trial, simctl

ENTRY = "integration_test/draft_stop_trial_test.dart"
APP = "build/ios/iphonesimulator/Runner.app"
# Each step needs what the steps before it left on the phone.
STEPS = (
    "type",
    "back",
    "other",
    "other-again",
    "card",
    "confirm",
    "sign-again",
)
# A line sent and not worked off is offered as a card again only on the day it
# was written (on a later day, with the online AI off, it waits as a note). So
# the step that writes it does not begin this close before midnight.
BEFORE_MIDNIGHT = 600


def keep_to_one_day():
    now = datetime.datetime.now()
    midnight = datetime.datetime.combine(
        now.date() + datetime.timedelta(days=1), datetime.time()
    )
    left = (midnight - now).total_seconds()
    if left < BEFORE_MIDNIGHT:
        print(f"{left:.0f} s before midnight: waiting for the new day", flush=True)
        time.sleep(left + 2)



def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    try:
        subprocess.run(
            ["flutter", "build", "ios", "--simulator", "--debug", "--no-pub", "-t", ENTRY],
            check=True,
        )
        simctl("ui", udid, "appearance", "light")
        trial = Trial(udid, APP, out.resolve())
        trial.fresh_install()
        for number, phase in enumerate(STEPS, 1):
            if phase == "card":
                keep_to_one_day()
            trial.step(
                f"{number}-{phase}",
                phase,
                "-AppleLanguages",
                "(en)",
                "-AppleLocale",
                "en_US",
            )
    except (Failed, subprocess.CalledProcessError) as error:
        print(f"::error::draft stop: {error}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
