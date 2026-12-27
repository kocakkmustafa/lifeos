#!/usr/bin/env python3
"""L2-211: the same letter to many people, one mail each. Steps: docs/HANDOVER.md, "Writing to many people".

  python3 -I supabase/ops/write_to_many.py --letter FILE --to FILE --log FILE [--pause SECONDS] [--send]

--letter  a text file: first line "Subject: ...", an empty line, then the text. A place left open ("[...]") stops it.
--to      one address per line. Must lie outside every git folder.
--log     what was sent, as digests, never as addresses. The same letter goes to nobody twice: with the same log
          the script goes on where it stopped. One log per letter. Must lie outside every git folder too.
--send    really sends. Without it the letter and the number of people are shown and nothing leaves.

Every person gets a mail of their own, so nobody sees another address. The mail server comes from the environment:
WRITE_HOST, WRITE_USER, WRITE_FROM (TLS on port 465); the password is asked at the terminal and kept nowhere.
Exit: 0 all done or only shown · 1 stopped, or somebody was not reached · 64 wrong use.
"""
import argparse
import email.message
import email.utils
import fcntl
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
    if not subject.isprintable():
        raise Stop("the subject holds a sign that cannot be sent")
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


def digest(*parts):
    return hashlib.sha256("\n".join(parts).encode()).hexdigest()


def mark(letter, address):
    """Names one person and one letter in the log without saying who."""
    return digest(*letter, address.lower())


def read_log(path, letter):
    """What became of each mark. A log belongs to one letter: a corrected text would go to everybody again."""
    if in_git(path):
        raise Stop("the log lies in a git folder; put it outside of it")
    lines = Path(path).read_text(encoding="utf-8").splitlines() if Path(path).exists() else []
    if lines and lines[0] != f"letter\t{digest(*letter)}":
        raise Stop("this log belongs to another letter; whoever is in it got that one. A new letter needs a new log")
    rows = [line.split("\t") for line in lines[1:]]
    if any(len(r) != 2 or len(r[0]) != 64 or r[1] not in ("try", "sent", "wait", "refused") for r in rows):
        raise Stop("a line of the log is torn. Take its first 64 signs, write a tab and the word try behind them; "
                   "a shorter one: delete it, and look into the sent folder for the last mail")
    return dict(rows)


def mail(letter, sender, address):
    m = email.message.EmailMessage()
    m["From"] = email.utils.formataddr(("LifeOS", sender))
    m["To"] = address
    m["Subject"] = letter[0]
    m["Date"] = email.utils.formatdate()
    m["Message-ID"] = email.utils.make_msgid(domain=sender.rpartition("@")[2])
    m.set_content(letter[1], cte="quoted-printable")
    return m


def no_such_address(error):
    """Only the word for a wrong recipient is final: a limit comes as 5xx too, 5.1.7 and 5.1.8 mean the sender."""
    if not isinstance(error, smtplib.SMTPRecipientsRefused):
        return False
    code, text = next(iter(error.recipients.values()))
    return 500 <= code < 600 and re.match(rb"5\.1\.(1|2|3|6|10)\b", text) is not None


def send_all(letter, people, log, sender, connect, pause):
    """The places of the people in the list by what became of them. A line is written before each mail and after it:
    when the connection breaks in between, the person is "unsure" and is not written to again by itself."""
    with open(log, "a", encoding="utf-8") as out:
        try:
            fcntl.flock(out, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError:
            raise Stop("another run writes to this log") from None
        os.chmod(log, 0o600)
        state = read_log(log, letter)
        result = {"sent": [], "before": [], "no such address": [], "unsure": [], "waiting": []}
        left = []
        for place, address in enumerate(people, 1):
            word = state.get(mark(letter, address))
            if word in (None, "wait"):
                left.append((word == "wait", place, address))
            else:
                result[{"sent": "before", "refused": "no such address"}.get(word, "unsure")].append(place)
        if not left:
            return result
        left.sort()  # whoever failed last time comes last, so that one person never holds up the others

        def note(line):
            out.write(line + "\n")
            out.flush()
            os.fsync(out.fileno())

        server = connect()
        if not state and out.tell() == 0:
            note(f"letter\t{digest(*letter)}")
        failed_in_a_row = 0
        try:
            for i, (_, place, address) in enumerate(left):
                try:
                    if i:
                        time.sleep(pause)
                    if server.noop()[0] != 250:  # gone? Seen before the person counts as tried
                        raise smtplib.SMTPServerDisconnected
                except (OSError, smtplib.SMTPException):
                    result["waiting"] += [p for _, p, _ in left[i:]]
                    break
                key = mark(letter, address)
                note(f"{key}\ttry")
                try:
                    server.send_message(mail(letter, sender, address), from_addr=sender, to_addrs=[address])
                except (smtplib.SMTPRecipientsRefused, smtplib.SMTPResponseException) as e:
                    # The server answered, so this mail was not taken.
                    final = no_such_address(e)
                    note(f"{key}\t{'refused' if final else 'wait'}")
                    result["no such address" if final else "waiting"].append(place)
                    failed_in_a_row = 0 if final else failed_in_a_row + 1
                    if failed_in_a_row == 3:  # not these people: a limit, or the sender is refused
                        result["waiting"] += [p for _, p, _ in left[i + 1:]]
                        break
                except (OSError, smtplib.SMTPException):
                    result["unsure"].append(place)
                    result["waiting"] += [p for _, p, _ in left[i + 1:]]
                    break
                else:
                    note(f"{key}\tsent")
                    result["sent"].append(place)
                    failed_in_a_row = 0
        finally:
            try:
                server.quit()
            except (OSError, smtplib.SMTPException):
                pass
    return result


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
        state = read_log(a.log, letter)
        new = sum(state.get(mark(letter, x)) in (None, "wait") for x in people)
        print(f"Subject: {letter[0]}\n\n{letter[1]}\nPeople: {len(people)}, still to write to: {new}")
        if a.pause < 0:
            raise Stop("--pause is a number of seconds")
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
        result = send_all(letter, people, a.log, sender, connect, a.pause)
    except Stop as e:
        print(f"Stopped, nothing was sent: {e}", file=sys.stderr)
        return 64
    except (OSError, smtplib.SMTPException, UnicodeError) as e:
        # The text of a server's answer can hold an address, the one of a sign-in a password: only the kind is shown.
        print(f"Stopped: {type(e).__name__}. Run it without --send to see how many are left.", file=sys.stderr)
        return 1
    print(" · ".join(f"{k} {len(v)}" for k, v in result.items()))
    for k in ("no such address", "unsure", "waiting"):
        if result[k]:
            print(f"{k}, places in the list without empty and repeated lines: {', '.join(map(str, sorted(result[k])))}")
    if result["waiting"]:
        print("Not finished. Run the same command again later, with the same log.")
    if result["unsure"]:
        print("Unsure: the connection broke in the middle, so the letter may have arrived or not.")
    return 1 if result["waiting"] or result["unsure"] or result["no such address"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
