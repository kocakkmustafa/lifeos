"""Synthetic, Python-only tests; no Dart/Flutter runtime or production writes."""
import contextlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import sys

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
SPEC = importlib.util.spec_from_file_location('generator', HERE.parent / 'generate_catalog_locales.py')
g = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(g)


class CatalogGeneratorTest(unittest.TestCase):
    def test_formatted_generated_literal_is_data_equivalent(self):
        source = b"// generated\npart of 'template_l10n.dart';\nconst Map<String, Map<String, String>> _catalogLocales = { 'fr': <String, String>{'x': 'one' 'two',},};\n"
        changed = source.replace(b"'one' 'two'", b'"onetwo"').replace(b"{ 'fr'", b"{\n  'fr'")
        self.assertEqual(g.generated_data(source, 'template_l10n.dart', '_catalogLocales'),
                         g.generated_data(changed, 'template_l10n.dart', '_catalogLocales'))

    def test_generated_content_changes_or_executable_tails_rejected(self):
        source = b"part of 'template_l10n.dart'; const Map<String, Map<String, String>> _catalogLocales = {'fr': <String, String>{'x': 'A'}};"
        for changed in (source + b' void injected() {}',
                        source.replace(b"'x': 'A'", b"'x': call()"),
                        source.replace(b'<String, String>{', b'<String, Object>{'),
                        source.replace(b"'x': 'A'", b"'x': 'A', 'x': 'B'"),
                        source.replace(b'template_l10n.dart', b'wrong.dart')):
            with self.subTest(changed=changed), self.assertRaises(g.Invalid):
                g.generated_data(changed, 'template_l10n.dart', '_catalogLocales')
        self.assertNotEqual(g.generated_data(source, 'template_l10n.dart', '_catalogLocales'),
                            g.generated_data(source.replace(b"'A'", b"'B'"), 'template_l10n.dart', '_catalogLocales'))

    def test_check_accepts_formatting_without_writing_and_rejects_value_drift(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            app, template, blood = self.fixture(directory)
            args = ['--app-root', str(app)]
            self.assertEqual(0, self.run_main(args + ['--write'], template, blood)[0])
            target = app / g.TEMPLATE_DIR / 'template_locales.g.dart'
            target.write_bytes(target.read_bytes().replace(b"'Synthetic'", b"'Syn'\n         'thetic'"))
            before = (target.read_bytes(), target.stat().st_mtime_ns)
            code, receipt, _ = self.run_main(args + ['--check'], template, blood)
            self.assertEqual(0, code)
            self.assertIn(str(target), json.loads(receipt)['formatting_only'])
            self.assertEqual(before, (target.read_bytes(), target.stat().st_mtime_ns))
            target.write_bytes(target.read_bytes().replace(b"'Syn'", b"'Other'"))
            self.assertEqual(1, self.run_main(args + ['--check'], template, blood)[0])

    def test_dart_escape_golden_roundtrip(self):
        original = "a'b\\c\n\r\t\b\f\v$cash ${danger}\u2028\u2029\x00\x1f\x7f\x85 العربية 日本語 😀"
        expected = "'a\\'b\\\\c\\n\\r\\t\\b\\f\\v\\$cash \\${danger}\\u2028\\u2029\\u0000\\u001f\\u007f\\u0085 العربية 日本語 😀'"
        literal = g.dart_string(original)
        self.assertEqual(expected, literal)
        self.assertEqual(original, g.LiteralParser(literal).take('STR'))

    def test_literal_parser_adjacent_comments_raw_and_hex(self):
        value = g.LiteralParser("{'x': 'one' /* nested /* ok */ comment */ 'two', 'raw': r'$\\n', 'hex': '\\x41\\u0042\\u{1f600}',}").container()
        self.assertEqual({'x': 'onetwo', 'raw': '$\\n', 'hex': 'AB😀'}, value)

    def test_literal_parser_named_en_tr_tuple(self):
        value = g.LiteralParser("{'hgb': (name: (en: 'Name', tr: 'Ad'), description: (en: 'Text', tr: 'Metin'))}").container()
        self.assertEqual('Text', value['hgb']['description']['en'])

    def test_interpolation_or_executable_source_rejected(self):
        for value in ("{'x': '$name'}", "{'x': '${call()}'}", "{'x': call()}", "{'x': 3}"):
            with self.subTest(value=value), self.assertRaises(g.Invalid):
                g.LiteralParser(value).container()

    def test_source_duplicate_rejected(self):
        with self.assertRaises(g.Invalid):
            g.LiteralParser("{'a': 'A', 'a': 'B'}").container()

    def test_unterminated_source_rejected(self):
        for value in ("{'a': 'A'", "{'a': 'unterminated}", "{'a': 'A' /* comment"):
            with self.subTest(value=value), self.assertRaises(g.Invalid):
                g.LiteralParser(value).container()

    def test_enum_keys_are_data_and_missing_extra_reject(self):
        expected = {'@enum.domain.workout': 'Workout', 'x.title': 'X'}
        g.check_keyset(dict(expected), expected, 'ok')
        for actual in ({'x.title': 'X'}, {**expected, '@metadata': 'not allowed'}):
            with self.assertRaises(g.Invalid):
                g.check_keyset(actual, expected, 'bad')

    def test_invalid_json_inputs_rejected(self):
        values = ('{"a":"A","a":"B"}', '{"a":null}', '{"a":1}', '{"a":true}',
                  '{"a":{}}', '{"a":[]}', '{"a":""}', '{"a":"  "}', '{"":"A"}',
                  '["A"]', '{"a":"\\ud800"}', '{"a":NaN}', '{broken}')
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            path = Path(directory) / 'invalid.json'
            for value in values:
                with self.subTest(value=value):
                    path.write_text(value)
                    with self.assertRaises(g.Invalid):
                        g.read_json_map(path)

    def test_locale_identity_and_sorted_determinism(self):
        locales = {locale: {'z': 'Z', '@enum.domain.workout': 'W', 'a': 'A'} for locale, _ in g.LOCALES}
        first = g.render(locales, 'template_l10n.dart', '_catalogLocales')
        reverse = {locale: dict(reversed(list(values.items()))) for locale, values in locales.items()}
        self.assertEqual(first, g.render(reverse, 'template_l10n.dart', '_catalogLocales'))
        self.assertIn(b"part of 'template_l10n.dart';", first)
        self.assertIn(b"'es-419':", first)
        self.assertIn(b"'pt-BR':", first)
        self.assertNotIn(b"'es_419':", first)
        self.assertLess(first.index(b"'@enum.domain.workout':"), first.index(b"'a':"))
        self.assertTrue(first.endswith(b'\n'))
        self.assertNotIn(b'\r\n', first)

    def fixture(self, directory):
        app = Path(directory)
        for path in (app / g.TEMPLATE_DIR / 'l10n', app / g.BLOOD_DIR / 'l10n'):
            path.mkdir(parents=True)
        ts, bs = app / 'template-source.dart', app / 'bloodwork-source.dart'
        ts.write_text("// synthetic source only\n")
        bs.write_text("// synthetic source only\n")
        template = {'@enum.domain.workout': 'Workout', 'x.title': 'Synthetic'}
        blood = {'marker.synthetic.name': 'Synthetic'}
        for _, suffix in g.LOCALES:
            (app / g.TEMPLATE_DIR / 'l10n' / f'template_{suffix}.json').write_bytes(g.json_bytes(template))
            (app / g.BLOOD_DIR / 'l10n' / f'bloodwork_{suffix}.json').write_bytes(g.json_bytes(blood))
        return app, (template, [ts]), (blood, [bs])

    def run_main(self, args, template, blood):
        out, err = io.StringIO(), io.StringIO()
        with patch.object(g, 'template_source', return_value=template), patch.object(g, 'bloodwork_source', return_value=blood), contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = g.main(args)
        return code, out.getvalue(), err.getvalue()

    def test_write_check_drift_and_idempotent_bytes(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            app, template, blood = self.fixture(directory)
            args = ['--app-root', str(app)]
            code, _, _ = self.run_main(args + ['--check'], template, blood)
            self.assertEqual(1, code)
            code, receipt, _ = self.run_main(args + ['--write'], template, blood)
            self.assertEqual(0, code)
            paths = [app / g.TEMPLATE_DIR / 'template_locales.g.dart', app / g.BLOOD_DIR / 'bloodwork_locales.g.dart']
            before = [(p.read_bytes(), p.stat().st_mtime_ns) for p in paths]
            code, check, _ = self.run_main(args + ['--check'], template, blood)
            self.assertEqual(0, code)
            self.assertEqual('CURRENT', json.loads(check)['status'])
            self.assertEqual(0, self.run_main(args + ['--write'], template, blood)[0])
            self.assertEqual(before, [(p.read_bytes(), p.stat().st_mtime_ns) for p in paths])
            self.assertEqual(json.loads(receipt)['generated_outputs'], json.loads(check)['generated_outputs'])
            paths[0].write_text('stale')
            self.assertEqual(1, self.run_main(args + ['--check'], template, blood)[0])
            self.assertEqual('stale', paths[0].read_text())

    def test_last_locale_invalid_does_not_write_either_output(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            app, template, blood = self.fixture(directory)
            first = app / g.TEMPLATE_DIR / 'template_locales.g.dart'
            second = app / g.BLOOD_DIR / 'bloodwork_locales.g.dart'
            first.write_text('old template')
            second.write_text('old blood')
            (app / g.BLOOD_DIR / 'l10n/bloodwork_ar.json').write_text('{"wrong":"wrong"}')
            code, _, err = self.run_main(['--app-root', str(app), '--write'], template, blood)
            self.assertEqual(2, code)
            self.assertIn('missing=1', err)
            self.assertEqual('old template', first.read_text())
            self.assertEqual('old blood', second.read_text())

    def test_output_cannot_overwrite_input_and_bad_parent_preflight(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            app, template, blood = self.fixture(directory)
            source = app / g.TEMPLATE_DIR / 'l10n/template_ar.json'
            before = source.read_bytes()
            args = ['--app-root', str(app), '--write', '--template-output', str(source)]
            self.assertEqual(2, self.run_main(args, template, blood)[0])
            self.assertEqual(before, source.read_bytes())
            missing = app / 'absent/bloodwork_locales.g.dart'
            args = ['--app-root', str(app), '--write', '--bloodwork-output', str(missing)]
            self.assertEqual(2, self.run_main(args, template, blood)[0])
            self.assertFalse((app / g.TEMPLATE_DIR / 'template_locales.g.dart').exists())

    def test_explicit_receipt_and_default_check_read_only(self):
        with tempfile.TemporaryDirectory(dir=HERE) as directory:
            app, template, blood = self.fixture(directory)
            receipt = app / 'receipt.json'
            args = ['--app-root', str(app), '--check', '--receipt', str(receipt)]
            self.assertEqual(1, self.run_main(args, template, blood)[0])
            self.assertEqual('DRIFT', json.loads(receipt.read_text())['status'])
            self.assertFalse((app / g.TEMPLATE_DIR / 'template_locales.g.dart').exists())


if __name__ == '__main__':
    unittest.main(verbosity=2)
