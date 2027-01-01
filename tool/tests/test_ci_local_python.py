#!/usr/bin/env python3
"""LIFE-025 — tool/ci_local_diffcov.py ve tool/license_check.py birim testleri (flutter/ağ gerekmez)."""
import importlib.util
import json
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
comp = load("component_check", "component_check.py")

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

    def test_const_part_is_left_out_and_named(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d, "r")
            (repo / "lib").mkdir(parents=True)
            self.git(repo, "init", "-q", "-b", "main")
            (repo / "lib" / "l10n.dart").write_text(ConstPartFiles.LIB)
            self.git(repo, "add", "--", "lib")
            self.git(repo, "commit", "-q", "-m", "base")
            self.git(repo, "checkout", "-q", "-b", "dal")
            (repo / "lib" / "l10n_en.dart").write_text(ConstPartFiles.PART)
            self.git(repo, "add", "--", "lib")
            self.git(repo, "commit", "-q", "-m", "veri")
            ran = Path(d, "ran.info"); ran.write_text("SF:lib/l10n.dart\nDA:5,2\nend_of_record\n")
            idle = Path(d, "idle.info"); idle.write_text("SF:lib/l10n.dart\nDA:5,0\nend_of_record\n")
            r = self.run_cli(repo, ran); self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            self.assertIn("dışarıda bırakıldı", r.stdout)
            self.assertIn("lib/l10n_en.dart", r.stdout)
            r = self.run_cli(repo, idle); self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
            self.assertNotIn("dışarıda bırakıldı", r.stdout)
            self.assertIn("kapsanmayan: lib/l10n_en.dart", r.stdout)
            # Metin HEAD'den okunur: commit'lenmemiş hâl sonucu değiştirmez.
            (repo / "lib" / "l10n_en.dart").write_text(ConstPartFiles.PART + "int f() => 1;\n")
            r = self.run_cli(repo, ran); self.assertEqual(r.returncode, 0, r.stdout + r.stderr)


