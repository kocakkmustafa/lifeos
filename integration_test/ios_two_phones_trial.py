#!/usr/bin/env python3
"""Drives integration_test/two_phones_test.dart on two iPhone simulators.

Usage: ios_two_phones_trial.py UDID OUTPUT_DIR

UDID is a booted simulator; the second phone is made here. Both run the app at
the same time against a local stack without Docker. This script is the person
who holds both phones: it compares the two pairing codes and keeps the
recovery code. Everything the phones send passes through it and is searched
for the records, the key and the code. Invented data only.
"""

import base64
import concurrent.futures
import http.client
import http.server
import json
import os
import pathlib
import subprocess
import sys
import threading
import time
import urllib.parse
import urllib.request

import ios_device_trial
from ios_device_trial import Failed, Trial, simctl

APP = "build/ios/iphonesimulator/Runner.app"
WAIT = 400
RECORDS = "/rest/v1/encrypted_sync_records"
FACTS = {
    "email": "trial-phones@example.com",
    "password": "Sample-pass-1",
    "first": "Zzqx first phone record",
    "second": "Zzqx second phone record",
}


def stack(*args):
    env = {**os.environ, "SUPABASE_EXPERIMENTAL_STACK_ENABLED": "1"}
    return subprocess.run(
        ["supabase", *args], check=True, stdout=subprocess.PIPE, text=True, env=env
    ).stdout


def pieces(value):
    """Every text in a JSON value as bytes, and what it holds as base64."""
    if isinstance(value, dict):
        for name, inner in value.items():
            yield from pieces(name)
            yield from pieces(inner)
    elif isinstance(value, list):
        if value and all(type(n) is int and 0 <= n < 256 for n in value):
            yield bytes(value)
        for inner in value:
            yield from pieces(inner)
    elif isinstance(value, str):
        yield value.encode()
        try:
            plain = value.replace("-", "+").replace("_", "/").rstrip("=")
            held = base64.b64decode(plain + "=" * (-len(plain) % 4), validate=True)
        except ValueError:
            return
        yield held
        try:
            yield from pieces(json.loads(held))
        except (ValueError, RecursionError):
            pass


class Wire(http.server.ThreadingHTTPServer):
    """Passes every request of the phones to the server and keeps a copy."""

    daemon_threads = True

    def __init__(self, server):
        self.server = urllib.parse.urlsplit(server)
        self.sent = []
        super().__init__(("127.0.0.1", 0), Passing)
        threading.Thread(target=self.serve_forever, daemon=True).start()

    @property
    def url(self):
        return f"http://127.0.0.1:{self.server_port}"

    def writes(self, path):
        return [
            body
            for method, sent_path, body in self.sent
            if method != "GET" and body and sent_path.startswith(path)
        ]

    def carrying(self, needles):
        """The paths whose address or body carries one of [needles]."""
        found = set()
        for _, path, body in self.sent:
            held = [body, urllib.parse.unquote(path).encode()]
            try:
                held.extend(pieces(json.loads(body)))
            except ValueError:
                pass
            if any(needle in piece for needle in needles for piece in held):
                found.add(urllib.parse.urlsplit(path).path)
        return sorted(found)


