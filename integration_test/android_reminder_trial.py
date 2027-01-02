#!/usr/bin/env python3
"""Drives integration_test/reminder_trial_android_test.dart on an emulator.

Usage: android_reminder_trial.py app-debug.apk OUTPUT_DIR

What a planned reminder holds and shows (L2-026): with the app closed the
script reads the app's databases and preferences, waits for the reminder,
reads it from the system and from the screen, swipes one away, taps the other,
reads the lists again, and last looks at the plan after the language changed.
No routine name and no observation may be anywhere. Invented data only.
"""

import io
import json
import os
import pathlib
import re
import shutil
import sqlite3
import subprocess
import sys
import tarfile
import tempfile
import time
import xml.etree.ElementTree as ElementTree

PACKAGE = "com.mustafakaankocak.lifeos"
ACTIVITY = f"{PACKAGE}/.MainActivity"
DOCUMENTS = "app_flutter"  # getApplicationDocumentsDirectory on Android
CHANNEL = "lifeos_routines"
# What must be nowhere: a routine's name and the observation.
SECRET_WORDS = ("ZZ sample", "ZZ observation")
STEP_TIMEOUT = 600
# Minutes between planning and the reminder; a slow emulator needs more.
AHEAD = int(os.environ.get("TRIAL_AHEAD", "5"))
# The system may hold a reminder back for ten minutes after its time.
ARRIVAL_TIMEOUT = (AHEAD + 13) * 60
ROOT = pathlib.Path(__file__).resolve().parent.parent


class Failed(Exception):
    pass


# What was found wrong with a text; the run goes on, so that one run shows
# every place, and ends red.
FAULTS = []


def noted_fault(line):
    print(f"::error::{line.splitlines()[0]}", flush=True)
    FAULTS.append(line)


def noting(check, *args):
    try:
        check(*args)
    except Failed as error:
        noted_fault(str(error))


def texts(language):
    arb = json.loads((ROOT / f"lib/l10n/app_{language}.arb").read_text("utf-8"))
    note = arb["mentorNoticeBody"]
    bodies = [arb[f"routineReminderBody{v}"] for v in ("Calm", "Tough", "Stoic")]
    return {
        "title": arb["routineReminderTitle"],
        "bodies": bodies + [f"{body}\n{note}" for body in bodies],
        "note": note,
        "done": arb["routineReminderActionDone"],
    }


def adb(*args, check=True, binary=False):
    # The app's log may hold bytes that are no text: they never end the run.
    text = {} if binary else {"text": True, "errors": "replace"}
    done = subprocess.run(["adb", *args], capture_output=True, **text)
    if check and done.returncode != 0:
        raise Failed(
            f"adb {' '.join(args)} ended with {done.returncode}: {done.stderr}"
        )
    return done.stdout if binary else done.stdout.strip()


def as_app(command):
    """Runs a shell command as the app, inside its own data folder."""
    return adb("shell", f"run-as {PACKAGE} sh -c '{command}'", check=False)


def running():
    return bool(adb("shell", "pidof", PACKAGE, check=False))


def home():
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(3)


def close_app():
    """Closed, as by the system: a force stop would also drop the alarms."""
    home()
    for _ in range(20):
        adb("shell", "am", "kill", PACKAGE)
        time.sleep(1)
        if not running():
            return
    raise Failed("the app could not be closed")


def screenshot(out, name):
    (out / f"{name}.png").write_bytes(
        adb("exec-out", "screencap", "-p", binary=True)
    )
    print(f"     picture {name}", flush=True)


def step(phase, out, name=None):
    """One start of the app; returns what it said when it passed."""
    name = name or phase
    adb("shell", "am", "force-stop", PACKAGE)
    tell(phase)
    adb("shell", "am", "start", "-W", "-n", ACTIVITY)
    return answer(out, name)


def tell(phase):
    """Writes what the next start of the app has to do."""
    as_app(
        f"mkdir -p {DOCUMENTS} && rm -f {DOCUMENTS}/trial_result "
        f"&& echo {phase} > {DOCUMENTS}/trial_phase"
    )
    if as_app(f"cat {DOCUMENTS}/trial_phase") != phase:
        raise Failed("could not write into the app's folder")
    adb("logcat", "-c", check=False)


