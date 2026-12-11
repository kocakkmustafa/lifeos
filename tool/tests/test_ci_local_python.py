#!/usr/bin/env python3
"""LIFE-025 — tool/ci_local_diffcov.py ve tool/license_check.py birim testleri (flutter/ağ gerekmez)."""
import importlib.util
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parent.parent


def load(name, file):
    spec = importlib.util.spec_from_file_location(name, TOOL / file)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


diffcov = load("ci_local_diffcov", "ci_local_diffcov.py")
lic = load("license_check", "license_check.py")

DIFF = """diff --git a/lib/a.dart b/lib/a.dart
--- a/lib/a.dart
+++ b/lib/a.dart
@@ -1,0 +2,3 @@
+x
+y
+z
@@ -10 +20 @@
-old
+new
diff --git a/lib/b.g.dart b/lib/b.g.dart
--- a/lib/b.g.dart
+++ b/lib/b.g.dart
@@ -1,0 +1,2 @@
+gen
+gen
diff --git a/test/t_test.dart b/test/t_test.dart
--- a/test/t_test.dart
+++ b/test/t_test.dart
@@ -1,0 +1,1 @@
+t
"""


class DiffCov(unittest.TestCase):
    def test_diff_only_lib_non_generated(self):
        ch = diffcov.parse_diff(DIFF)
        self.assertEqual(list(ch), ["lib/a.dart"])
        self.assertEqual(set(ch["lib/a.dart"]), {2, 3, 4, 20})
        self.assertEqual(ch["lib/a.dart"][20], "new")

    def test_evaluate_counts_only_measured_lines(self):
        ch = diffcov.parse_diff(DIFF)
        cov = {"lib/a.dart": {2: 1, 3: 0, 4: 5}}  # satır 20 ölçülmemiş (yorum/örtük) → sayılmaz
        measured, hit, pct, missing = diffcov.evaluate(cov, ch)
        self.assertEqual((measured, hit), (3, 2))
        self.assertAlmostEqual(pct, 66.666, places=2)
        self.assertEqual(missing, {"lib/a.dart": [3]})

    def test_no_measured_lines_is_none(self):
        self.assertIsNone(diffcov.evaluate({}, {})[2])

    def test_file_absent_from_lcov_counts_as_uncovered(self):
        # YÜKSEK bulgu: lcov'da hiç yer almayan değişen dosya sessizce atlanmaz; kod satırları kapsanmamış sayılır.
        ch = diffcov.parse_diff(DIFF)  # a.dart: 4 kod satırı
        measured, hit, pct, missing = diffcov.evaluate({}, ch)
        self.assertEqual((measured, hit, pct), (4, 0, 0.0))
        self.assertEqual(missing, {"lib/a.dart": [2, 3, 4, 20]})
        # yorum/import/boş satırlar sayılmaz
        only_comments = diffcov.parse_diff("+++ b/lib/c.dart\n@@ -0,0 +1,3 @@\n+// yorum\n+import 'x.dart';\n+\n")
        self.assertIsNone(diffcov.evaluate({}, only_comments)[2])

    def test_lcov_merge_takes_max_and_abs_paths(self):
        with tempfile.TemporaryDirectory() as d:
            a, b = Path(d, "a.info"), Path(d, "b.info")
            a.write_text("SF:lib/a.dart\nDA:2,0\nDA:3,0\nend_of_record\n")
            b.write_text("SF:lib/a.dart\nDA:2,4\nend_of_record\n")
            cov = diffcov.parse_lcov([a, b])
        self.assertEqual(cov["lib/a.dart"], {2: 4, 3: 0})
        self.assertEqual(diffcov.normalize("/r/lib/a.dart", "/r"), "lib/a.dart")


class CliWithRepo(unittest.TestCase):
    def run_cli(self, repo, lcov, extra=()):
        return subprocess.run([sys.executable, "-I", str(TOOL / "ci_local_diffcov.py"), "--repo", str(repo), "--lcov", str(lcov), *extra],
                              capture_output=True, text=True)

    def git(self, repo, *a):
        subprocess.run(["git", "-C", str(repo), "-c", "user.email=t@t", "-c", "user.name=t", "-c", "commit.gpgsign=false", *a],
                       check=True, capture_output=True)

    def test_threshold_pass_fail_and_unrun(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d, "r")
            (repo / "lib").mkdir(parents=True)
            self.git(repo, "init", "-q", "-b", "main")
            (repo / "lib" / "a.dart").write_text("a\n")
            self.git(repo, "add", "--", "lib/a.dart")
            self.git(repo, "commit", "-q", "-m", "base")
            self.git(repo, "checkout", "-q", "-b", "dal")
            (repo / "lib" / "a.dart").write_text("a\nb\nc\nd\ne\n")  # satır 2..5 eklendi
            self.git(repo, "add", "--", "lib/a.dart")
            self.git(repo, "commit", "-q", "-m", "degisim")
            ok = Path(d, "ok.info"); ok.write_text("SF:lib/a.dart\nDA:2,1\nDA:3,1\nDA:4,1\nDA:5,1\nend_of_record\n")
            low = Path(d, "low.info"); low.write_text("SF:lib/a.dart\nDA:2,1\nDA:3,0\nDA:4,0\nDA:5,0\nend_of_record\n")
            r = self.run_cli(repo, ok); self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            self.assertIn("= %100.0", r.stdout)
            r = self.run_cli(repo, low); self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
            self.assertIn("kapsanmayan: lib/a.dart:3,4,5", r.stdout)
            r = self.run_cli(repo, Path(d, "yok.info")); self.assertEqual(r.returncode, 77)
            r = self.run_cli(repo, ok, ("--base", "olmayan-dal")); self.assertEqual(r.returncode, 77)
            # lcov'da hiç olmayan yeni dosya: kapı düşer (eskiden sessiz geçerdi)
            (repo / "lib" / "b.dart").write_text("void f() {\n  g();\n}\n")
            self.git(repo, "add", "--", "lib/b.dart")
            self.git(repo, "commit", "-q", "-m", "yeni dosya")
            r = self.run_cli(repo, ok); self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
            self.assertIn("lib/b.dart", r.stdout)


