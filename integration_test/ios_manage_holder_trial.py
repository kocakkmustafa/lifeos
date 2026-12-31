#!/usr/bin/env python3
"""Drives integration_test/manage_holder_test.dart on a booted iPhone simulator.

Usage: ios_manage_holder_trial.py UDID OUTPUT_DIR

Builds the app with that file as its entry point, sets the largest text size
and starts it once per screen and language. Invented data only, no purchase.
"""

import pathlib
import subprocess
import sys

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
    trial = Trial(udid, APP, out.resolve())
    failures = []
    trial.fresh_install()
    simctl("ui", udid, "content_size", "accessibility-extra-extra-extra-large")
    try:
        for language, region in (("tr", "tr_TR"), ("ar", "ar_SA")):
            # Every start runs, so one run shows every fault.
            for screen in ("plus", "premium", "delete"):
                try:
                    trial.step(
                        f"{screen}-{language}",
                        f"{screen}-{language}",
                        "-AppleLanguages",
                        f"({language})",
                        "-AppleLocale",
                        region,
                    )
                except (Failed, subprocess.CalledProcessError) as error:
                    failures.append(str(error))
    finally:
        simctl("ui", udid, "content_size", "large")
    for line in failures:
        print("::error::" + line.replace("\n", " "))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
