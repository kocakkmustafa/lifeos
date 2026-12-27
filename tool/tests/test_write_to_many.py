#!/usr/bin/env python3
"""L2-211: supabase/ops/write_to_many.py. No network: the mail server is a stand-in. Invented addresses only."""
import contextlib
import importlib.util
import io
import os
import re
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
        self.answers, self.mails, self.closed, self.gone_after = answers or {}, [], False, None
        self.says_goodbye = False

    def noop(self):
        if len(self.mails) == self.gone_after:
            if self.says_goodbye:
                return 421, b"timeout"
            raise smtplib.SMTPServerDisconnected("gone")
        return 250, b"ok"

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
        self.assertEqual(self.send(s)["sent"], [1, 2, 3])
        self.assertEqual([to for _, to, _ in s.mails], [[A], [B], [C]])
        for _, to, m in s.mails:
            others = {A, B, C} - set(to)
            self.assertFalse([o for o in others if o in m.as_string()])
            self.assertEqual((m["To"], m["Cc"], m["Bcc"]), (to[0], None, None))
            self.assertEqual((m["Subject"], m.get_content()), LETTER)
        self.assertTrue(s.closed)

    def test_the_log_names_nobody_and_nobody_gets_it_twice(self):
        self.send(Server(), [A, B])
        text = self.log.read_text()
        self.assertFalse([x for x in ("one.example", "two.example", "a@") if x in text])
        self.assertEqual(self.log.stat().st_mode & 0o777, 0o600)
        s = Server()
        r = self.send(s, [A.upper(), B, C])
        self.assertEqual((r["before"], r["sent"]), ([1, 2], [3]))
        self.assertEqual([to for _, to, _ in s.mails], [[C]])

    def test_a_corrected_letter_does_not_go_out_with_the_old_log(self):
        self.send(Server(), [A])
        s = Server()
        with self.assertRaisesRegex(W.Stop, "another letter"):
            self.send(s, letter=(LETTER[0], LETTER[1] + "x\n"))
        self.assertEqual(s.mails, [])

    def test_a_second_run_beside_the_first_stops(self):
        s = Server()
        with open(self.log, "a", encoding="utf-8") as held:
            W.fcntl.flock(held, W.fcntl.LOCK_EX)
            with self.assertRaisesRegex(W.Stop, "another run"):
                self.send(s)
        self.assertEqual(s.mails, [])

    def test_a_wrong_address_does_not_stop_the_others_and_stays_out(self):
        no = smtplib.SMTPRecipientsRefused({B: (550, b"5.1.1 b@two.example unknown")})
        r = self.send(Server({B: no}))
        self.assertEqual((r["sent"], r["no such address"]), ([1, 3], [2]))
        s = Server()
        r = self.send(s)
        self.assertEqual((r["before"], r["no such address"], s.mails), ([1, 3], [2], []))

    def test_another_answer_is_tried_again_after_the_others(self):
        for no in (smtplib.SMTPRecipientsRefused({A: (550, b"5.4.5 daily limit")}), smtplib.SMTPDataError(552, b"full"),
                   smtplib.SMTPRecipientsRefused({A: (450, b"later")})):
            with self.subTest(no=no):
                self.log.unlink(missing_ok=True)
                r = self.send(Server({A: no}))
                self.assertEqual((r["sent"], r["waiting"]), ([2, 3], [1]))
                s = Server()
                self.assertEqual(self.send(s, [A, B, C, "d@four.example"])["sent"], [4, 1])

    def test_a_limit_for_all_stops_after_three(self):
        people = [f"p{i}@x.example" for i in range(6)]
        limit = smtplib.SMTPSenderRefused(550, b"5.4.5 daily limit", "us@lab.example")
        s = Server({p: limit for p in people[1:]})
        r = self.send(s, people)
        self.assertEqual((r["sent"], r["waiting"]), ([1], [2, 3, 4, 5, 6]))
        self.assertEqual(self.log.read_text().count("\ttry"), 4)
        self.assertEqual(len(self.send(Server(), people)["sent"]), 5)

    def test_a_break_in_the_middle_is_said_and_not_repeated(self):
        r = self.send(Server({B: smtplib.SMTPServerDisconnected("gone")}))
        self.assertEqual((r["sent"], r["unsure"], r["waiting"]), ([1], [2], [3]))
        s = Server()
        r = self.send(s)
        self.assertEqual((r["sent"], r["unsure"]), ([3], [2]))
        self.assertEqual([to for _, to, _ in s.mails], [[C]])

    def test_a_break_between_two_mails_makes_nobody_unsure(self):
        for says_goodbye in (False, True):
            with self.subTest(says_goodbye=says_goodbye):
                self.log.unlink(missing_ok=True)
                s = Server()
                s.gone_after, s.says_goodbye = 1, says_goodbye
                r = self.send(s)
                self.assertEqual((r["sent"], r["unsure"], r["waiting"]), ([1], [], [2, 3]))

    def test_a_refused_sender_is_no_wrong_address(self):
        people = [f"p{i}@x.example" for i in range(5)]
        no = {p: smtplib.SMTPRecipientsRefused({p: (550, b"5.1.8 sender address rejected")}) for p in people}
        r = self.send(Server(no), people)
        self.assertEqual((r["no such address"], r["waiting"]), ([], [1, 2, 3, 4, 5]))

    def test_a_torn_log_stops_with_a_word(self):
        self.send(Server(), [A])
        with open(self.log, "a", encoding="utf-8") as f:
            f.write("abc")
        s = Server()
        with self.assertRaisesRegex(W.Stop, "torn"):
            self.send(s)
        self.assertEqual(s.mails, [])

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
            "cannot be sent": {"letter": "Subject: H\u2028i\n\nText.\n"},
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
        self.assertIn("addresses lie in a git folder", err)
        with self.assertRaisesRegex(W.Stop, "log lies in a git folder"):
            W.read_log(self.log, LETTER)
        with tempfile.TemporaryDirectory() as other:
            (Path(other) / "to.txt").symlink_to(self.dir / "to.txt")
            with self.assertRaisesRegex(W.Stop, "git folder"):
                W.read_people(Path(other) / "to.txt")

    def test_the_end_says_who_was_not_reached_by_place(self):
        env = {"WRITE_HOST": "mail.example", "WRITE_USER": "u", "WRITE_FROM": "us@lab.example"}
        no = smtplib.SMTPRecipientsRefused({B: (550, b"5.1.1 unknown")})
        for answers, code, says in (({B: no}, 1, "no such address, places in the list without empty and repeated lines: 2"),
                                    ({}, 0, "sent 2")):
            with self.subTest(says), mock.patch.dict(os.environ, env, clear=True), \
                    mock.patch.object(W.smtplib, "SMTP_SSL") as ssl, contextlib.redirect_stdout(io.StringIO()) as out:
                self.log.unlink(missing_ok=True)
                ssl.return_value = server = Server(answers)
                server.login = lambda *_: None
                rc = W.main(["--letter", self.file("l.txt", "Subject: Hi\n\nText.\n"), "--to", self.file("to.txt", f"{A}\n{B}"),
                             "--log", str(self.log), "--send", "--pause", "0"], ask=lambda _: "2", password=lambda _: "x")
                self.assertEqual(rc, code)
                self.assertIn(says, out.getvalue())

    def test_a_failed_sign_in_shows_no_answer_of_the_server(self):
        env = {"WRITE_HOST": "mail.example", "WRITE_USER": "u", "WRITE_FROM": "us@lab.example"}
        for error in (smtplib.SMTPAuthenticationError(535, b"us@lab.example is wrong"),
                      UnicodeEncodeError("ascii", "lab.example", 0, 1, "not in range")):
            with self.subTest(error=error):
                self.sign_in_fails(env, error)

    def sign_in_fails(self, env, error):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err), \
                mock.patch.dict(os.environ, env, clear=True), \
                mock.patch.object(W.smtplib, "SMTP_SSL") as ssl:
            ssl.return_value.login.side_effect = error
            rc = W.main(["--letter", self.file("l.txt", "Subject: Hi\n\nText.\n"), "--to", self.file("to.txt", A),
                         "--log", str(self.log), "--send"], ask=lambda _: "1", password=lambda _: "x")
        self.assertEqual(rc, 1)
        self.assertNotIn("lab.example", out.getvalue() + err.getvalue())


class HandoverPage(unittest.TestCase):
    def test_the_deletion_by_hand_takes_every_step_of_the_function_in_its_order(self):
        page = (ROOT / "docs/HANDOVER.md").read_text(encoding="utf-8")
        block = re.search(r"foreach step in array array\[(.*?)\]", page, re.S).group(1)
        code = (ROOT / "supabase/functions/delete-account/deletion_contract.ts").read_text(encoding="utf-8")
        steps = re.findall(r'label:\s*"([a-z-]+)"', code)
        self.assertGreater(len(steps), 5)
        self.assertEqual(re.findall(r"'([a-z-]+)'", block), steps)
        self.assertIn(f"tables_processed = {len(steps)}\n", page)


if __name__ == "__main__":
    unittest.main()
