#!/usr/bin/env python3
"""Crash reports of the app on a booted iPhone simulator, with real crashes.

Usage: ios_crash_trial.py UDID OUTPUT_DIR

Builds the app with integration_test/crash_report_trial_test.dart as its entry
point and an address that leads nowhere, so every report stays in the app's
folder and can be read there. The app ends with an uncaught exception that
carries an invented text. With crash reports allowed the next start makes one
report with type and stack and without the text; never allowed, or taken back,
there is none. Invented data only.
"""

import json
import os
import pathlib
import subprocess
import sys
import time

from ios_device_trial import BUNDLE, Failed, Trial, simctl

ENTRY = "integration_test/crash_report_trial_test.dart"
APP = "build/ios/iphonesimulator/Runner.app"
ADDRESS = "https://public@sentry.invalid/1"
CRASH_TYPE = "InventedCrash"
DART_TYPE = "InventedDartError"
SEEDED = b"seeded"
ENGLISH = ("-AppleLanguages", "(en)", "-AppleLocale", "en_US")
CRASH_TIMEOUT = 240


def build():
    subprocess.run(
        [
            "flutter", "build", "ios", "--simulator", "--debug", "--no-pub",
            "-t", ENTRY, f"--dart-define=SENTRY_DSN={ADDRESS}",
        ],
        check=True,
    )


def read_envelope(data):
    """The items of one waiting report: (type, payload)."""
    items = []
    _, _, rest = data.partition(b"\n")
    while rest.strip():
        line, _, rest = rest.partition(b"\n")
        if not line.strip():
            continue
        header = json.loads(line)
        length = header.get("length")
        if length is None:
            payload, _, rest = rest.partition(b"\n")
        else:
            payload, rest = rest[:length], rest[length:].removeprefix(b"\n")
        items.append((header.get("type"), payload))
    return items


def waiting(caches):
    """Every report that waits to be sent: [(file, bytes, items)]."""
    found = []
    for path in sorted(caches.glob("io.sentry/*/envelopes/*")):
        data = path.read_bytes()
        found.append((path, data, read_envelope(data)))
    return found


def raw_reports(caches):
    """What the crash handler wrote while the app ended; never sent as it is."""
    return sorted(caches.glob("SentryCrash/*/Reports/*.json"))


def crash(trial, phase):
    """One start of the app that ends with the crash."""
    documents = trial.data() / "Documents"
    documents.mkdir(parents=True, exist_ok=True)
    (documents / "trial_phase").write_text(phase)
    result, marker = documents / "trial_result", documents / "trial_crash"
    result.unlink(missing_ok=True)
    marker.unlink(missing_ok=True)
    log = trial.out / f"{phase}.log"
    answer = simctl(
        "launch", "--terminate-running-process", f"--stdout={log}",
        f"--stderr={log}", trial.udid, BUNDLE, *ENGLISH,
    )
    pid = int(answer.rsplit(":", 1)[1])
    deadline = time.monotonic() + CRASH_TIMEOUT
    while time.monotonic() < deadline:
        if result.exists() and result.read_text().startswith("FAIL"):
            raise Failed(f"{phase}: {result.read_text()}")
        # An app of the simulator is a process of this machine.
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            if not marker.exists():
                raise Failed(f"{phase}: the app ended before its crash")
            print(f"ok   {phase}: the app ended")
            return
        time.sleep(0.5)
    simctl("io", trial.udid, "screenshot", str(trial.out / f"{phase}-timeout.png"))
    raise Failed(f"{phase}: no crash within {CRASH_TIMEOUT} s")


def types(event):
    return [e.get("type") for e in event.get("exception", {}).get("values", [])]


def events_of(reports):
    return [
        json.loads(payload)
        for _, _, items in reports
        for kind, payload in items
        if kind == "event"
    ]


def check_reports(reports):
    """One report of the crash, one of Dart; type and stack, no text."""
    events = events_of(reports)
    texts = [path.name for path, data, _ in reports if SEEDED in data]
    if texts:
        raise Failed(f"allowed: the invented text stands in {', '.join(texts)}")

    print("reports:", [types(event) for event in events])
    crashes = [event for event in events if CRASH_TYPE in types(event)]
    if len(crashes) != 1:
        raise Failed(f"allowed: {len(crashes)} reports of the crash, 1 expected")
    event = crashes[0]
    error = event["exception"]["values"][0]
    frames = error.get("stacktrace", {}).get("frames", [])
    if not any(frame.get("instruction_addr") for frame in frames):
        raise Failed("allowed: the report of the crash has no stack")
    if not event.get("debug_meta", {}).get("images"):
        raise Failed("allowed: the report does not name the binaries of its stack")
    if event.get("level") != "fatal":
        raise Failed(f"allowed: level {event.get('level')}, fatal expected")
    extra = {
        "user", "tags", "extra", "contexts", "message", "request", "logger",
        "server_name", "transaction", "fingerprint", "modules",
    } & event.keys()
    if extra or error.get("value"):
        raise Failed(f"allowed: the report holds more: {sorted(extra)}, {error.get('value')!r}")
    if error["stacktrace"].get("registers"):
        raise Failed("allowed: the report holds registers")
    print(f"ok   the report of the crash: {len(frames)} places in the stack, no text")
    dart = [event for event in events if DART_TYPE in types(event)]
    if len(dart) != 1:
        raise Failed(f"allowed: {len(dart)} reports of the Dart error, 1 expected")
    print("ok   the report of the Dart error")


def allowed(trial):
    trial.fresh_install()
    crash(trial, "allowed-crash")
    caches = trial.data() / "Library" / "Caches"
    raw = raw_reports(caches)
    if len(raw) != 1:
        raise Failed(f"allowed: the handler wrote {len(raw)} files, 1 expected")
    # Else the check after the next start would show nothing.
    if SEEDED not in raw[0].read_bytes():
        raise Failed("allowed: the crash did not carry the invented text")
    trial.step("allowed-after", "allowed-after", *ENGLISH)
    caches = trial.data() / "Library" / "Caches"
    reports = waiting(caches)
    for number, (_, data, _) in enumerate(reports, 1):
        (trial.out / f"allowed-report-{number}.txt").write_bytes(data)
    if raw_reports(caches):
        raise Failed("allowed: the file of the handler is still there")
    check_reports(reports)


def off(trial, phase):
    trial.fresh_install()
    crash(trial, phase)
    trial.step(f"{phase}-after", "off-after", *ENGLISH)
    caches = trial.data() / "Library" / "Caches"
    reports = waiting(caches)
    made = [types(event) for event in events_of(reports) if CRASH_TYPE in types(event)]
    if raw_reports(caches) or made or any(SEEDED in data for _, data, _ in reports):
        raise Failed(f"{phase}: a report of the crash was made")
    # Never asked: the app keeps nothing at all that could be sent.
    if phase == "never-crash" and reports:
        raise Failed(f"{phase}: {len(reports)} reports wait to be sent")
    print(f"ok   {phase}: no report")


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    try:
        build()
    except subprocess.CalledProcessError as error:
        print(f"::error::crash reports: {error}")
        return 1
    trial = Trial(udid, APP, out.resolve())
    failures = []
    # Every part runs, so one run shows every fault.
    for part in (
        lambda: allowed(trial),
        lambda: off(trial, "never-crash"),
        lambda: off(trial, "withdrawn-crash"),
    ):
        try:
            part()
        except (Failed, subprocess.CalledProcessError, ValueError, KeyError) as error:
            failures.append(f"{type(error).__name__}: {error}")
    for line in failures:
        print(f"::error::crash reports: {line}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
