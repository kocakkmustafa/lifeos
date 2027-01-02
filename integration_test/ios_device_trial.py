#!/usr/bin/env python3
"""Drives integration_test/device_trial_test.dart on a booted iPhone simulator.

Usage: ios_device_trial.py UDID Runner.app OUTPUT_DIR

The app is started once per step. Between the steps this script places files,
changes the appearance and the language, takes the pictures and, for the
reminder, reads what iOS holds in the app's preferences. Invented data only.
"""

import pathlib
import plistlib
import subprocess
import sys
import time

BUNDLE = "com.mustafakaankocak.lifeos"
ROUTINE_NAME = "Zzqx Trial Routine"
STEP_TIMEOUT = 240


def simctl(*args, check=True):
    return subprocess.run(
        ["xcrun", "simctl", *args], check=check, capture_output=True, text=True
    ).stdout.strip()


class Failed(Exception):
    pass


class Trial:
    def __init__(self, udid, app, out):
        self.udid, self.app, self.out = udid, app, out

    def fresh_install(self):
        simctl("uninstall", self.udid, BUNDLE, check=False)
        simctl("install", self.udid, self.app)

    def data(self):
        return pathlib.Path(
            simctl("get_app_container", self.udid, BUNDLE, "data")
        )

    def step(self, name, phase, *launch_args):
        """One start of the app; returns when it wrote its result."""
        documents = self.data() / "Documents"
        documents.mkdir(parents=True, exist_ok=True)
        (documents / "trial_phase").write_text(phase)
        result, shot = documents / "trial_result", documents / "trial_shot"
        result.unlink(missing_ok=True)
        shot.unlink(missing_ok=True)
        log = self.out / f"{name}.log"
        simctl(
            "launch",
            "--terminate-running-process",
            f"--stdout={log}",
            f"--stderr={log}",
            self.udid,
            BUNDLE,
            *launch_args,
        )
        deadline = time.monotonic() + STEP_TIMEOUT
        try:
            while time.monotonic() < deadline:
                if shot.exists():
                    time.sleep(2)
                    picture = self.out / f"{name}-{shot.read_text()}.png"
                    simctl("io", self.udid, "screenshot", str(picture))
                    shot.unlink()
                if result.exists():
                    text = result.read_text()
                    if text == "PASS":
                        print(f"ok   {name}")
                        return
                    if text.startswith("FAIL"):
                        raise Failed(f"{name}: {text}")
                time.sleep(0.5)
            simctl(
                "io", self.udid, "screenshot", str(self.out / f"{name}-timeout.png")
            )
            raise Failed(f"{name}: no result within {STEP_TIMEOUT} s")
        finally:
            simctl("terminate", self.udid, BUNDLE, check=False)


def banner(trial):
    """A file in the old backup folder: the banner, and "Keep for now"."""
    trial.fresh_install()
    folder = trial.data() / "Documents" / "lifeos_backups"
    folder.mkdir(parents=True)
    (folder / "sample.json").write_text('{"sample": "invented"}')
    english = ("-AppleLanguages", "(en)", "-AppleLocale", "en_US")
    arabic = ("-AppleLanguages", "(ar)", "-AppleLocale", "ar_SA")
    try:
        simctl("ui", trial.udid, "appearance", "light")
        trial.step("1-light", "banner", *english)
        simctl("ui", trial.udid, "appearance", "dark")
        trial.step("2-dark", "banner", *english)
        simctl("ui", trial.udid, "appearance", "light")
        trial.step("3-arabic", "banner", *arabic)
        trial.step("4-keep", "keep", *english)
        trial.step("5-new-start", "kept", *english)
    finally:
        simctl("ui", trial.udid, "appearance", "light")
    if not (folder / "sample.json").exists():
        raise Failed("the old backup file is gone: nothing may delete it")


def reminder(trial):
    """With the app closed, the preferences hold the reminder, not the name."""
    trial.fresh_install()
    trial.step("6-reminder", "reminder", "-AppleLanguages", "(en)")
    folder = trial.data() / "Library" / "Preferences"
    texts = []
    for path in sorted(folder.rglob("*")):
        if not path.is_file():
            continue
        try:
            text = repr(plistlib.loads(path.read_bytes()))
        except Exception:  # not a property list: search its bytes
            text = path.read_bytes().decode("utf-8", "replace")
        texts.append((path.name, text))
    print("preference files:", ", ".join(name for name, _ in texts))
    named = [name for name, text in texts if ROUTINE_NAME in text]
    if named:
        raise Failed(f"the routine's name stands in: {', '.join(named)}")
    held = [
        name
        for name, text in texts
        if name.startswith("group.awn.") and "lifeos_routines" in text
    ]
    if not held:
        raise Failed("no planned reminder found in the preferences")
    print("ok   the reminder is held in:", ", ".join(held))


def done(trial):
    """"Done" pressed on a reminder while the app is closed is logged."""
    uitest = ["xcodebuild", "-workspace", "ios/Runner.xcworkspace"]
    uitest += ["-scheme", "RunnerUITests", "-configuration", "Debug"]
    uitest += ["-destination", f"id={trial.udid}"]
    uitest += ["-derivedDataPath", str(trial.out / "derived")]
    subprocess.run([*uitest, "build-for-testing", "-quiet"], check=True)
    trial.app = next((trial.out / "derived").glob("Build/Products/*/Runner.app"))
    trial.fresh_install()
    documents = trial.data() / "Documents"
    documents.mkdir(parents=True, exist_ok=True)
    (documents / "trial_phase").write_text("done-plan")
    result = trial.out / "done.xcresult"
    press = subprocess.run(
        [*uitest, "test-without-building", "-resultBundlePath", str(result)]
    )
    subprocess.run(
        ["xcrun", "xcresulttool", "export", "attachments", "--path", str(result),
         "--output-path", str(trial.out / "done-pictures")],
        check=False,
    )
    planned = trial.data() / "Documents" / "trial_result"
    print("planning:", planned.read_text() if planned.exists() else "no result")
    if press.returncode:
        raise Failed("the reminder could not be pressed")
    trial.step("7-done-logged", "done-check", "-AppleLanguages", "(en)")


def main():
    udid, app, out = sys.argv[1], sys.argv[2], pathlib.Path(sys.argv[3])
    out.mkdir(parents=True, exist_ok=True)
    trial = Trial(udid, app, out.resolve())
    failures = []
    # Both parts always run, so one run shows every fault.
    parts = (done,) if sys.argv[4:] == ["done"] else (banner, reminder)
    for part in parts:
        try:
            part(trial)
        except (Failed, subprocess.CalledProcessError) as error:
            failures.append(f"{part.__name__}: {error}")
    for line in failures:
        print(f"::error::{line}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
