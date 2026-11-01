"""Bounded test-only runner. Keep a live session leader until group cleanup.

The leader prevents its PGID from being reused while signalling. Never signal
individual descendant PIDs from a stale process listing. No external group is
inspected or signalled. A killed/stopped run is never reported as successful.
"""
import json
import os
import select
import signal
import subprocess
import sys
import time

os.setsid()
leader = os.getpid()
assert os.getpgrp() == leader and os.getsid(0) == leader
parent = os.getppid()
run_id = os.environ["LIFEOS_TEST_RUN_ID"]
requested_stop = False


def request_stop(_signal, _frame):
    global requested_stop
    requested_stop = True


# Custom handlers survive in this leader; exec resets them in Flutter children.
signal.signal(signal.SIGTERM, request_stop)
signal.signal(signal.SIGINT, request_stop)


def live_members():
    listing_process = subprocess.Popen(
        ["ps", "-axo", "pid=,pgid=,stat="], stdout=subprocess.PIPE, text=True
    )
    listing, _ = listing_process.communicate()
    assert listing_process.returncode == 0
    return [int(pid) for pid, pgid, state in
            (line.split() for line in listing.splitlines())
            if int(pgid) == leader and int(pid) not in (leader, listing_process.pid)
            and not state.startswith("Z")]


def signal_owned_group(sig):
    # A LIVE leader with this PID/session still owns the group. Its group ID
    # cannot have been reused; outsiders cannot join this private session.
    assert os.getpid() == leader
    assert os.getpgrp() == leader and os.getsid(0) == leader
    os.killpg(leader, sig)


def receipt(kind, **fields):
    print(f"LIFEOS_GROUP_{kind}=" + json.dumps(
        dict(run_id=run_id, leader=leader, pgid=leader, **fields)
    ), flush=True)


def run_owned():
    proc = subprocess.Popen(sys.argv[1:])  # Inherits this private owned group.
    receipt("START", child=proc.pid)
    started = time.monotonic()
    reason = "normal"
    while proc.poll() is None:
        if requested_stop or os.getppid() != parent:
            reason = "cancelled or parent ended"
            break
        if select.select([sys.stdin], [], [], 0)[0]:
            # Parent finally closes stdin to request owned cleanup if it exits early.
            sys.stdin.readline()
            reason = "parent requested cleanup"
            break
        if time.monotonic() - started >= 90:
            reason = "90s timeout"
            break
        time.sleep(0.05)

    remaining = live_members()
    if reason != "normal" or remaining:
        if reason == "normal":
            reason = "descendants remained after runner exit"
        receipt("STOP", reason=reason, live_members=remaining)
        signal_owned_group(signal.SIGTERM)
        deadline = time.monotonic() + 3
        while time.monotonic() < deadline:
            proc.poll()  # Reap our direct child once terminal.
            remaining = live_members()
            if not remaining:
                break
            time.sleep(0.05)
        if remaining:
            receipt("STOP", reason="owned group required SIGKILL",
                    live_members=remaining)
            # Includes this still-live leader, so no stale/reused PGID is signalled.
            # Parent awaits exit and output drain; absence of TERMINAL means failure.
            signal_owned_group(signal.SIGKILL)
            raise AssertionError("SIGKILL returned")

    code = proc.wait()
    remaining = live_members()
    assert not remaining, remaining
    receipt("TERMINAL", reason=reason, runner_exit=code, live_members=remaining)
    return code if reason == "normal" else 1


try:
    result = run_owned()
except BaseException as error:
    # Even a launcher/monitor error must not orphan its owned children. Keep
    # this leader alive through cleanup; uncertainty is always a failed run.
    receipt("STOP", reason="runner guard error", error=repr(error))
    signal_owned_group(signal.SIGTERM)
    time.sleep(3)
    signal_owned_group(signal.SIGKILL)
    raise AssertionError("SIGKILL returned")
sys.exit(result)
