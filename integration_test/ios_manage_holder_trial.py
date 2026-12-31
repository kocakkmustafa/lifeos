#!/usr/bin/env python3
"""Drives integration_test/manage_holder_test.dart on a booted iPhone simulator.

Usage: ios_manage_holder_trial.py UDID OUTPUT_DIR

Builds the app with that file as its entry point, sets the largest text size
and starts it once. Invented data only, no purchase.
"""

import pathlib
import subprocess
import sys

import ios_device_trial
from ios_device_trial import Failed, Trial, simctl

APP = "build/ios/iphonesimulator/Runner.app"


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["flutter", "build", "ios", "--simulator", "--debug", "--no-pub",
         "-t", "integration_test/manage_holder_test.dart"],
        check=True,
    )
    # One start looks at every screen and takes many pictures.
    ios_device_trial.STEP_TIMEOUT = 600
    trial = Trial(udid, APP, out.resolve())
    trial.fresh_install()
    simctl("ui", udid, "content_size", "accessibility-extra-extra-extra-large")
    try:
        trial.step("manage-holder", "all", "-AppleLanguages", "(en)")
    except (Failed, subprocess.CalledProcessError) as error:
        print("::error::" + str(error).replace("\n", " "))
        return 1
    finally:
        simctl("ui", udid, "content_size", "large")
    return 0


if __name__ == "__main__":
    sys.exit(main())