def answer(out, name):
    """Waits until the started app has done its phase; returns what it said."""
    deadline = time.monotonic() + STEP_TIMEOUT
    result = ""
    try:
        while time.monotonic() < deadline:
            result = as_app(f"cat {DOCUMENTS}/trial_result 2>/dev/null")
            if result.startswith("PASS"):
                print(f"ok   {name}", flush=True)
                return result[4:].strip()
            if result.startswith("FAIL"):
                raise Failed(f"{name}: {result}")
            time.sleep(1)
        screenshot(out, f"timeout-{name}")
        raise Failed(f"{name}: no result within {STEP_TIMEOUT} s")
    finally:
        log = adb("logcat", "-d", "-s", "flutter:*", "AndroidRuntime:E", check=False)
        (out / f"{name}.log").write_text(log)
        if not result.startswith("PASS"):
            # The job's own log must say why; the data is invented.
            print(f"--- end of the app log, {name} ---")
            print("\n".join(log.splitlines()[-150:]))


# ── What the phone holds ─────────────────────────────────────────────


class Stored:
    """The app's databases and preferences, copied off the emulator."""

    FOLDERS = ("databases", "shared_prefs")

    def __init__(self, out, name):
        self.folder = pathlib.Path(tempfile.mkdtemp(dir=out, prefix=f"{name}-"))
        packed = adb(
            "exec-out",
            f"run-as {PACKAGE} tar -cf - {' '.join(self.FOLDERS)}",
            binary=True,
        )
        with tarfile.open(fileobj=io.BytesIO(packed)) as tar:
            tar.extractall(self.folder, filter="data")
        self.files = sorted(p for p in self.folder.rglob("*") if p.is_file())
        print(f"     stored, {name}:")
        for path in self.files:
            print(f"       {self.short(path)}  {path.stat().st_size} bytes")

    def short(self, path):
        return path.relative_to(self.folder).as_posix()

    def holding(self, word):
        """The files that hold [word], write-ahead and journal files too."""
        forms = (word.encode("utf-8"), word.encode("utf-16-le"))
        return [
            self.short(path)
            for path in self.files
            if any(form in path.read_bytes() for form in forms)
        ]

    def rows(self, database, query, values=()):
        """Reads a copy of one database, its write-ahead file included."""
        path = self.folder / "databases" / database
        if not path.exists():
            return []
        with tempfile.TemporaryDirectory() as copy:
            for part in path.parent.glob(f"{database}*"):
                shutil.copy(part, copy)
            connection = sqlite3.connect(pathlib.Path(copy) / database)
            try:
                return connection.execute(query, values).fetchall()
            except sqlite3.OperationalError as error:
                if "no such table" in str(error):
                    return []
                raise
            finally:
                connection.close()

    def planned(self):
        """Notice number to content of the planned reminders."""
        return {
            number: json.loads(content)
            for number, content in self.rows(
                "AwesomeSchedules.db",
                "SELECT id, content FROM schedules WHERE channel_key = ?",
                (CHANNEL,),
            )
        }

    def listed(self):
        """The package's lists of created, shown and swiped away notices."""
        return self.rows(
            "AwesomePrimitivesDB.db",
            "SELECT tag, key FROM string_prefs "
            "WHERE tag IN ('created', 'displayed', 'dismissed')",
        )


def nothing_secret(stored, when):
    for word in SECRET_WORDS:
        found = stored.holding(word)
        if found:
            raise Failed(f"{when}: '{word}' stands in {', '.join(found)}")
    print(f"ok   {when}: no name and no observation in what the phone holds")


def check_planned(stored, ids, language, when):
    """The two planned reminders are there and hold only the fixed texts."""
    wanted = texts(language)
    planned = stored.planned()
    missing = [number for number in ids if number not in planned]
    if missing:
        raise Failed(f"{when}: no planned reminder held for {missing}")
    noted = 0
    for number in ids:
        held = json.dumps(planned[number], ensure_ascii=False)
        content = planned[number].get("content", {})
        title, body = content.get("title"), content.get("body")
        labels = [b.get("label") for b in planned[number].get("actionButtons") or []]
        print(f"     {when}, planned: {title!r} / {body!r} / {labels}")
        if title != wanted["title"] or body not in wanted["bodies"]:
            raise Failed(f"{when}: not the neutral text: {held}")
        if labels != [wanted["done"]]:
            raise Failed(f"{when}: not the neutral button: {labels}")
        noted += wanted["note"] in body
    if noted != 1:
        raise Failed(f"{when}: the mentor's note is in {noted} reminders, not 1")


