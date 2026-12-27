#!/usr/bin/env python3
"""L2-211: the same letter to many people, one mail each. Steps: docs/HANDOVER.md, "Writing to many people".

  python3 -I supabase/ops/write_to_many.py --letter FILE --to FILE --log FILE [--pause SECONDS] [--send]

--letter  a text file: first line "Subject: ...", an empty line, then the text. A place left open ("[...]") stops it.
--to      one address per line. Must lie outside every git folder.
--log     what was sent, as digests, never as addresses. The same letter goes to nobody twice: with the same log
          the script goes on where it stopped. Must lie outside every git folder too.
--send    really sends. Without it the letter and the number of people are shown and nothing leaves.

Every person gets a mail of their own, so nobody sees another address. The mail server comes from the environment:
WRITE_HOST, WRITE_USER, WRITE_FROM (TLS on port 465); the password is asked at the terminal and kept nowhere.
Exit: 0 all done or only shown · 1 stopped, or somebody was not reached · 64 wrong use.
"""
import argparse
import email.message
import email.utils
import getpass
import hashlib
import os
import re
import smtplib
import ssl
import sys
import time
from pathlib import Path

ADDRESS = re.compile(r"[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+")
OPEN_PLACE = re.compile(r"\[[^\]]*\]|…")


class Stop(Exception):
    """Wrong use: nothing was sent."""


def in_git(path):
    return any((p / ".git").exists() for p in Path(path).resolve().parents)


def read_letter(path):
    head, _, text = Path(path).read_text(encoding="utf-8").partition("\n")
    subject = head.removeprefix("Subject:").strip()
    if not head.startswith("Subject:") or not subject or not text.strip():
        raise Stop('the letter needs "Subject: ..." in its first line, then the text')
    if OPEN_PLACE.search(head + text):
        raise Stop(f"the letter still has an open place: {OPEN_PLACE.search(head + text).group(0)[:40]}")
    return subject, text.strip() + "\n"


def read_people(path):
    if in_git(path):
        raise Stop("the addresses lie in a git folder; put them outside of it")
    people = {}
    for number, line in enumerate(Path(path).read_text(encoding="utf-8").splitlines(), 1):
        if not (address := line.strip()):
            continue
        if len(address) > 254 or not ADDRESS.fullmatch(address):
            raise Stop(f"line {number} of the addresses is not one plain address")
        people.setdefault(address.lower(), address)
    if not people:
        raise Stop("no address")
    return list(people.values())


def mark(letter, address):
    """Names one person and one letter in the log without saying who."""
    return hashlib.sha256("\n".join([*letter, address.lower()]).encode()).hexdigest()


def read_log(path):
    if in_git(path):
        raise Stop("the log lies in a git folder; put it outside of it")
    state = {}
    if Path(path).exists():
        for line in Path(path).read_text(encoding="utf-8").splitlines():
            key, _, word = line.partition("\t")
            state[key] = word
    return state


def mail(letter, sender, address):
    m = email.message.EmailMessage()
    m["From"] = email.utils.formataddr(("LifeOS", sender))
    m["To"] = address
    m["Subject"] = letter[0]
    m["Date"] = email.utils.formatdate()
    m["Message-ID"] = email.utils.make_msgid(domain=sender.rpartition("@")[2])
    m.set_content(letter[1])
    return m


def send_all(letter, people, log, sender, connect, pause):
    """The number of people by what became of them. A line is written before each mail and after it: when the
    connection breaks in between, the person counts as "unsure" and is not written to again by itself."""
    state = read_log(log)
    count = {"sent": 0, "before": 0, "refused": 0, "unsure": 0, "waiting": 0}
    left = []
    for address in people:
        word = state.get(mark(letter, address))
        slot = {None: None, "wait": None, "sent": "before", "refused": "refused"}.get(word, "unsure")
        if slot:
            count[slot] += 1
        else:
            left.append(address)
    if not left:
        return count
    with open(log, "a", encoding="utf-8") as out:
        os.chmod(log, 0o600)

        def note(address, word):
            out.write(f"{mark(letter, address)}\t{word}\n")
            out.flush()
            os.fsync(out.fileno())

        server = connect()
        try:
            for i, address in enumerate(left):
                if i:
                    time.sleep(pause)
                note(address, "try")
                try:
                    server.send_message(mail(letter, sender, address), from_addr=sender, to_addrs=[address])
                except smtplib.SMTPRecipientsRefused as e:
                    code = next(iter(e.recipients.values()))[0]
                    if 500 <= code < 600:
                        note(address, "refused")
                        count["refused"] += 1
                        continue
                    note(address, "wait")
                    count["waiting"] = len(left) - i
                    break
                except smtplib.SMTPResponseException:
                    # The server answered, so this mail was not taken: a limit of the day, or the sender is refused.
                    note(address, "wait")
                    count["waiting"] = len(left) - i
                    break
                except (OSError, smtplib.SMTPException):
                    count["unsure"] += 1
                    count["waiting"] = len(left) - i - 1
                    break
                note(address, "sent")
                count["sent"] += 1
        finally:
            try:
                server.quit()
            except (OSError, smtplib.SMTPException):
                pass
    return count


def main(argv, ask=input, password=getpass.getpass):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--letter", required=True)
    p.add_argument("--to", required=True)
    p.add_argument("--log", required=True)
    p.add_argument("--pause", type=float, default=2.0)
    p.add_argument("--send", action="store_true")
    a = p.parse_args(argv)
    try:
        letter, people = read_letter(a.letter), read_people(a.to)
        state = read_log(a.log)
        new = sum(state.get(mark(letter, x)) in (None, "wait") for x in people)
        print(f"Subject: {letter[0]}\n\n{letter[1]}\nPeople: {len(people)}, still to write to: {new}")
        if not a.send:
            print("Nothing was sent. Add --send to send it.")
            return 0
        host, user, sender = (os.environ.get(k, "") for k in ("WRITE_HOST", "WRITE_USER", "WRITE_FROM"))
        if not host or not user or not ADDRESS.fullmatch(sender):
            raise Stop("WRITE_HOST, WRITE_USER and WRITE_FROM (one plain address) must be set")
        if new and ask(f"Type {new} to write to {new} people: ").strip() != str(new):
            raise Stop("not confirmed")
    except (Stop, OSError, UnicodeError) as e:
        print(f"Stopped, nothing was sent: {e}", file=sys.stderr)
        return 64

    def connect():
        server = smtplib.SMTP_SSL(host, 465, timeout=20, context=ssl.create_default_context())
        server.login(user, password("Password of the sending mailbox: "))
        return server

    try:
        count = send_all(letter, people, a.log, sender, connect, a.pause)
    except (OSError, smtplib.SMTPException) as e:
        # The text of a server's answer can hold an address: only its kind is shown.
        print(f"Stopped before the first mail: {type(e).__name__}", file=sys.stderr)
        return 1
    print(" · ".join(f"{k} {v}" for k, v in count.items()))
    if count["waiting"]:
        print("Not finished. Run the same command again later, with the same log.")
    if count["unsure"]:
        print('Unsure: the connection broke in the middle. Look into the "Sent" folder before writing to them by hand.')
    return 1 if count["waiting"] or count["unsure"] or count["refused"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