class ConstPartFiles(unittest.TestCase):
    """L2-197: kayıt üretemeyen sabit veri `part` dosyası dışarıda kalır; ona benzeyen her şey eskisi gibi sayılır."""

    LIB = "library;\n\nimport 'dart:core';\npart 'l10n_en.dart';\nString? text(String key) => {..._en}[key];\n"
    PART = """// başlık
part of 'l10n.dart';

/* iç /* içe */ yorum */
const Map<String, String> _en = {
  // ── grup ──
  'a.title': 'It\\'s '
      "fine; class X { get y => 1; }",
  'b': r'$ham', 'c': '''çok
satır''',
};
"""
    F, L = "lib/l10n_en.dart", "lib/l10n.dart"

    def left(self, part=None, lib=None, cov=None, more=None):
        files = {self.F: self.PART if part is None else part, self.L: self.LIB if lib is None else lib, **(more or {})}
        files = {k: v for k, v in files.items() if v is not False}
        changed = {self.F: dict(enumerate((files[self.F]).splitlines(), 1))}
        return list(diffcov.leave_out({self.L: {5: 1}} if cov is None else cov, changed, files.get))

    def test_proper_part_is_left_out(self):
        self.assertEqual(self.left(), [self.F])
        for data in ("const _en = <String>['a', 'b'];", "const List<Map<String, int?>> _en = [{'a': -1}, const {}];",
                     "const bool _en = true;", "const _en = 1.5e3;", "const Set<String> _en = {'a', 'b',};"):
            self.assertEqual(self.left(part=f"part of 'l10n.dart';\n{data}\n"), [self.F], data)

    def test_other_content_counts(self):
        extra = {
            "function": "String f() {\n  return 'x';\n}",
            "arrow": "int f() => 1;",
            "getter": "int get g => 1;",
            "class with constructor body": "class A {\n  A() {\n    print(1);\n  }\n}",
            "enum": "enum E { a; int f() => 1; }",
            "extension": "extension X on int { int f() => 1; }",
            "final": "final int n = 1;",
            "late": "late int n;",
            "late final": "late final int n = 1;",
            "var": "var n = 1;",
            "typedef": "typedef T = int;",
            "second part of": "part of 'l10n.dart';",
            "import": "import 'dart:io';",
            "annotation": "@deprecated\nconst n = 1;",
        }
        for label, code in extra.items():
            with self.subTest(label):
                self.assertEqual(self.left(part=self.PART + code + "\n"), [])

    def test_values_that_are_not_plain_data_count(self):
        for value in ("() => 1", "{'a': () => 1}", "[f]", "{'a': _other}", "A()", "const A('x')", "'$x'", "'${x}'",
                      "1 + 2", "[if (true) 1]", "[...x]", "'a'.length", "#a", "(1, 2)", "true ? 1 : 2"):
            with self.subTest(value):
                self.assertEqual(self.left(part=f"part of 'l10n.dart';\nconst _en = {value};\n"), [])

    def test_non_const_map_counts(self):
        self.assertEqual(self.left(part=self.PART.replace("const Map", "final Map")), [])
        self.assertEqual(self.left(part=self.PART.replace("const Map", "Map")), [])

    def test_normal_const_file_and_export_only_file_count(self):
        self.assertEqual(self.left(part="const Map<String, String> _en = {'a': 'b'};\n"), [])
        self.assertEqual(self.left(part="export 'l10n.dart';\n"), [])
        self.assertEqual(self.left(part="part of 'l10n.dart';\n// boş\n"), [])
        self.assertEqual(self.left(part=""), [])

    def test_unreadable_syntax_counts(self):
        for part in (self.PART + "'açık", self.PART + "/* açık", self.PART.replace("};", "}"), self.PART.replace("};", "];"),
                     self.PART + "const ş = 1;", self.PART + ";", self.PART[:-4], "﻿" + self.PART):
            self.assertEqual(self.left(part=part), [])
        self.assertEqual(self.left(lib=self.LIB + "void f() { 'açık\n"), [])
        self.assertEqual(self.left(lib=self.LIB + "void f() {\n"), [])

    def test_lone_carriage_return_counts(self):
        # Dart'ta tek başına CR de // yorumunu bitirir: ardındaki işlev gerçek koddur.
        self.assertEqual(self.left(part=self.PART + "// not\rint f(int x) => x + 1;\n"), [])
        self.assertEqual(self.left(lib=self.LIB + "// not\rint _en2 = 1;\n"), [])
        self.assertEqual(self.left(part=self.PART.replace("\n", "\r\n")), [self.F])

    def test_library_without_record_or_run_line_counts(self):
        self.assertEqual(self.left(cov={}), [])
        self.assertEqual(self.left(cov={self.L: {}}), [])
        self.assertEqual(self.left(cov={self.L: {5: 0}}), [])
        self.assertEqual(self.left(cov={"lib/x/l10n.dart": {5: 1}}), [])

    def test_part_with_its_own_record_is_judged_by_it(self):
        self.assertEqual(self.left(cov={self.L: {5: 1}, self.F: {5: 0}}), [])

    def test_missing_or_foreign_library_counts(self):
        self.assertEqual(self.left(lib=False), [])
        for line in ("", "// part 'l10n_en.dart';\n", "part 'other.dart';\n", "part 'x/l10n_en.dart';\n",
                     "const s = \"part 'l10n_en.dart';\";\n"):
            with self.subTest(line):
                self.assertEqual(self.left(lib=self.LIB.replace("part 'l10n_en.dart';\n", line)), [])

    def test_part_of_with_library_name_or_package_path_counts(self):
        for of in ("app.l10n", "l10n", "'package:lifeos/l10n.dart'", "'../lib2/l10n.dart'", "'/lib/l10n.dart'"):
            with self.subTest(of):
                self.assertEqual(self.left(part=self.PART.replace("'l10n.dart'", of)), [])

    def test_every_const_name_must_be_read_in_code(self):
        def lib(code):
            return "part 'l10n_en.dart';\n" + code + "\n"

        read = ("final m = {..._en};", "f() => _en['a'];", "f() { return _en; }", "f() => g(1, _en);", "f() => _en.length;",
                "f() => '${_en}';", "f() => 'x $_en';", "final x = _en;", "f() { for (final e in _en) {} }")
        unread = ("", "// _en", "/* _en */", "/// [_en]\nint x = 1;", "f() => '_en';", "f() => r'$_en';", "f() => a._en;",
                  "f() => g(_en: 1);", "f() => #_en;", "f() => _en2;", "f(_en) => _en;", "f(String _en) { return _en; }",
                  "f() { final _en = 1; return _en; }", "f() { String _en; return _en; }", "f(List<int> _en) => _en;",
                  "f(int? _en) => _en;", "f() { _en = 1; return _en; }", "void f(_en);", "enum E { _en, b }",
                  "f() { g(_en); }")
        for code in read:
            with self.subTest(code):
                self.assertEqual(self.left(lib=lib(code)), [self.F])
        for code in unread:
            with self.subTest(code):
                self.assertEqual(self.left(lib=lib(code)), [])
        # Aynı adla ikinci tanım: gövdedeki okuma sabiti değil onu okur.
        shadowed = ("enum L { tr, _en; bool get x => this == _en; }", "enum L { _en.a(1); const L.a(int i); f() => _en; }",
                    "enum L { _en(1); const L(int i); f() => _en; }",
                    "class A { final String tr, _en; A(this.tr, this._en); String g() => _en; }",
                    "f([_en]) => _en;", "f({_en}) => _en;", "f({_en = 1}) => _en;", "f(a, [b, _en]) => _en;",
                    "f() { final (tr, _en) = g(); return _en; }", "f() { final (tr, _en) = g(); return 1; }",
                    "f() { var [a, _en] = g(); return _en; }", "f() { final [a, ..._en] = g(); return _en; }",
                    "f() { final [a, [b, ..._en]] = g(); return _en; }",
                    "f() { final {'a': _en} = g(); return _en; }", "f() { final A(x: _en) = g(); return _en; }",
                    "f() { final A(:_en) = g(); return _en; }", "f() { for (final (i, _en) in g()) { h(i); } }",
                    "f() { for (final [i, ..._en] in g()) { h(i); } }", "f() { for (final _en in g()) { h(1, _en); } }",
                    "f() { if (g() case (var a, var _en)) { return _en; } }",
                    "class A { final x; A(_en) : x = _en; }", "class A extends B { final x; A(super._en) : x = _en; }",
                    "class A { A(_en); f() => 1; }", "class A { A.b(_en); }", "class A { _en() => 1; g() => h(_en); }",
                    "f() { (int, int) _en; return _en; }", "f(g(_en)) => g(1);", "f() { try {} catch (_en) { return _en; } }",
                    "f() { try {} catch (e, _en) { return _en; } }", "f<_en>() => _en;", "f() { _en: while (true) {} }",
                    "f() => (_en) => _en;", "f() { _en() => 1; return _en; }", "class A { get _en => 1; f() => _en; }")
        for code in shadowed:
            with self.subTest(code):
                self.assertEqual(self.left(lib=lib(code)), [])
                self.assertEqual(self.left(lib=lib("g2() => _en;\n" + code)), [])
        # İki sabitten biri okunmuyorsa dosyanın tamamı sayılır.
        self.assertEqual(self.left(part=self.PART + "const _unused = 1;\n"), [])

    def test_read_in_another_part(self):
        lib = "part 'l10n_en.dart';\npart 'b.dart';\n"
        reader = "part of 'l10n.dart';\nf() => _en['a'];\n"
        self.assertEqual(self.left(lib=lib, more={"lib/b.dart": reader}), [self.F])
        self.assertEqual(self.left(lib=lib), [])  # sayılan parça yok
        self.assertEqual(self.left(lib=lib, more={"lib/b.dart": "f() => _en['a'];\n"}), [])  # parça değil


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
        if not allow:  # örnek MPL paketi gerçek kayıttaki gibi gerekçeli istisnadır (L2-197)
            allow = Path(lock).with_name("allow_mpl.txt")
            allow.write_text("mpl MPL-2.0  # gerekçe\nlocalpkg\n")
        args += ["--allow", str(allow)]
        return subprocess.run(args, capture_output=True, text=True)

    def test_copyleft_denied_also_for_dev_entries_allowlist(self):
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
            self.assertIn("YASAK lisans: devonly 3.0.0 → GPL", r.stdout)  # çalışma zamanı paketi de `direct dev` görünebilir
            allow = Path(d, "allow.txt"); allow.write_text("# gerekçe\nbad\ndevonly\nmpl MPL-2.0\nlocalpkg\n")
            self.assertEqual(self.run_cli(Path(d), lock, allow).returncode, 0)

    def test_unchecked_packages_make_step_unrun_and_counts_printed(self):
        with tempfile.TemporaryDirectory() as d:
            cache = Path(d, "hosted", "pub.dev")
            (cache / "good-1.0.0").mkdir(parents=True)
            (cache / "good-1.0.0" / "LICENSE").write_text("MIT License")
            (cache / "bad-2.0.0").mkdir(parents=True)          # lisans dosyası yok
            (cache / "mpl-1.0.0").mkdir(parents=True)
            (cache / "mpl-1.0.0" / "LICENSE").write_text("Mozilla Public License Version 2.0")
            (cache / "devonly-3.0.0").mkdir(parents=True)
            (cache / "devonly-3.0.0" / "LICENSE").write_text("MIT License")
            lock = Path(d, "pubspec.lock"); lock.write_text(self.LOCK)
            r = self.run_cli(Path(d), lock)
            self.assertEqual(r.returncode, 77, r.stdout + r.stderr)
            self.assertIn("okunan=3 lisanssiz=1 onbellekte-yok=0 yasakli=0", r.stdout)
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

    def one(self, text, allow="# boş\n", nested=None):
        """Tek paketli kilit: çıkış kodu ve çıktı."""
        with tempfile.TemporaryDirectory() as d:
            pkg = Path(d, "hosted", "pub.dev", "good-1.0.0")
            pkg.mkdir(parents=True)
            (pkg / "LICENSE").write_text(text)
            for rel, body in (nested or {}).items():
                (pkg / rel).parent.mkdir(parents=True, exist_ok=True)
                (pkg / rel).write_text(body)
            lock = Path(d, "pubspec.lock"); lock.write_text(self.LOCK.split("  bad:")[0])
            allow_file = Path(d, "allow.txt"); allow_file.write_text(allow)
            r = self.run_cli(Path(d), lock, allow_file)
            return r.returncode, r.stdout

    def test_unknown_licence_text_fails(self):
        for text in ("", "All rights reserved.", "Example Corp Software Licence Agreement\nYou may not redistribute.",
                     "See the MIT licence elsewhere", "TODO: Add your license here."):
            with self.subTest(text):
                code, out = self.one(text)
                self.assertEqual(code, 1, out)
                self.assertRegex(out, r"good 1\.0\.0 → (KISITLI|TANINMAYAN)" if "redistribute" in text else r"good 1\.0\.0 → TANINMAYAN")
        for text in ("Permission is hereby granted, free of\ncharge, to any person", "Apache License\n   Version 2.0, January 2004",
                     "Permission to use, copy, modify, and/or distribute this software"):
            self.assertEqual(self.one(text)[0], 0, text)

    def test_weak_copyleft_needs_its_own_exception(self):
        for text, label in (("Mozilla Public License Version 2.0", "MPL-2.0"), ("Eclipse Public License - v 2.0", "EPL"),
                            ("EUROPEAN UNION PUBLIC LICENCE v. 1.2", "EUPL"), ("Creative Commons Attribution-ShareAlike 4.0", "CC-BY-SA")):
            with self.subTest(label):
                self.assertIn(f"good 1.0.0 → {label}", self.one(text)[1])
                self.assertEqual(self.one(text, f"good {label}  # gerekçe\n")[0], 0)
        # İstisna yalnız yazılı lisansı bağışlar: paket GPL'e geçerse düşer.
        self.assertEqual(self.one("GNU GENERAL PUBLIC LICENSE", "good MPL-2.0\n")[0], 1)

    def test_restriction_behind_a_permissive_phrase_fails(self):
        for text in ("Redistribution and use are permitted for non-commercial purposes only", "MIT License\nYou may not redistribute.",
                     "Permission is hereby granted, free of charge, for NON-COMMERCIAL use", "Licensed under GPL-3.0.\nRedistribution and use"):
            self.assertEqual(self.one(text)[0], 1, text)

    def test_package_from_git_or_path_fails(self):
        with tempfile.TemporaryDirectory() as d:
            pkg = Path(d, "hosted", "pub.dev", "good-1.0.0")
            pkg.mkdir(parents=True)
            (pkg / "LICENSE").write_text("Apache License, Version 2.0")
            good = self.LOCK.split("  bad:")[0]
            lock = Path(d, "pubspec.lock")
            for source in ("git", "path"):
                lock.write_text(good + f'  fork:\n    dependency: "direct main"\n    source: {source}\n    version: "1.0.0"\n')
                r = self.run_cli(Path(d), lock)
                self.assertEqual(r.returncode, 1, r.stdout)
                self.assertIn("YASAK lisans: fork", r.stdout)
            allow = Path(d, "allow.txt"); allow.write_text("fork  # gerekçe\n")
            self.assertEqual(self.run_cli(Path(d), lock, allow).returncode, 0)

    def test_own_package_is_allowed_only_at_its_recorded_place(self):
        with tempfile.TemporaryDirectory() as d:
            pkg = Path(d, "hosted", "pub.dev", "good-1.0.0")
            pkg.mkdir(parents=True)
            (pkg / "LICENSE").write_text("Apache License, Version 2.0")
            lock = Path(d, "pubspec.lock")
            allow = Path(d, "allow.txt"); allow.write_text("own path:rust  # gerekçe\n")
            for source, path, relative, code in (("path", "rust", "true", 0), ("path", "vendor/x", "true", 1), ("path", "../rust", "true", 1),
                                                 ("path", "/x/rust", "false", 1), ("git", "rust", "true", 1)):
                with self.subTest(source=source, path=path):
                    lock.write_text(self.LOCK.split("  bad:")[0] + f'  own:\n    dependency: "direct main"\n    description:\n      path: {path}\n'
                                    f'      relative: {relative}\n    source: {source}\n    version: "0.0.1"\n')
                    r = self.run_cli(Path(d), lock, allow)
                    self.assertEqual(r.returncode, code, r.stdout)

    def test_copyleft_behind_a_permissive_text_fails(self):
        mit = "Permission is hereby granted, free of charge\n"
        self.assertEqual(self.one(mit + "x\n" * 15000 + "GNU GENERAL PUBLIC LICENSE\n")[0], 1)
        gpl = {"src/vendor/COPYING": "GNU LESSER GENERAL PUBLIC LICENSE"}
        self.assertIn("→ LGPL", self.one(mit, nested=gpl)[1])
        self.assertEqual(self.one(mit, nested={"example/LICENSE": "GNU GENERAL PUBLIC LICENSE"})[0], 0)  # pakete girmez