# ── What the system shows ────────────────────────────────────────────


def notices():
    """The system's records of the app's notices, and the whole dump."""
    dump = adb("shell", "dumpsys", "notification", "--noredact")
    records = []
    for block in re.split(r"\n(?=\s*NotificationRecord\()", dump):
        head = block.lstrip().split("\n", 1)[0]
        if not head.startswith("NotificationRecord(") or f"pkg={PACKAGE}" not in head:
            continue
        number = re.search(r"\bid=(-?\d+)", head)
        records.append((int(number.group(1)) if number else None, block))
    return records, dump


def posted(ids):
    return {number: block for number, block in notices()[0] if number in ids}


def screen():
    """The texts on the screen with their places."""
    for _ in range(10):
        adb("shell", "rm", "-f", "/sdcard/trial.xml", check=False)
        adb("shell", "uiautomator", "dump", "/sdcard/trial.xml", check=False)
        dump = adb("exec-out", "cat", "/sdcard/trial.xml", check=False)
        if "<hierarchy" in dump:
            break
        time.sleep(2)
    else:
        raise Failed("the screen could not be read")
    found = []
    for node in ElementTree.fromstring(dump[dump.index("<?xml") :]).iter("node"):
        text = node.get("text") or node.get("content-desc") or ""
        left, top, right, bottom = map(int, re.findall(r"-?\d+", node.get("bounds")))
        found.append((text, (left + right) // 2, (top + bottom) // 2, node))
    return dump, found


def open_shade():
    adb("shell", "cmd", "statusbar", "expand-notifications")
    time.sleep(3)


def close_shade():
    adb("shell", "cmd", "statusbar", "collapse")
    time.sleep(2)


def titles_on_screen(title, count=2):
    """Where the reminder's title stands; a closed group is opened first."""
    dump, found = screen()
    places = [(x, y) for text, x, y, _ in found if text == title]
    # Only while some are missing: with all of them in sight, a tap on a
    # button of the list leads somewhere else.
    if len(places) < count:
        for text, x, y, node in found:
            if node.get("resource-id", "").endswith("expand_button"):
                adb("shell", "input", "tap", str(x), str(y))
                time.sleep(2)
                dump, found = screen()
                places = [(x, y) for text, x, y, _ in found if text == title]
                if len(places) >= count:
                    break
    return places, dump


def wait_for_reminders(ids, out):
    print("     waiting for the reminders", flush=True)
    deadline = time.monotonic() + ARRIVAL_TIMEOUT
    while time.monotonic() < deadline:
        if len(posted(ids)) == len(ids):
            time.sleep(3)
            return
        time.sleep(10)
    screenshot(out, "no-reminder")
    (out / "alarms.txt").write_text(adb("shell", "dumpsys", "alarm"))
    raise Failed(f"only {len(posted(ids))} of {len(ids)} reminders came")


def one_line(text):
    """The system's list writes a line break of a text as a space."""
    return " ".join(text.split())


def check_shown(ids, out):
    """The system's list and the screen hold only the fixed texts."""
    wanted = texts("en")
    records, dump = notices()
    (out / "notifications.txt").write_text(dump)
    for word in SECRET_WORDS:
        if word in dump:
            noted_fault(f"'{word}' stands in the system's list of notices")
    noted = 0
    for number, block in records:
        if number not in ids:
            continue
        title = re.search(r"android\.title=\w+ \((.*?)\)\n", block, re.S)
        body = re.search(
            r"android\.text=\w+ \((.*?)\)\n(?=\s+android\.|\s+\})", block, re.S
        )
        title = title and title.group(1)
        body = body and one_line(body.group(1))
        print(f"     in the system's list: {title!r} / {body!r}")
        if title != wanted["title"] or body not in map(one_line, wanted["bodies"]):
            noted_fault(f"not the neutral text in the system's list: {block}")
        noted += one_line(wanted["note"]) in (body or "")
    if noted != 1:
        noted_fault(f"the mentor's note is in {noted} notices, not 1")
    open_shade()
    places, shade = titles_on_screen(wanted["title"])
    screenshot(out, "1-reminders")
    for word in SECRET_WORDS:
        if word in shade:
            noted_fault(f"'{word}' stands on the screen")
    if len(places) != len(ids):
        raise Failed(f"{len(places)} reminders on the screen, not {len(ids)}")
    return places


def swipe_and_tap(ids, places, out):
    title = texts("en")["title"]
    x, y = places[0]
    # Across nearly the whole width, slowly enough for a software emulator to
    # see every step: the distance alone then takes the notice away.
    adb("shell", "input", "swipe", "90", str(y), "1075", str(y), "600")
    time.sleep(4)
    left = posted(ids)
    if len(left) != len(ids) - 1:
        raise Failed(f"after the swipe the system holds {len(left)} reminders")
    print("ok   one reminder swiped away")
    places, _ = titles_on_screen(title, 1)
    screenshot(out, "2-one-swiped")
    if len(places) != 1:
        raise Failed(f"after the swipe {len(places)} reminders on the screen")
    before = Stored(out, "swiped")
    nothing_secret(before, "after the swipe")
    print(f"     lists before the app is opened: {before.listed()}")
    if not before.listed():
        raise Failed("no list holds anything: the reading of the lists is wrong")
    x, y = places[0]
    # The tap starts the app: tell that start what to do, so that it says
    # when it is up. The lists are emptied during the start, which takes far
    # longer than the window takes to come to the front.
    tell("open")
    adb("shell", "input", "tap", str(x), str(y))
    for _ in range(30):
        time.sleep(1)
        top = adb("shell", "dumpsys", "activity", "activities")
        if re.search(rf"ResumedActivity.*{re.escape(PACKAGE)}/", top):
            break
    else:
        screenshot(out, "3-not-opened")
        raise Failed("a tap on the reminder did not open the app")
    answer(out, "open-by-tap")
    screenshot(out, "3-opened-by-tap")
    print("ok   a tap on the reminder opens the app")


def trial(out):
    said = step(f"plan:{AHEAD}", out, "plan").split()
    ids = [int(number) for number in said[0].split(",")]
    print(f"     planned for {said[1]} (the phone's clock)")
    close_app()
    stored = Stored(out, "planned")
    noting(nothing_secret, stored, "planned, app closed")
    noting(check_planned, stored, ids, "en", "planned")

    # The app is in the background when the reminders come.
    step("open", out, "open-before")
    home()
    wait_for_reminders(ids, out)
    noting(nothing_secret, Stored(out, "arrived"), "reminders arrived")
    check_shown(ids, out)
    # With the app running, the package hands a swipe straight to it and
    # stores nothing; closed, the swipe goes into the list that is looked at.
    close_app()
    open_shade()
    places, _ = titles_on_screen(texts("en")["title"])
    if len(places) != len(ids):
        raise Failed(f"{len(places)} reminders on the screen, not {len(ids)}")
    swipe_and_tap(ids, places, out)

    opened = Stored(out, "opened")
    nothing_secret(opened, "app opened again")
    if opened.listed():
        raise Failed(f"the lists still hold: {opened.listed()}")
    print("ok   the lists are empty")

    step("turkish", out)
    step("open", out, "open-turkish")
    close_app()
    turkish = Stored(out, "turkish")
    nothing_secret(turkish, "language changed")
    check_planned(turkish, ids, "tr", "in Turkish")
    print("ok   the next planned text is in the new language and neutral")


def main():
    apk, out = sys.argv[1], pathlib.Path(sys.argv[2])
    if shutil.which("adb") is None:
        print("::error::adb is not on the PATH")
        return 1
    out.mkdir(parents=True, exist_ok=True)
    try:
        adb("uninstall", PACKAGE, check=False)
        adb("install", "-t", apk)
        # A guest who allowed notifications.
        adb("shell", "pm", "grant", PACKAGE, "android.permission.POST_NOTIFICATIONS")
        # No dialog of a busy system app may cover the shade or the app.
        adb("shell", "settings", "put", "global", "hide_error_dialogs", "1")
        adb("shell", "svc", "power", "stayon", "true", check=False)
        adb("shell", "wm", "dismiss-keyguard", check=False)
        trial(out)
        if FAULTS:
            raise Failed(f"{len(FAULTS)} faults found, the first: {FAULTS[0]}")
    except Failed as error:
        print(f"::error::{str(error).splitlines()[0]}")
        print(error)
        if shutil.which("adb"):
            screenshot(out, "failed")
        return 1
    finally:
        adb("shell", "am", "force-stop", PACKAGE, check=False)
    return 0


if __name__ == "__main__":
    sys.exit(main())
