#!/usr/bin/env python3
"""Screen test of the record search on a booted iPhone simulator.

Usage: ios_record_search_trial.py UDID OUTPUT_DIR

The record search is off in the source. This script turns it on in this copy
only, builds the app with integration_test/record_search_trial_test.dart as its
entry point, puts the source back and starts the app once per language.
Invented data only.
"""

import pathlib
import subprocess
import sys
import time

import ios_device_trial
from ios_device_trial import Failed, Trial, simctl

SWITCH = pathlib.Path("lib/core/search/search_switch.dart")
OFF = "const bool kRecordSearch = false;"
ON = "const bool kRecordSearch = true;"
ENTRY = "integration_test/record_search_trial_test.dart"
APP = "build/ios/iphonesimulator/Runner.app"
LANGUAGES = {"tr": "tr_TR", "en": "en_US"}
# One start asks every question of a language and opens a record: minutes on a
# runner, more than the few seconds of one step of device_trial_test.dart.
ios_device_trial.STEP_TIMEOUT = 600


def build():
    source = SWITCH.read_text(encoding="utf-8")
    if source.count(OFF) != 1:
        raise Failed(f"{SWITCH}: the line of the switch has changed")
    SWITCH.write_text(source.replace(OFF, ON), encoding="utf-8")
    try:
        subprocess.run(
            ["flutter", "build", "ios", "--simulator", "--debug", "--no-pub", "-t", ENTRY],
            check=True,
        )
    finally:
        SWITCH.write_text(source, encoding="utf-8")


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    try:
        build()
    except (Failed, subprocess.CalledProcessError) as error:
        print(f"::error::record search: {error}")
        return 1
    trial = Trial(udid, APP, out.resolve())
    failures = []
    simctl("ui", udid, "appearance", "light")
    # Every language runs, so one run shows every fault.
    for language, locale in LANGUAGES.items():
        started = time.monotonic()
        try:
            trial.fresh_install()
            trial.step(
                f"search-{language}",
                language,
                "-AppleLanguages",
                f"({language})",
                "-AppleLocale",
                locale,
            )
        except (Failed, subprocess.CalledProcessError) as error:
            failures.append(str(error))
        # How far it came and how long it took, also when it gave no result.
        log = out / f"search-{language}.log"
        if log.exists():
            for line in log.read_text(encoding="utf-8", errors="replace").splitlines():
                if "trial: " in line:
                    print(line)
        print(f"{language}: {time.monotonic() - started:.0f} s")
    for line in failures:
        print(f"::error::record search: {line}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