class Components(unittest.TestCase):
    """L2-197 (Y11): kayıtsız, izinsiz, değişmiş ya da artık olmayan bileşen kapıyı düşürür."""

    PUBSPEC = "name: x\nflutter:\n  generate: true\n\n  assets:\n    - assets/brand/\n    # yorum\n    - assets/f.ttf\n\nother:\n  - a\n"
    PINS = {"pins": [{"identity": "swiftpkg", "state": {"version": "1.0.0"}}], "version": 2}
    TREE = """releaseRuntimeClasspath - Runtime classpath of /release.
+--- project :sentry_flutter
|    +--- io.sentry:sentry:8.1.0
|    |    \\--- org.old:lib:1.0 -> org.fresh:lib:2.0
|    \\--- androidx.core:core:1.2.0 -> 1.18.0 (*)
\\--- com.google.mlkit:text-recognition:{strictly 16.0.1} -> 16.0.1 (c)
"""
    GRADLE = {"io.sentry:sentry": {"licence": "MIT"}, "org.fresh:lib": {"licence": "MIT"}, "androidx.*": {"licence": "Apache-2.0"},
              "com.google.mlkit:text-recognition": {"licence": "Google ML Kit terms", "exception": "gerekçe"}}

    def setUp(self):
        import hashlib
        t = tempfile.TemporaryDirectory()
        self.addCleanup(t.cleanup)
        self.root, self.rules = Path(t.name, "app"), Path(t.name, "policy")
        self.write("pubspec.yaml", self.PUBSPEC)
        self.write("assets/brand/logo.png", "logo")
        self.write("assets/f.ttf", "yazı tipi")
        self.write("ios/Runner.xcodeproj/x/Package.resolved", json.dumps(self.PINS))
        self.write("ios/Podfile.lock", "PODS:\n  - Flutter (1.0.0)\n  - PodA/Core (1.0):\n    - PodA/Base\n\nDEPENDENCIES:\n  - Flutter\n")
        self.write("supabase/functions/a/deno.lock", json.dumps({"npm": {"@s/js@2.0.0_ws@8.1.0": {}, "ws@8.1.0": {}}}))
        self.write("supabase/functions/a/index.ts", 'import { x } from "npm:jose@5.9.6";\n')
        self.write("supabase/functions/a/x_test.ts", 'import { x } from "npm:only-test@1.0.0";\n')
        sha = lambda b: hashlib.sha256(b.encode()).hexdigest()  # noqa: E731 (one-line helper of this test)
        ok = {"licence": "MIT"}
        self.reg = {"allowed_licences": ["MIT", "Apache-2.0"], "swift": {"swiftpkg": ok}, "pods": {"PodA": ok},
                    "functions": {"@s/js": ok, "ws": ok, "jose": ok}, "gradle": self.GRADLE,
                    "assets": {"assets/brand/logo.png": {**ok, "sha256": sha("logo")}, "assets/f.ttf": {**ok, "sha256": sha("yazı tipi")}}}

    def write(self, rel, text):
        p = self.root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8")

    def check(self, *args):
        self.rules.mkdir(exist_ok=True)
        (self.rules / "components.json").write_text(json.dumps(self.reg))
        (self.rules / "third_party_deny.json").write_text((TOOL / "policy/third_party_deny.json").read_text())
        r = subprocess.run([sys.executable, "-I", "-B", str(TOOL / "component_check.py"), "--root", str(self.root), "--rules", str(self.rules),
                            *args], capture_output=True, text=True)
        self.assertEqual(r.returncode, 1 if "BİLEŞEN " in r.stdout else 0, r.stdout + r.stderr)
        return r.stdout

    def tree(self, text):
        p = self.root / "tree.txt"
        p.write_text(text, encoding="utf-8")
        return self.check("--gradle", str(p))

    def test_registered_components_pass(self):
        self.assertIn("swift=1 pods=1 hooks=0 functions=3 assets=2 bulgu=0", self.check())
        self.assertIn("gradle=4 bulgu=0", self.tree(self.TREE))

    def test_unregistered_component_fails(self):
        self.PINS["pins"].append({"identity": "NewSwift"})
        self.addCleanup(self.PINS["pins"].pop)
        self.write("ios/Runner.xcodeproj/x/Package.resolved", json.dumps(self.PINS))
        self.write("ios/Podfile.lock", "PODS:\n  - PodA (1.0)\n  - \"PodB+X (1.0)\"\n")
        self.write("supabase/functions/b/index.ts", 'const m = await import("jsr:@std/new@1");\nimport "https://cdn.example/x.js";\nimport "npm:left@1";\n')
        self.write("assets/brand/new.png", "x")
        self.write("ios/Runner/ding.caf", "x")
        self.write("android/app/src/main/assets/t/new.traineddata", "x")
        out = self.check()
        for line in ("swift: newswift: izin", "pods: PodB+X: izin", "functions: jsr:@std/new: izin", "functions: cdn.example: izin",
                     "functions: left: izin", "assets: assets/brand/new.png: izin", "assets: ios/Runner/ding.caf: izin",
                     "assets: android/app/src/main/assets/t/new.traineddata: izin"):
            self.assertIn(line, out)
        out = self.tree(self.TREE + "\\--- org.other:thing:1.0\n")
        self.assertIn("gradle: org.other:thing: izin kaydı yok", out)

    def test_native_library_chosen_by_a_build_hook_needs_a_record(self):
        spec = (self.root / "pubspec.yaml").read_text(encoding="utf-8")
        self.write("pubspec.yaml", spec + "\nhooks:\n  user_defines:\n    sqlite3:\n      source: other\n")
        self.assertIn("hooks: sqlite3:other: izin kaydı yok", self.check())
        self.reg["hooks"] = {"sqlite3:other": {"licence": "MIT"}}
        self.assertIn("hooks=1", self.check())
        self.assertNotIn("BİLEŞEN", self.check())
        self.write("pubspec.yaml", spec + "\nhooks:\n  user_defines:\n    sqlite3:\n      path: x.so\n")
        self.assertIn("hooks: okunamadı", self.check())

    def test_framework_resolution_copy_and_script_imports_are_seen(self):
        self.write("ios/Frameworks/Ads.xcframework/ios-arm64/Ads.framework/Ads", "x")
        self.write("assets/brand/2.0x/logo.png", "x")
        self.write("supabase/functions/b/x.js", 'import "npm:left@1";\nawait import(`npm:right@1`);\n')
        out = self.check()
        for line in ("Ads.framework/Ads: izin", "assets/brand/2.0x/logo.png: izin", "functions: left: izin", "functions: right: izin"):
            self.assertIn(line, out)

    def test_copyleft_unknown_or_unreasoned_licence_fails(self):
        for lic, extra, bad in (("GPL-3.0", {}, True), ("UNKNOWN", {}, True), ("", {}, True), ("UNKNOWN", {"exception": "gerekçe"}, True),
                                ("LGPL-2.1", {"exception": " "}, True), ("MPL-2.0", {"exception": "gerekçe"}, False)):
            with self.subTest(lic=lic, extra=extra):
                self.reg["swift"]["swiftpkg"] = {"licence": lic, **extra}
                self.assertEqual("BİLEŞEN swift: swiftpkg" in self.check(), bad)

    def test_changed_asset_and_stale_record_fail(self):
        self.write("assets/f.ttf", "başka yazı tipi")
        self.reg["pods"]["Gone"] = {"licence": "MIT"}
        out = self.check()
        self.assertIn("assets: assets/f.ttf: dosya değişmiş", out)
        self.assertIn("pods: Gone: bayat kayıt", out)

    def test_ad_or_analytics_component_fails_even_when_registered(self):
        self.reg["gradle"] = {**self.GRADLE, "com.google.android.gms:play-services-ads": {"licence": "MIT"}}
        self.assertIn("reklam/analitik", self.tree(self.TREE + "\\--- com.google.android.gms:play-services-ads:1.0\n"))

    def test_unreadable_source_is_not_clean(self):
        for text in ("", "releaseRuntimeClasspath\nNo dependencies\n", self.TREE + "\\--- org.x:y:1.0 FAILED\n",
                     self.TREE.replace("releaseRuntimeClasspath", "debugRuntimeClasspath"), self.TREE + "\\--- tuhaf\n"):
            self.assertIn("gradle: okunamadı", self.tree(text))
        self.write("ios/Runner.xcodeproj/x/Package.resolved", "{}")
        self.write("ios/Podfile.lock", "bozuk")
        self.write("supabase/functions/a/deno.lock", "{")
        self.write("pubspec.yaml", self.PUBSPEC + "  fonts:\n    - family: X\n")
        out = self.check()
        for kind in ("swift", "pods", "functions", "assets"):
            self.assertIn(f"{kind}: okunamadı", out)

    def test_real_register_matches_the_repository(self):
        r = subprocess.run([sys.executable, "-I", "-B", str(TOOL / "component_check.py")], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertEqual(comp.npm_name("@a/b@1.0.0_c@2"), "@a/b")


if __name__ == "__main__":
    unittest.main()