class License(unittest.TestCase):
    LOCK = """packages:
  good:
    dependency: transitive
    source: hosted
    version: "1.0.0"
  bad:
    dependency: "direct main"
    source: hosted
    version: "2.0.0"
  devonly:
    dependency: "direct dev"
    source: hosted
    version: "3.0.0"
  mpl:
    dependency: transitive
    source: hosted
    version: "1.0.0"
  localpkg:
    dependency: "direct main"
    source: path
    version: "0.0.1"
"""

    def test_parse_lock_only_hosted(self):
        names = [p["name"] for p in lic.parse_lock(self.LOCK)]
        self.assertEqual(names, ["good", "bad", "devonly", "mpl"])

    def run_cli(self, cache, lock, allow=None):
        args = [sys.executable, "-I", str(TOOL / "license_check.py"), "--lock", str(lock), "--cache", str(cache)]
        if allow:
            args += ["--allow", str(allow)]
        return subprocess.run(args, capture_output=True, text=True)

    def test_copyleft_denied_dev_skipped_allowlist(self):
        with tempfile.TemporaryDirectory() as d:
            cache = Path(d, "hosted", "pub.dev")
            for name, ver, text in (("good", "1.0.0", "BSD 3-Clause License\nRedistribution and use..."),
                                    ("bad", "2.0.0", "GNU GENERAL PUBLIC LICENSE\nVersion 3"),
                                    ("devonly", "3.0.0", "GNU GENERAL PUBLIC LICENSE"),
                                    ("mpl", "1.0.0", "Mozilla Public License Version 2.0\nSecondary License: GNU Affero General Public License")):
                (cache / f"{name}-{ver}").mkdir(parents=True)
                (cache / f"{name}-{ver}" / "LICENSE").write_text(text)
            lock = Path(d, "pubspec.lock"); lock.write_text(self.LOCK)
            r = self.run_cli(Path(d), lock)
            self.assertEqual(r.returncode, 1, r.stdout)
            self.assertIn("YASAK lisans: bad 2.0.0 → GPL", r.stdout)
            self.assertNotIn("devonly", r.stdout)
            allow = Path(d, "allow.txt"); allow.write_text("# gerekçe\nbad\n")
            self.assertEqual(self.run_cli(Path(d), lock, allow).returncode, 0)

    def test_unchecked_packages_make_step_unrun_and_counts_printed(self):
        with tempfile.TemporaryDirectory() as d:
            cache = Path(d, "hosted", "pub.dev")
            (cache / "good-1.0.0").mkdir(parents=True)
            (cache / "good-1.0.0" / "LICENSE").write_text("MIT License")
            (cache / "bad-2.0.0").mkdir(parents=True)          # lisans dosyası yok
            (cache / "mpl-1.0.0").mkdir(parents=True)
            (cache / "mpl-1.0.0" / "LICENSE").write_text("Mozilla Public License Version 2.0")
            lock = Path(d, "pubspec.lock"); lock.write_text(self.LOCK)   # devonly önbellekte yok ama dev → atlanır
            r = self.run_cli(Path(d), lock)
            self.assertEqual(r.returncode, 77, r.stdout + r.stderr)
            self.assertIn("okunan=2 lisanssiz=1 onbellekte-yok=0 yasakli=0", r.stdout)
            (cache / "bad-2.0.0" / "LICENSE").write_text("MIT")
            self.assertEqual(self.run_cli(Path(d), lock).returncode, 0)
            import shutil
            shutil.rmtree(cache / "mpl-1.0.0")                  # önbellekte olmayan paket
            r = self.run_cli(Path(d), lock)
            self.assertEqual(r.returncode, 77)
            self.assertIn("onbellekte-yok=1", r.stdout)

    def test_library_gpl_and_cc_nc_denied(self):
        with tempfile.TemporaryDirectory() as d:
            cache = Path(d, "hosted", "pub.dev")
            for name, ver, text in (("good", "1.0.0", "GNU Library General Public License\nVersion 2"),
                                    ("bad", "2.0.0", "Creative Commons Attribution-NonCommercial 4.0"),
                                    ("mpl", "1.0.0", "MIT")):
                (cache / f"{name}-{ver}").mkdir(parents=True)
                (cache / f"{name}-{ver}" / "LICENSE").write_text(text)
            lock = Path(d, "pubspec.lock"); lock.write_text(self.LOCK)
            r = self.run_cli(Path(d), lock)
            self.assertEqual(r.returncode, 1, r.stdout)
            self.assertIn("good 1.0.0 → LGPL", r.stdout)
            self.assertIn("bad 2.0.0 → CC-NC", r.stdout)

    def test_missing_cache_is_unrun(self):
        with tempfile.TemporaryDirectory() as d:
            lock = Path(d, "pubspec.lock"); lock.write_text(self.LOCK)
            self.assertEqual(self.run_cli(Path(d, "yok"), lock).returncode, 77)


if __name__ == "__main__":
    unittest.main()