class Passing(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def passes(self):
        body = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        self.server.sent.append((self.command, self.path, body))
        to = http.client.HTTPConnection(self.server.server.netloc, timeout=60)
        try:
            headers = {
                name: value
                for name, value in self.headers.items()
                if name.lower() not in ("host", "connection", "accept-encoding")
            }
            to.request(self.command, self.path, body or None, headers)
            answer = to.getresponse()
            content = answer.read()
            self.send_response(answer.status)
            for name, value in answer.getheaders():
                if name.lower() not in (
                    "connection", "content-length", "transfer-encoding"
                ):
                    self.send_header(name, value)
            self.send_header("Content-Length", str(len(content)))
            self.end_headers()
            if self.command != "HEAD":
                self.wfile.write(content)
        finally:
            to.close()

    do_GET = do_HEAD = do_POST = do_PATCH = do_PUT = do_DELETE = passes

    def log_message(self, *args):
        pass


class Phone(Trial):
    def new(self, facts):
        """The app new on this phone, nothing of it left from before."""
        self.fresh_install()
        self.documents = self.data() / "Documents"
        self.documents.mkdir(parents=True, exist_ok=True)
        (self.documents / "trial_facts").write_text(json.dumps(facts))

    def erase(self):
        """Another phone in its place: nothing is kept, no key either."""
        simctl("shutdown", self.udid, check=False)
        simctl("erase", self.udid)
        simctl("boot", self.udid)
        simctl("bootstatus", self.udid, "-b")

    def start(self, name, phase):
        self.step(name, phase, "-AppleLanguages", "(en)")

    def heard(self, name):
        """What the app said under [name]; it is taken away."""
        said = self.documents / f"trial_say_{name}"
        deadline = time.monotonic() + WAIT
        while not said.exists():
            if time.monotonic() > deadline:
                raise Failed(f"a phone did not show: {name}")
            time.sleep(0.5)
        text = said.read_text()
        said.unlink()
        return text

    def tell(self, name, text):
        part = self.documents / "trial_part"
        part.write_text(text)
        part.rename(self.documents / f"trial_tell_{name}")


def compare(one, two):
    """The person looks at both phones: once no, then a new request, once yes."""
    for turn, answer in (("1", "differ"), ("2", "same")):
        if one.heard(f"code-{turn}") != two.heard(f"code-{turn}"):
            raise Failed(f"the two phones show different codes ({turn})")
        one.tell(f"answer-{turn}", answer)
        if answer == "differ":
            two.tell("refused", one.heard("refused"))
            one.tell("again", two.heard("again"))


def story(one, two, wire):
    one.new(FACTS)
    two.new(FACTS)
    one.start("1-first-phone", "first")
    code, root = one.heard("recovery"), one.heard("root")

    # Both phones at once; a fault of one also stops the other, so name all.
    with concurrent.futures.ThreadPoolExecutor() as pool:
        parts = [
            pool.submit(two.start, "2-second-phone", "pair"),
            pool.submit(one.start, "2-first-phone", "approve"),
            pool.submit(compare, one, two),
        ]
    faults = [str(part.exception()) for part in parts if part.exception()]
    if faults:
        raise Failed(" | ".join(faults))
    if two.heard("root") != root:
        raise Failed("the paired phone holds another key than the first one")
    one.start("3-first-phone", "receive")

    two.erase()
    two.new({**FACTS, "recovery": code})
    two.start("4-new-phone", "recover")
    if two.heard("root") != root:
        raise Failed("the recovery code opened another key than the first one")

    # What the phones sent, and what they wrote into their logs.
    if len(wire.writes(RECORDS)) < 2:
        raise Failed("both records should have been sent; the search says nothing")
    key = bytes.fromhex(root)
    signs = code.replace("-", "")
    secrets = [
        *(text.encode() for text in (code, signs[3:], root)),
        key,
        base64.b64encode(key).rstrip(b"="),
    ]
    open_words = [FACTS["first"].encode(), FACTS["second"].encode()]
    logs = sorted(one.out.glob("*.log"))
    if not any(log.stat().st_size for log in logs):
        raise Failed("the logs are empty; the search says nothing")
    faults = [
        f"open content was sent to {path}"
        for path in wire.carrying(secrets + open_words)
    ] + [
        f"a key or the recovery code stands in {log.name}"
        for log in logs
        if any(secret in log.read_bytes() for secret in secrets)
    ]
    if faults:
        raise Failed(" | ".join(faults))
    print(f"ok   {len(wire.sent)} requests and {len(logs)} logs hold no open content")


def second_phone(udid):
    """A new simulator of the same kind as the booted one."""
    listed = json.loads(simctl("list", "devices", "--json"))["devices"]
    runtime, kind = next(
        (runtime, device["deviceTypeIdentifier"])
        for runtime, devices in listed.items()
        for device in devices
        if device["udid"] == udid
    )
    made = simctl("create", "Second phone", kind, runtime)
    simctl("boot", made)
    simctl("bootstatus", made, "-b")
    return made


def account(url, key):
    request = urllib.request.Request(
        url + "/auth/v1/admin/users",
        json.dumps({
            "email": FACTS["email"],
            "password": FACTS["password"],
            "email_confirm": True,
        }).encode(),
        {"apikey": key, "Authorization": f"Bearer {key}",
         "Content-Type": "application/json"},
    )
    urllib.request.urlopen(request, timeout=30).close()


def main():
    udid, out = sys.argv[1], pathlib.Path(sys.argv[2]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    ios_device_trial.STEP_TIMEOUT = 600
    stack("start", "--runtime", "native", "--eager",
          "-x", "realtime,storage,functions,studio,mail,analytics,pooler")
    second = None
    try:
        env = json.loads(stack("status", "--output-format", "json"))["env"]
        account(env["API_URL"], env["SECRET_KEY"])
        wire = Wire(env["API_URL"])
        # The sync is off in every released build; this build switches it on.
        subprocess.run(
            ["flutter", "build", "ios", "--simulator", "--debug", "--no-pub",
             "-t", "integration_test/two_phones_test.dart",
             "--dart-define=ENABLE_CLOUD_SYNC=true",
             f"--dart-define=SUPABASE_URL={wire.url}",
             f"--dart-define=SUPABASE_ANON_KEY={env['PUBLISHABLE_KEY']}"],
            check=True,
        )
        second = second_phone(udid)
        story(Phone(udid, APP, out), Phone(second, APP, out), wire)
    except (Failed, subprocess.CalledProcessError) as error:
        print("::error::" + str(error).replace("\n", " "))
        return 1
    finally:
        if second:
            simctl("shutdown", second, check=False)
            simctl("delete", second, check=False)
        stack("stop")
    return 0


if __name__ == "__main__":
    sys.exit(main())
