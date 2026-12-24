#!/usr/bin/env python3
"""L2-223: docs/SERVER_RIGHTS.md is what the code gives, and the generator notices what it cannot place.

The rights contract proves its function list against a database; this test proves the table against
the contract, the migrations, authority.json and config.toml. No database, no network.
Usage: python3 -I tool/tests/test_server_rights.py
"""
import importlib.util
import json
import pathlib
import shutil
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("server_rights", ROOT / "tool/server_rights.py")
rights = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rights)


class Table(unittest.TestCase):
    def test_file_matches_the_code(self):
        self.assertEqual(rights.main(["server_rights", "--check"]), 0)

    def test_every_function_once_with_callers_rights_need_and_way_back(self):
        text = rights.OUT.read_text(encoding="utf-8")
        listed = [f"{f['name']}({f['args']})" for f in rights.contract_functions()]
        self.assertEqual(len(listed), len(set(listed)))
        for name in listed:
            rows = [r for r in text.splitlines() if r.startswith(f"| `{name}` |")]
            self.assertEqual(len(rows), 1, name)
            cells = [c.strip() for c in rows[0].split("|")[1:-1]]
            self.assertEqual(len(cells), 6, name)
            self.assertTrue(all(cells), name)
            # Owner rights, and the job role's own rights that pass row rules, hold more than one
            # statement needs: a reason is written. Caller rights of an account add nothing.
            if "owner" in cells[2] or cells[1] == "service_role":
                self.assertNotEqual(cells[5], "-", name)
        for name in json.loads(rights.AUTHORITY.read_text(encoding="utf-8")):
            if not name.startswith("_"):
                self.assertEqual(sum(r.startswith(f"| `{name}` |") for r in text.splitlines()), 1, name)

    def test_the_stop_switch_is_in_it(self):
        text = rights.OUT.read_text(encoding="utf-8")
        self.assertIn("| `public.service_open(text)` | service_role | owner (`postgres`) |", text)
        self.assertIn("| `ops_private.service_stop(text[],text)` | only the owner", text)
        self.assertIn("rollbacks/20261224000000_service_stop_switch.sql", text)


class Notices(unittest.TestCase):
    """Each case breaks one source in a copy and expects the generator to say so."""

    def setUp(self):
        self.tmp = pathlib.Path(tempfile.mkdtemp(prefix="server-rights-"))
        self.addCleanup(shutil.rmtree, self.tmp, True)
        self.saved = {k: getattr(rights, k) for k in ("CONTRACT", "HAND", "OUT", "AUTHORITY")}
        self.addCleanup(lambda: [setattr(rights, k, v) for k, v in self.saved.items()])
        for k in ("CONTRACT", "HAND", "OUT", "AUTHORITY"):
            copy = self.tmp / getattr(rights, k).name
            shutil.copy(getattr(rights, k), copy)
            setattr(rights, k, copy)

    def edit(self, key, old, new):
        path = getattr(rights, key)
        text = path.read_text(encoding="utf-8")
        self.assertIn(old, text)
        path.write_text(text.replace(old, new, 1), encoding="utf-8")

    def test_a_function_no_migration_creates(self):
        self.edit("CONTRACT", "function public.service_open(text)",
                  "function public.ghost(text) owner-rights service_role\nfunction public.service_open(text)")
        with self.assertRaisesRegex(rights.Wrong, "public.ghost: no migration creates it"):
            rights.build()

    def test_a_kind_without_a_reason(self):
        hand = json.loads(rights.HAND.read_text(encoding="utf-8"))
        del hand["reasons"]["owner-job"]
        rights.HAND.write_text(json.dumps(hand), encoding="utf-8")
        with self.assertRaisesRegex(rights.Wrong, "no reason for owner-job"):
            rights.build()

    def test_a_server_function_without_an_entry(self):
        hand = json.loads(rights.HAND.read_text(encoding="utf-8"))
        del hand["serverFunctions"]["mcp"]
        rights.HAND.write_text(json.dumps(hand), encoding="utf-8")
        with self.assertRaisesRegex(rights.Wrong, "server functions differ"):
            rights.build()

    def test_a_new_call_changes_the_table(self):
        self.edit("AUTHORITY", '"ops_alarm_take"', '"ops_alarm_take",\n      "store_subscription_write"')
        self.assertEqual(rights.main(["server_rights", "--check"]), 1)

    def test_a_changed_right_changes_the_table(self):
        self.edit("CONTRACT", "function public.service_open(text) owner-rights service_role",
                  "function public.service_open(text) owner-rights authenticated service_role")
        self.assertEqual(rights.main(["server_rights", "--check"]), 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
