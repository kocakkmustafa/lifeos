#!/usr/bin/env python3
"""The exceptions of .gitleaks.toml and .gitleaksignore stay narrow.

Every case commits a value built at run time into a throw-away repository and
scans it with the repository's own rules. For each exception it shows both
sides: the excepted shape is quiet with the rules and loud without them (so the
exception really does the work), and a fresh secret in the same file is still
caught. A fresh key on the exact path and line of an answered fingerprint is
caught too, because a fingerprint names one commit. Values are never printed:
gitleaks runs with --redact and only rule ids and paths are compared.

Run: python3 -I tool/tests/test_secret_scan_rules.py  (needs gitleaks 8.30.x)
"""
import json
import math
import os
import secrets
import shutil
import string
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CONFIG = os.path.join(ROOT, ".gitleaks.toml")
IGNORE = os.path.join(ROOT, ".gitleaksignore")
GITLEAKS = shutil.which("gitleaks")
ALNUM = string.ascii_letters + string.digits


def entropy(v):
    n = len(v)
    return -sum(v.count(c) / n * math.log2(v.count(c) / n) for c in set(v))


def rand(n, alphabet=ALNUM, thirds=""):
    # Well above the generic rule's entropy floor (3.5) on every draw, and
    # mixed classes for the alphanumeric alphabet. With [thirds] every third
    # character is one of them.
    while True:
        v = "".join(secrets.choice(thirds if thirds and i % 3 == 2 else alphabet) for i in range(n))
        mixed = alphabet != ALNUM or (any(c.islower() for c in v) and any(c.isupper() for c in v) and any(c.isdigit() for c in v))
        if mixed and entropy(v) >= 3.8:
            return v


# The default generic rule skips a value that holds an ordinary word ("site",
# "vpn", "md5", in hex "dead"), and a random value sometimes spells one. A digit
# in every third place leaves no room for a word.
def keyval(n):
    return rand(n, thirds="6789")


def hexval(n):
    return rand(n, "0123456789abcdef", thirds=string.digits)


class Repo:
    def __init__(self):
        self.dir = tempfile.mkdtemp(prefix="secret-scan-rules-")
        self.git("init", "-q")
        self.git("config", "user.email", "test@example.invalid")
        self.git("config", "user.name", "test")
        self.git("config", "commit.gpgsign", "false")

    def git(self, *args):
        subprocess.run(["git", "-C", self.dir, *args], check=True, capture_output=True)

    def commit(self, files):
        for rel, text in files.items():
            path = os.path.join(self.dir, rel)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as f:
                f.write(text)
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "case")

    def scan(self, rules=True):
        report = os.path.join(self.dir + "-report.json")
        cmd = [GITLEAKS, "git", "--redact", "--no-banner", "--log-level=error",
               "--report-format=json", "--report-path=" + report]
        if rules:
            cmd += ["--config", CONFIG, "--gitleaks-ignore-path", IGNORE]
        else:
            # Default rules only, and no ignore file picked up from anywhere.
            empty = os.path.join(self.dir + "-empty-ignore")
            open(empty, "w").close()
            cmd += ["--gitleaks-ignore-path", empty]
        cmd.append(self.dir)
        r = subprocess.run(cmd, capture_output=True, text=True)
        assert r.returncode in (0, 1), "gitleaks failed: rc=%d" % r.returncode
        with open(report, encoding="utf-8") as f:
            found = json.load(f)
        for x in found:
            assert x["Secret"] == "REDACTED", "scanner printed a value"
        return sorted((x["File"], x["RuleID"]) for x in found)

    def close(self):
        shutil.rmtree(self.dir, ignore_errors=True)
        for suffix in ("-report.json", "-empty-ignore"):
            if os.path.exists(self.dir + suffix):
                os.remove(self.dir + suffix)


