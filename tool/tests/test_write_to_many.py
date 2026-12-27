#!/usr/bin/env python3
"""L2-211: supabase/ops/write_to_many.py. No network: the mail server is a stand-in. Invented addresses only."""
import contextlib
import importlib.util
import io
import os
import smtplib
import tempfile
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("write_to_many", ROOT / "supabase/ops/write_to_many.py")
W = importlib.util.module_from_spec(spec)
spec.loader.exec_module(W)

LETTER = ("Çok önemli", "Merhaba,\n\nşu oldu.\n")
A, B, C = "a@one.example", "b@two.example", "c@three.example"


class Server:
    """Takes mails; [answers] holds what it raises for an address."""

    def __init__(self, answers=None):
        self.answers, self.mails, self.closed = answers or {}, [], False

    def send_message(self, m, from_addr, to_addrs):
        if error := self.answers.get(to_addrs[0]):
            raise error
        self.mails.append((from_addr, to_addrs, m))

    def quit(self):
        self.closed = True


class WriteToMany(unittest.TestCase):
    def setUp(self):
        self.dir = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.log = self.dir / "log.tsv"

    def send(self, server, people=(A, B, C), letter=LETTER):
        return W.send_all(letter, list(people), self.log, "us@lab.example", lambda: server, 0)

    def file(self, name, text):
        (self.dir / name).write_text(text, encoding="utf-8")
        return str(self.dir / name)

    def run_main(self, *extra, letter="Subject: Hi\n\nText.\n", to=f"{A}\n{B}\n", ask="", env=None):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err), \
                mock.patch.dict(os.environ, env or {}, clear=True), \
                mock.patch.object(W.smtplib, "SMTP_SSL", side_effect=AssertionError("network")):
            rc = W.main(["--letter", self.file("l.txt", letter), "--to", self.file("to.txt", to),
                         "--log", str(self.log), *extra], ask=lambda _: ask, password=lambda _: "x")
        return rc, out.getvalue(), err.getvalue()

    def test_one_mail_each_and_nobody_sees_another(self):
        s = Server()
        self.assertEqual(self.send(s)["sent"], 3)
        self.assertEqual([to for _, to, _ in s.mails], [[A], [B], [C]])
        for _, to, m in s.mails:
            others = {A, B, C} - set(to)
            self.assertFalse([o for o in others if o in m.as_string()])
            self.assertIsNone(m["Cc"] or m["Bcc"])
            self.assertEqual((m["Subject"], m.get_content()), LETTER)
        self.assertTrue(s.closed)

    def test_the_log_names_nobody_and_nobody_gets_it_twice(self):
        self.send(Server(), [A, B])
        text = self.log.read_text()
        self.assertFalse([x for x in ("one.example", "two.example", "a@") if x in text])
        self.assertEqual(self.log.stat().st_mode & 0o777, 0o600)
        s = Server()
        self.assertEqual(self.send(s, [A.upper(), B, C]), {"sent": 1, "before": 2, "refused": 0, "unsure": 0, "waiting": 0})
        self.assertEqual([to for _, to, _ in s.mails], [[C]])
        # Another letter goes to everybody.
        self.assertEqual(self.send(Server(), letter=("Other", "x\n"))["sent"], 3)

    def test_a_refused_address_does_not_stop_the_others(self):
        no = smtplib.SMTPRecipientsRefused({B: (550, b"b@two.example unknown")})
        self.assertEqual(self.send(Server({B: no}))["refused"], 1)
        self.assertEqual(self.send(Server())["before"], 2)

    def test_a_limit_stops_and_the_next_run_goes_on(self):
        for limit in (smtplib.SMTPRecipientsRefused({B: (450, b"later")}), smtplib.SMTPDataError(421, b"limit"),
                      smtplib.SMTPSenderRefused(550, b"daily limit", "us@lab.example")):
            with self.subTest(limit=limit):
                self.log.unlink(missing_ok=True)
                c = self.send(Server({B: limit}))
                self.assertEqual((c["sent"], c["waiting"]), (1, 2))
                s = Server()
                self.assertEqual(self.send(s)["sent"], 2)
                self.assertEqual([to for _, to, _ in s.mails], [[B], [C]])

    def test_a_break_in_the_middle_is_said_and_not_repeated(self):
        c = self.send(Server({B: smtplib.SMTPServerDisconnected("gone")}))
        self.assertEqual((c["sent"], c["unsure"], c["waiting"]), (1, 1, 1))
        s = Server()
        c = self.send(s)
        self.assertEqual((c["sent"], c["unsure"]), (1, 1))
        self.assertEqual([to for _, to, _ in s.mails], [[C]])

    def test_without_send_nothing_leaves(self):
        rc, out, _ = self.run_main()
        self.assertEqual(rc, 0)
        self.assertIn("People: 2, still to write to: 2", out)
        self.assertIn("Nothing was sent", out)
        self.assertFalse(self.log.exists())

    def test_what_stops_it_before_a_mail(self):
        env = {"WRITE_HOST": "mail.example", "WRITE_USER": "u", "WRITE_FROM": "us@lab.example"}
        for say, kw in {
            "open place": {"letter": "Subject: Hi\n\nOn [day] it began.\n"},
            "Subject": {"letter": "Hi\n\nText.\n"},
            "line 2": {"to": f"{A}\n{B}, {C}\n"},
            "no address": {"to": "\n"},
            "not confirmed": {"ask": "3", "env": env},
            "WRITE_HOST": {"ask": "2"},
        }.items():
            with self.subTest(say):
                rc, _, err = self.run_main("--send", **kw)
                self.assertEqual(rc, 64)
                self.assertIn(say, err)
                self.assertNotIn("one.example", err)

    def test_addresses_and_log_stay_out_of_git(self):
        (self.dir / ".git").mkdir()
        rc, _, err = self.run_main()
        self.assertEqual(rc, 64)
        self.assertIn("git folder", err)

    def test_a_failed_sign_in_shows_no_answer_of_the_server(self):
        env = {"WRITE_HOST": "mail.example", "WRITE_USER": "u", "WRITE_FROM": "us@lab.example"}
        error = smtplib.SMTPAuthenticationError(535, b"us@lab.example is wrong")
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err), \
                mock.patch.dict(os.environ, env, clear=True), \
                mock.patch.object(W.smtplib, "SMTP_SSL") as ssl:
            ssl.return_value.login.side_effect = error
            rc = W.main(["--letter", self.file("l.txt", "Subject: Hi\n\nText.\n"), "--to", self.file("to.txt", A),
                         "--log", str(self.log), "--send"], ask=lambda _: "1", password=lambda _: "x")
        self.assertEqual(rc, 1)
        self.assertNotIn("lab.example", out.getvalue() + err.getvalue())


if __name__ == "__main__":
    unittest.main()
