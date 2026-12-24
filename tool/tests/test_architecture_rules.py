#!/usr/bin/env python3
"""LIFE-149 — tool/architecture_rules.py sözleşme testi (sahte lib ağaçları; flutter/rg gerekmez).

Koşu: python3 -I tool/tests/test_architecture_rules.py
"""
import contextlib
import importlib.util
import io
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = importlib.util.spec_from_file_location("architecture_rules", os.path.join(HERE, "..", "architecture_rules.py"))
AR = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(AR)


def make_repo(files):
    """files: {lib'e göre yol: içerik} -> geçici depo kökü (lib/ altında)."""
    tmp = tempfile.TemporaryDirectory()
    for rel, text in files.items():
        path = os.path.join(tmp.name, "lib", rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as fh:
            fh.write(text)
    os.makedirs(os.path.join(tmp.name, "tool"), exist_ok=True)
    return tmp


def run(root, *extra):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        rc = AR.main(["--root", root, *extra])
    return rc, out.getvalue()


def imp(path):
    return "import 'package:lifeos/%s';\n" % path


class RuleTests(unittest.TestCase):
    def violations(self, files):
        with make_repo(files) as root:
            found, sizes, cycles, _n = AR.collect(root)
            return {(r, s, t) for r, s, t in found}, sizes, cycles

    def test_each_rule_fires(self):
        cases = [
            ("DOM-CORE", {"domain/a.dart": imp("core/x.dart"), "core/x.dart": ""}),
            ("DOM-UP", {"domain/a.dart": imp("features/f/presentation/p.dart")}),
            ("APP-PRES", {"application/a.dart": imp("features/f/presentation/p.dart")}),
            ("APP-UP", {"application/a.dart": imp("app/di/x.dart")}),
            ("CORE-FEAT", {"core/a.dart": imp("features/f/domain/d.dart")}),
            ("CORE-APP", {"core/a.dart": imp("app/router.dart")}),
            ("DATA-FEAT", {"data/a.dart": imp("features/f/domain/d.dart")}),
            ("DATA-APP", {"data/a.dart": imp("app/di/x.dart")}),
            ("SHARED-FEAT", {"shared/a.dart": imp("features/f/domain/d.dart")}),
            ("PRES-STORE", {"features/f/presentation/p.dart": "import 'package:drift/drift.dart';\n"}),
            ("PRES-STORE", {"features/f/screens/s.dart": "import 'package:hive_ce/hive.dart';\n"}),
            ("PRES-STORE", {"features/f/f_screen.dart": imp("core/database/app_database.dart")}),
        ]
        for rule, files in cases:
            got, _s, _c = self.violations(files)
            self.assertIn(rule, {r for r, _s2, _t in got}, rule + " tetiklenmedi: %r" % (files,))

    def test_allowed_edges_do_not_fire(self):
        files = {
            "features/f/presentation/p.dart": imp("core/x.dart") + imp("domain/y.dart") + imp("shared/z.dart"),
            "application/a.dart": imp("domain/y.dart") + imp("core/x.dart") + imp("features/f/domain/d.dart"),
            "data/a.dart": imp("domain/y.dart") + imp("core/x.dart"),
            "core/a.dart": imp("domain/y.dart"),
            "app/router.dart": imp("features/f/presentation/p.dart") + imp("core/x.dart"),
            "features/f/data/d.dart": "import 'package:drift/drift.dart';\n",  # sunum değil
        }
        got, _s, _c = self.violations(files)
        self.assertEqual(got, set(), got)

    def test_relative_imports_resolve(self):
        files = {"core/a.dart": "import '../features/f/domain/d.dart';\nexport './b.dart';\n", "core/b.dart": ""}
        got, _s, _c = self.violations(files)
        self.assertIn(("CORE-FEAT", "core/a.dart", "features/f/domain/d.dart"), got)

    def test_generated_files_are_skipped(self):
        files = {"core/a.g.dart": imp("features/f/domain/d.dart"), "core/a.freezed.dart": imp("features/f/domain/d.dart")}
        got, _s, _c = self.violations(files)
        self.assertEqual(got, set())

    def test_size_ceiling_skips_generated(self):
        big = "x\n" * (AR.SIZE_CEILING + 5)
        _g, sizes, _c = self.violations({"core/big.dart": big, "core/big.g.dart": big, "core/small.dart": "x\n"})
        self.assertEqual(set(sizes), {"core/big.dart"})

    def test_feature_cycle_detected(self):
        files = {
            "features/a/x.dart": imp("features/b/y.dart"),
            "features/b/y.dart": imp("features/c/z.dart"),
            "features/c/z.dart": imp("features/a/x.dart"),
            "features/d/q.dart": imp("features/a/x.dart"),  # döngüde değil
        }
        _g, _s, cycles = self.violations(files)
        self.assertEqual(cycles, [["a", "b", "c"]])


class EmptyCatchTests(unittest.TestCase):
    def test_empty_catch_in_new_core_error_file_fires(self):
        for body in ("try { f(); } catch (_) {}", "try { f(); } catch (e) { /* ignore */ }",
                     "try { f(); } on Object catch (e, s) {\n  // nothing\n}"):
            with make_repo({"core/error/new_thing.dart": body}) as root:
                found, _s, _c, _n = AR.collect(root)
                self.assertIn(("EMPTY-CATCH", "core/error/new_thing.dart", "catch"), found, body)
                open(os.path.join(root, "tool", "architecture_baseline.tsv"), "w").close()
                rc, out = run(root)
                self.assertEqual(rc, 1, out)
                self.assertIn("YENİ mimari ihlal: EMPTY-CATCH  core/error/new_thing.dart", out)

    def test_filled_catch_passes(self):
        body = "try { f(); } catch (e) { report(e); }"
        with make_repo({"core/error/new_thing.dart": body}) as root:
            found, _s, _c, _n = AR.collect(root)
            self.assertNotIn("EMPTY-CATCH", {r for r, _a, _b in found})

    def test_scope_is_limited_to_core_error(self):
        with make_repo({"features/x/a.dart": "try { f(); } catch (_) {}",
                        "core/error/error_handler.dart": "try { f(); } catch (_) {}"}) as root:
            found, _s, _c, _n = AR.collect(root)
            self.assertNotIn("EMPTY-CATCH", {r for r, _a, _b in found})


class BaselineTests(unittest.TestCase):
    def test_clean_then_new_violation_fails(self):
        with make_repo({"core/a.dart": imp("features/f/domain/d.dart")}) as root:
            self.assertEqual(run(root, "--update-baseline")[0], 0)
            rc, out = run(root)
            self.assertEqual(rc, 0, out)
            # kasıtlı yeni ihlal
            with open(os.path.join(root, "lib", "core", "b.dart"), "w", encoding="utf-8") as fh:
                fh.write(imp("features/g/domain/e.dart"))
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("YENİ mimari ihlal: CORE-FEAT  core/b.dart", out)

    def test_baselined_violation_passes(self):
        with make_repo({"core/a.dart": imp("features/f/domain/d.dart")}) as root:
            run(root, "--update-baseline")
            rc, out = run(root)
            self.assertEqual(rc, 0, out)
            self.assertNotIn("BASELINE-STALE", out)

    def test_fixed_layer_exception_left_in_baseline_fails(self):
        with make_repo({"core/a.dart": imp("features/f/domain/d.dart")}) as root:
            run(root, "--update-baseline")
            with open(os.path.join(root, "lib", "core", "a.dart"), "w", encoding="utf-8") as fh:
                fh.write("")  # ihlal giderildi, satır tabanda kaldı
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("BASELINE-STALE", out)
            self.assertIn("CORE-FEAT  core/a.dart  features/f/domain/d.dart", out)
            # satır silinince kapı yeniden yeşil
            run(root, "--update-baseline")
            rc, out = run(root)
            self.assertEqual(rc, 0, out)

    def test_size_growth_fails_but_equal_passes(self):
        n = AR.SIZE_CEILING + 10
        with make_repo({"core/big.dart": "x\n" * n}) as root:
            run(root, "--update-baseline")
            self.assertEqual(run(root)[0], 0)
            with open(os.path.join(root, "lib", "core", "big.dart"), "a", encoding="utf-8") as fh:
                fh.write("y\n")
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("büyüdü", out)

    def test_new_oversized_file_fails(self):
        with make_repo({"core/a.dart": ""}) as root:
            run(root, "--update-baseline")
            with open(os.path.join(root, "lib", "core", "huge.dart"), "w", encoding="utf-8") as fh:
                fh.write("x\n" * (AR.SIZE_CEILING + 1))
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("tabanda yok", out)

    def test_new_cycle_member_fails_existing_cycle_passes(self):
        base = {
            "features/a/x.dart": imp("features/b/y.dart"),
            "features/b/y.dart": imp("features/a/x.dart"),
            "features/c/z.dart": "",
        }
        with make_repo(base) as root:
            run(root, "--update-baseline")
            self.assertEqual(run(root)[0], 0)
            with open(os.path.join(root, "lib", "features", "c", "z.dart"), "w", encoding="utf-8") as fh:
                fh.write(imp("features/a/x.dart"))
            with open(os.path.join(root, "lib", "features", "a", "x.dart"), "a", encoding="utf-8") as fh:
                fh.write(imp("features/c/z.dart"))
            rc, out = run(root)  # c artık döngüye girdi: üye taban döngüsünün alt kümesi değil
            self.assertEqual(rc, 1, out)
            self.assertIn("YENİ mimari ihlal: CYCLE", out)

    def test_shrunk_size_and_gone_cycle_are_not_stale(self):
        base = {
            "features/a/x.dart": imp("features/b/y.dart"),
            "features/b/y.dart": imp("features/a/x.dart"),
            "core/big.dart": "x\n" * (AR.SIZE_CEILING + 10),
        }
        with make_repo(base) as root:
            run(root, "--update-baseline")
            with open(os.path.join(root, "lib", "features", "b", "y.dart"), "w", encoding="utf-8") as fh:
                fh.write("")  # döngü kalktı
            with open(os.path.join(root, "lib", "core", "big.dart"), "w", encoding="utf-8") as fh:
                fh.write("x\n" * (AR.SIZE_CEILING + 5))  # dosya küçüldü
            rc, out = run(root)
            self.assertEqual(rc, 0, out)
            self.assertNotIn("BASELINE-STALE", out)
            self.assertIn("küçüldü", out)

    def test_missing_baseline_fails_report_does_not(self):
        with make_repo({"core/a.dart": ""}) as root:
            self.assertEqual(run(root)[0], 1)
            self.assertEqual(run(root, "--report")[0], 0)


HIVE_CALL = "await HiveService.writeTrackerEntry('a', {});\n"
DRIFT_CALL = "await _db.into(_db.courses).insert(x);\n"


class WriteGateTests(unittest.TestCase):
    """LIFE-099 M1: kayıt yazan Hive/Drift çağrıları yalnız kapı ve yürütücülerinden."""

    def found(self, files):
        with make_repo(files) as root:
            f, _s, _c, _n = AR.collect(root)
            return f

    def test_allowed_callers_pass(self):
        got = self.found({
            "domain/write_gate/exec.dart": HIVE_CALL + DRIFT_CALL,
            "data/repositories/r.dart": HIVE_CALL + DRIFT_CALL,
            "core/storage/hive_service.dart": "static x() { HiveService.writeTrackerEntry('a', {}); }\n",
        })
        self.assertEqual({r for r, _a, _b in got} & {"GATE-HIVE", "GATE-DRIFT"}, set())

    def test_non_record_apis_comments_and_exempt_tables_pass(self):
        got = self.found({"features/f/a.dart": (
            "await HiveService.writeAppMeta('k', 1);\n// HiveService.writeTrackerEntry(x);\n"
            "await _db.update(_db.todayCardConfigs).write(c);\n")})
        self.assertEqual({r for r, _a, _b in got} & {"GATE-HIVE", "GATE-DRIFT"}, set())

    def count(self, text, key):
        got = self.found({"features/f/a.dart": text})
        return sum(int(t) for r, _a, t in got if r == key)

    def test_drift_forms_are_caught(self):
        cases = {
            "multiline trailing comma delete": "await (_db.delete(\n  _db.edges,\n)..where((e) => e.id.equals(1))).go();\n",
            "update(variable)": "await (_db.update(table)..where((_) => x)).write(b);\n",
            "updateOwn(db.table)": "await (_db.updateOwn(_db.routines)..where((_) => x)).write(b);\n",
            "customUpdate": "await _db.customUpdate(\n  'DELETE FROM t',\n);\n",
            "customStatement": "await db.customStatement('x');\n",
            "batch": "await _db.batch((b) {});\n",
            "batch insertAll": "b.insertAll(_db.courses, rows);\n",
            "insertOnConflictUpdate": "await _db\n    .into(_db.cells)\n    .insertOnConflictUpdate(c);\n",
            "alıcısız Drift sınıfı": "class B extends _$B {\n  f() => delete(edges).go();\n}\n",
        }
        for name, text in cases.items():
            self.assertGreaterEqual(self.count(text, "GATE-DRIFT"), 1, name)

    def test_drift_lookalikes_are_not_caught(self):
        text = "await box.delete(key);\nawait file.delete();\nawait _storage.delete(key: k);\nmap.update(k, f);\n"
        self.assertEqual(self.count(text, "GATE-DRIFT"), 0)

    def test_hive_instance_cascade_and_alias_forms(self):
        for text in ("HiveService.instance.writeTrackerEntry(a, b);", "HiveService\n  .deleteLifestyleActivity(id);",
                     "HiveService..writeCategory(a, b);", "await HiveService.deleteTrackerByStorageKey(k);",
                     "await HiveService.writeBox(k, d);", "final f = HiveService.writeTracker;"):
            self.assertEqual(self.count(text, "GATE-HIVE"), 1, text)
        self.assertEqual(self.count("HiveService.writeTrackers(x);", "GATE-HIVE"), 1)
        self.assertEqual(self.count("HiveService.writeAppMeta(x); HiveService.writeTombstoneRaw(x);", "GATE-HIVE"), 0)

    def test_url_in_string_does_not_hide_call(self):
        text = "final u = 'https://x.y/z'; await HiveService.writeTrackerEntry(a, b);\n"
        self.assertEqual(self.count(text, "GATE-HIVE"), 1)
        # dize içindeki çağrı metni sayılmaz
        self.assertEqual(self.count("final s = 'HiveService.writeTrackerEntry(x)';\n", "GATE-HIVE"), 0)

    def test_feature_layer_hive_call_is_new_violation(self):
        with make_repo({"features/f/a.dart": HIVE_CALL}) as root:
            open(os.path.join(root, "tool", "architecture_baseline.tsv"), "w").close()
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("YENİ mimari ihlal: GATE-HIVE  features/f/a.dart", out)

    def test_feature_layer_drift_write_is_new_violation(self):
        with make_repo({"features/f/a.dart": DRIFT_CALL}) as root:
            open(os.path.join(root, "tool", "architecture_baseline.tsv"), "w").close()
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("YENİ mimari ihlal: GATE-DRIFT  features/f/a.dart", out)

    def test_baselined_passes_growth_fails(self):
        with make_repo({"features/f/a.dart": HIVE_CALL}) as root:
            run(root, "--update-baseline")
            self.assertEqual(run(root)[0], 0)
            with open(os.path.join(root, "lib", "features", "f", "a.dart"), "a", encoding="utf-8") as fh:
                fh.write(HIVE_CALL)
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("arttı", out)

    def test_removed_baseline_line_with_ongoing_violation_fails(self):
        with make_repo({"features/f/a.dart": HIVE_CALL}) as root:
            base = os.path.join(root, "tool", "architecture_baseline.tsv")
            run(root, "--update-baseline")
            open(base, "w").close()  # satır silindi, ihlal sürüyor
            rc, out = run(root)
            self.assertEqual(rc, 1, out)
            self.assertIn("tabanda yok", out)

    def test_reduction_reports_shrink_baseline(self):
        with make_repo({"features/f/a.dart": HIVE_CALL + HIVE_CALL}) as root:
            run(root, "--update-baseline")
            with open(os.path.join(root, "lib", "features", "f", "a.dart"), "w", encoding="utf-8") as fh:
                fh.write(HIVE_CALL)
            rc, out = run(root)
            self.assertEqual(rc, 0, out)
            self.assertIn("baseline küçült", out)
            with open(os.path.join(root, "lib", "features", "f", "a.dart"), "w", encoding="utf-8") as fh:
                fh.write("")
            rc, out = run(root)
            self.assertEqual(rc, 0, out)
            self.assertIn("giderildi", out)


class GateExemptNamedTests(unittest.TestCase):
    """LIFE-099c2f1: adlı muafiyet dosyaları kayıt kilidini çağırmak zorunda; liste en çok dört."""

    SELF_CHECK = "core/health/data_self_check.dart"

    def exempt(self, text):
        with make_repo({self.SELF_CHECK: text}) as root:
            f, _s, _c, _n = AR.collect(root)
            return {(r, a, b) for r, a, b in f if r == "GATE-EXEMPT"}

    def test_list_is_four_named_entries(self):
        self.assertEqual(len(AR.GATE_EXEMPT_NAMED), 4)
        self.assertEqual(AR.GATE_EXEMPT_MAX, 4)
        self.assertEqual(
            {n for n, _f in AR.GATE_EXEMPT_NAMED},
            {"onarım", "göç", "yedekten geri yükleme", "öz denetim: kimliksiz bozuk satır silme"},
        )
        # muafiyet sayımı bastırmaz: dosyalar izin listesinde değil
        for _n, f in AR.GATE_EXEMPT_NAMED:
            self.assertFalse(AR.gate_allowed(f), f)

    def test_locked_exempt_file_passes_and_is_still_counted(self):
        text = "await RecordWriteLock.run<void>([id], () async {\n  " + HIVE_CALL + "});\n"
        self.assertEqual(self.exempt(text), set())
        with make_repo({self.SELF_CHECK: text}) as root:
            f, _s, _c, _n = AR.collect(root)
            self.assertIn(("GATE-HIVE", self.SELF_CHECK, "1"), f)

    def test_unlocked_or_comment_only_lock_fails(self):
        for text in (HIVE_CALL, "// RecordWriteLock.run\n" + HIVE_CALL, "final s = 'RecordWriteLock.run';\n"):
            self.assertEqual(self.exempt(text), {("GATE-EXEMPT", self.SELF_CHECK, "kilitsiz")}, text)

    def test_fifth_entry_is_a_violation(self):
        saved = AR.GATE_EXEMPT_NAMED
        try:
            AR.GATE_EXEMPT_NAMED = saved + (("beşinci", "core/x.dart"),)
            got = self.exempt("await RecordWriteLock.run(a, b);\n")
            self.assertIn(("GATE-EXEMPT", "-", "liste 5 > 4"), got)
        finally:
            AR.GATE_EXEMPT_NAMED = saved


if __name__ == "__main__":
    unittest.main(verbosity=2)