@unittest.skipUnless(GITLEAKS or os.environ.get("CI"), "gitleaks not installed")
class SecretScanRulesTest(unittest.TestCase):
    def setUp(self):
        self.assertIsNotNone(GITLEAKS, "gitleaks missing on CI")
        self.repo = Repo()

    def tearDown(self):
        self.repo.close()

    def test_legal_page_text_keys_are_quiet_but_needed(self):
        self.repo.commit({"docs/legal/index.html": '<p data-legal-key="%s">x</p>\n' % keyval(24)})
        self.assertEqual(self.repo.scan(), [])
        self.assertEqual(self.repo.scan(rules=False), [("docs/legal/index.html", "generic-api-key")])

    def test_secret_on_legal_page_is_caught(self):
        self.repo.commit({"docs/legal/index.html": '<p data-legal-key="a.b">x</p>\n<script>const api_key = "%s";</script>\n' % keyval(32)})
        self.assertEqual(self.repo.scan(), [("docs/legal/index.html", "generic-api-key")])

    def test_legal_key_attribute_elsewhere_is_caught(self):
        self.repo.commit({"docs/other.html": '<p data-legal-key="%s">x</p>\n' % keyval(24)})
        self.assertEqual(self.repo.scan(), [("docs/other.html", "generic-api-key")])

    def test_aws_key_in_legal_key_attribute_is_caught(self):
        # Another rule matching inside the excepted attribute is still reported.
        self.repo.commit({"docs/legal/index.html": '<p data-legal-key="AKIA%s">x</p>\n' % rand(16, string.ascii_uppercase + "234567")})
        self.assertEqual(self.repo.scan(), [("docs/legal/index.html", "aws-access-token")])

    def test_new_pod_checksum_is_not_excepted(self):
        # Pod lock lines are answered one by one by fingerprint, never by shape.
        text = "SPEC CHECKSUMS:\n  passkeys_darwin: %s\n" % hexval(40)
        self.repo.commit({"ios/Podfile.lock": text})
        self.assertEqual(self.repo.scan(), [("ios/Podfile.lock", "generic-api-key")])

    def test_hex_token_in_pod_lock_is_caught(self):
        self.repo.commit({"ios/Podfile.lock": "SPEC CHECKSUMS:\n  api_token: %s\n" % hexval(40)})
        self.assertEqual(self.repo.scan(), [("ios/Podfile.lock", "generic-api-key")])

    def test_fresh_key_on_answered_path_and_line_is_caught(self):
        # Same path, rule and line as an answered fingerprint, but a new commit.
        key = "AI" + "za" + rand(35, ALNUM + "_-")
        self.repo.commit({"lib/core/config/ai_config.dart": "class AiConfig {\n  static const String apiKey = '%s';\n}\n" % key})
        self.assertEqual(self.repo.scan(), [("lib/core/config/ai_config.dart", "gcp-api-key")])

    def test_fresh_generic_secret_in_code_is_caught(self):
        self.repo.commit({"lib/main.dart": "const supabaseSecretKey = '%s';\n" % keyval(40)})
        self.assertEqual(self.repo.scan(), [("lib/main.dart", "generic-api-key")])

    def test_ignore_list_names_only_commit_fingerprints_with_reasons(self):
        with open(IGNORE, encoding="utf-8") as f:
            lines = [l.rstrip("\n") for l in f]
        entries = [l for l in lines if l and not l.startswith("#")]
        self.assertTrue(entries)
        for i, line in enumerate(lines):
            if not line or line.startswith("#"):
                continue
            parts = line.split(":")
            self.assertEqual(len(parts), 4, "entry is not commit:file:rule:line")
            commit, _, rule, number = parts
            self.assertRegex(commit, r"^[0-9a-f]{40}$")
            self.assertRegex(rule, r"^[a-z0-9-]+$")
            self.assertRegex(number, r"^[0-9]+$")
            # Each block of entries is opened by a comment giving its reason.
            j = i
            while j > 0 and lines[j - 1] and not lines[j - 1].startswith("#"):
                j -= 1
            self.assertTrue(j > 0 and lines[j - 1].startswith("# "), "entry without a reason")
        self.assertEqual(len(entries), len(set(entries)))


if __name__ == "__main__":
    unittest.main()
