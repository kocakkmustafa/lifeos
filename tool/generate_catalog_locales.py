#!/usr/bin/env python3
"""Generate LifeOS's ordinary const data maps, never AppLocalizations.

Python standard library only. The source parser deliberately accepts only
literal map/record/string expressions and fails closed on other Dart syntax.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import sys
import tempfile

LOCALES = (('es-419', 'es_419'), ('pt-BR', 'pt_BR'), ('de', 'de'),
           ('fr', 'fr'), ('ja', 'ja'), ('ar', 'ar'),
           ('it', 'it'), ('ko', 'ko'), ('id', 'id'),
           ('pl', 'pl'), ('hi', 'hi'), ('zh-Hans', 'zh_Hans'))
TEMPLATE_DIR = Path('lib/features/templates/data')
BLOOD_DIR = Path('lib/features/health/screens/bloodwork')
ENUM_MAPS = (
    ('_domainEn', 'TemplateDomain', 'domain'),
    ('_difficultyEn', 'TemplateDifficulty', 'difficulty'),
    ('_evidenceLevelEn', 'EvidenceLevel', 'evidence'),
    ('_evidenceLevelDescEn', 'EvidenceLevel', 'evidenceDescription'),
)


class Invalid(ValueError):
    """A source or translation fails the explicit input contract."""


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def json_bytes(value) -> bytes:
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2)
            + '\n').encode('utf-8')


def unique_pairs(items):
    result = {}
    for key, value in items:
        if key in result:
            raise Invalid(f'duplicate JSON key: {key!r}')
        result[key] = value
    return result


def valid_string(value, label):
    if not isinstance(value, str) or not value.strip():
        raise Invalid(f'{label}: expected a nonempty string')
    if any(0xD800 <= ord(c) <= 0xDFFF for c in value):
        raise Invalid(f'{label}: unpaired Unicode surrogate is not supported')
    return value


def read_json_map(path: Path) -> dict[str, str]:
    try:
        result = json.loads(path.read_text(encoding='utf-8'),
                            object_pairs_hook=unique_pairs)
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise Invalid(f'{path}: {exc}') from exc
    if not isinstance(result, dict):
        raise Invalid(f'{path}: expected a JSON object')
    for key, value in result.items():
        valid_string(key, f'{path}: key')
        valid_string(value, f'{path}: {key}')
    return result


class LiteralParser:
    """Small Dart-literal reader; no eval, interpolation or executable syntax."""
    def __init__(self, text: str, pos=0):
        self.text, self.pos, self.cached = text, pos, None

    def skip(self):
        while self.pos < len(self.text):
            if self.text[self.pos].isspace():
                self.pos += 1
            elif self.text.startswith('//', self.pos):
                end = self.text.find('\n', self.pos)
                self.pos = len(self.text) if end < 0 else end + 1
            elif self.text.startswith('/*', self.pos):
                self.pos += 2
                depth = 1
                while depth and self.pos < len(self.text):
                    if self.text.startswith('/*', self.pos):
                        depth += 1
                        self.pos += 2
                    elif self.text.startswith('*/', self.pos):
                        depth -= 1
                        self.pos += 2
                    else:
                        self.pos += 1
                if depth:
                    raise Invalid('unterminated Dart block comment')
            else:
                break

    def string(self, raw=False):
        if raw:
            self.pos += 1
        quote = self.text[self.pos]
        delimiter = quote * 3 if self.text.startswith(quote * 3, self.pos) else quote
        self.pos += len(delimiter)
        out = []
        escapes = {'n': '\n', 'r': '\r', 't': '\t', 'b': '\b',
                   'f': '\f', 'v': '\v', '\\': '\\', "'": "'", '"': '"', '$': '$'}
        while self.pos < len(self.text):
            if self.text.startswith(delimiter, self.pos):
                self.pos += len(delimiter)
                return ''.join(out)
            char = self.text[self.pos]
            self.pos += 1
            if not raw and char == '$':
                raise Invalid('Dart interpolation is not a literal source value')
            if len(delimiter) == 1 and char in '\n\r':
                raise Invalid('newline in a single-line Dart literal')
            if raw or char != '\\':
                out.append(char)
                continue
            if self.pos >= len(self.text):
                raise Invalid('unterminated Dart escape')
            escape = self.text[self.pos]
            self.pos += 1
            if escape in escapes:
                out.append(escapes[escape])
            elif escape in ('x', 'u'):
                if escape == 'u' and self.text.startswith('{', self.pos):
                    end = self.text.find('}', self.pos + 1)
                    digits = self.text[self.pos + 1:end] if end >= 0 else ''
                    if not re.fullmatch('[0-9A-Fa-f]{1,6}', digits):
                        raise Invalid('invalid Dart Unicode scalar escape')
                    self.pos = end + 1
                else:
                    count = 2 if escape == 'x' else 4
                    digits = self.text[self.pos:self.pos + count]
                    if not re.fullmatch('[0-9A-Fa-f]{' + str(count) + '}', digits):
                        raise Invalid('invalid Dart hexadecimal escape')
                    self.pos += count
                number = int(digits, 16)
                if number > 0x10FFFF or 0xD800 <= number <= 0xDFFF:
                    raise Invalid('unsupported Dart Unicode surrogate/scalar')
                out.append(chr(number))
            else:
                raise Invalid(f'unsupported Dart escape: \\{escape}')
        raise Invalid('unterminated Dart string')

    def token(self):
        self.skip()
        if self.pos >= len(self.text):
            return ('EOF', '')
        c = self.text[self.pos]
        if c in ('r', 'R') and self.pos + 1 < len(self.text) and self.text[self.pos + 1] in "'\"":
            return ('STR', self.string(raw=True))
        if c in "'\"":
            return ('STR', self.string())
        ident = re.match('[A-Za-z_][A-Za-z0-9_]*', self.text[self.pos:])
        if ident:
            self.pos += len(ident.group())
            return ('ID', ident.group())
        if c in '{}():,.<>':
            self.pos += 1
            return (c, c)
        raise Invalid(f'nonliteral Dart token at offset {self.pos}: {c!r}')

    def peek(self):
        if self.cached is None:
            self.cached = self.token()
        return self.cached

    def take(self, kind):
        token = self.peek()
        if token[0] != kind:
            raise Invalid(f'expected Dart {kind}, got {token!r}')
        self.cached = None
        return token[1]

    def key(self):
        if self.peek()[0] == 'STR':
            return self.take('STR')
        key = self.take('ID')
        while self.peek()[0] == '.':
            self.take('.')
            key += '.' + self.take('ID')
        return key

    def value(self):
        kind = self.peek()[0]
        if kind == '<':
            # dart format retains explicit inner map types. Accept only this
            # literal data type, never arbitrary Dart generics or expressions.
            self.take('<')
            if self.take('ID') != 'String':
                raise Invalid('generated map key type must be String')
            self.take(',')
            if self.take('ID') != 'String':
                raise Invalid('generated map value type must be String')
            self.take('>')
            return self.container('{')
        if kind in ('{', '('):
            return self.container(kind)
        result = self.take('STR')
        while self.peek()[0] == 'STR':
            result += self.take('STR')
        return result

    def container(self, opener='{'):
        self.take(opener)
        closer = '}' if opener == '{' else ')'
        result = {}
        while self.peek()[0] != closer:
            key = self.key()
            self.take(':')
            value = self.value()
            if key in result:
                raise Invalid(f'duplicate Dart literal key: {key!r}')
            result[key] = value
            if self.peek()[0] == closer:
                break
            self.take(',')
        self.take(closer)
        return result


def initializer(text: str, name: str):
    pattern = (r'(?m)^[ \t]*(?:static\s+)?const\s+'
               r'(?:Map<[^;\n=]+>\s+)?' + re.escape(name)
               + r'\s*=\s*(?:<[^;\n{}=]+>)?\{')
    found = list(re.finditer(pattern, text))
    if len(found) != 1:
        raise Invalid(f'{name}: expected exactly one const-map initializer, found {len(found)}')
    return LiteralParser(text, found[0].end() - 1).container()


def merge(result, extra, label):
    overlap = set(result) & set(extra)
    if overlap:
        raise Invalid(f'{label}: duplicate merged keys: {sorted(overlap)[:8]}')
    result.update(extra)


def string_map(value, label):
    if not isinstance(value, dict):
        raise Invalid(f'{label}: expected a map')
    for key, text in value.items():
        valid_string(key, label + ' key')
        valid_string(text, label + ':' + key)
    return value


def template_source(app: Path):
    base = app / TEMPLATE_DIR
    path = base / 'template_l10n.dart'
    main = path.read_text(encoding='utf-8')
    sources = [path]
    result = dict(string_map(initializer(main, '_en'), '_en'))
    for part in sorted(base.glob('template_l10n_en_*.dart')):
        text = part.read_text(encoding='utf-8')
        names = re.findall(r'(?m)^const\s+Map<String,\s*String>\s+(_enContent\w+)\s*=', text)
        if len(names) != 1:
            raise Invalid(f'{part}: expected one English literal content map')
        merge(result, string_map(initializer(text, names[0]), names[0]), str(part))
        sources.append(part)
    if len(sources) != 9 or len(result) != 2032:
        raise Invalid(f'English template layout changed: {len(sources)} source files, {len(result)} keys; expected 9/2032')
    enum_result = {}
    for name, enum_type, group in ENUM_MAPS:
        outer = initializer(main, name)
        english = string_map(outer.get('en'), name + '[en]')
        for member, value in english.items():
            prefix = enum_type + '.'
            if not member.startswith(prefix):
                raise Invalid(f'{name}: unsupported enum key {member!r}')
            merge(enum_result, {'@enum.' + group + '.' + member[len(prefix):]: value}, name)
    if len(enum_result) != 31:
        raise Invalid(f'English template enum count changed: {len(enum_result)}, expected 31')
    merge(result, enum_result, 'template enums')
    return result, sources


def bloodwork_source(app: Path):
    path = app / BLOOD_DIR / 'bloodwork_catalog_copy.dart'
    text = path.read_text(encoding='utf-8')
    result = {}
    for name, group, fields in (
            ('bloodMarkerCopy', 'marker', {'name', 'description'}),
            ('bloodPanelCopy', 'panel', {'name', 'topic', 'description'})):
        for item, record in initializer(text, name).items():
            if not isinstance(record, dict) or set(record) != fields:
                raise Invalid(f'{name}:{item}: copy tuple fields changed')
            for field, copy in record.items():
                if not isinstance(copy, dict) or set(copy) != {'en', 'tr'}:
                    raise Invalid(f'{name}:{item}:{field}: expected en/tr tuple')
                value = valid_string(copy['en'], f'{name}:{item}:{field}:en')
                merge(result, {f'{group}.{item}.{field}': value}, name)
    if len(result) != 119:
        raise Invalid(f'English bloodwork key count changed: {len(result)}, expected 119')
    return result, [path]


def check_keyset(actual, expected, label):
    missing, extra = sorted(set(expected) - set(actual)), sorted(set(actual) - set(expected))
    if missing or extra:
        raise Invalid(f'{label}: missing={len(missing)} {missing[:8]!r}; extra={len(extra)} {extra[:8]!r}')


def dart_string(value: str) -> str:
    valid_string(value, 'Dart string')
    escapes = {'\\': '\\\\', "'": "\\'", '$': '\\$', '\n': '\\n', '\r': '\\r',
               '\t': '\\t', '\b': '\\b', '\f': '\\f', '\v': '\\v'}
    out = []
    for char in value:
        code = ord(char)
        if char in escapes:
            out.append(escapes[char])
        elif code < 0x20 or code in (0x7F, 0x85, 0x2028, 0x2029):
            out.append(f'\\u{code:04x}')
        else:
            out.append(char)
    return "'" + ''.join(out) + "'"


def render(locales, part_of: str, variable: str) -> bytes:
    lines = [
        '// GENERATED CODE - DO NOT MODIFY BY HAND.',
        '// Generated by generate_catalog_locales.py from validated catalog JSON.',
        '// Ordinary application data; not Flutter AppLocalizations output.',
        "part of '" + part_of + "';", '',
        f'const Map<String, Map<String, String>> {variable} = {{',
    ]
    for locale, _ in LOCALES:
        lines.append(f'  {dart_string(locale)}: <String, String>{{')
        for key in sorted(locales[locale]):
            lines.append(f'    {dart_string(key)}: {dart_string(locales[locale][key])},')
        lines.append('  },')
    lines.extend(['};', ''])
    return '\n'.join(lines).encode('utf-8')


def read_locales(directory: Path, prefix: str, expected):
    result, paths = {}, []
    for locale, suffix in LOCALES:
        path = directory / f'{prefix}_{suffix}.json'
        value = read_json_map(path)
        check_keyset(value, expected, str(path))
        result[locale] = value
        paths.append(path)
    return result, paths


def generated_data(content: bytes, part_of: str, variable: str):
    """Parse the entire generated part as a single, bounded literal map.

    Formatting/quote/adjacent literal differences are harmless. Unexpected
    declarations, interpolation, duplicate keys or executable tails fail closed.
    This compares data, not Dart AST or runtime behavior.
    """
    text = content.decode('utf-8')
    parser = LiteralParser(text)
    parser.skip()
    head = re.match(r"part\s+of\s+'" + re.escape(part_of) + r"';\s*"
                    r"const\s+Map\s*<\s*String\s*,\s*Map\s*<\s*String\s*,\s*String\s*>\s*>\s*"
                    + re.escape(variable) + r"\s*=\s*", text[parser.pos:])
    if not head:
        raise Invalid('generated part header/declaration differs')
    parser.pos += head.end()
    result = parser.container()
    parser.skip()
    if parser.pos >= len(text) or text[parser.pos] != ';':
        raise Invalid('generated map requires a semicolon')
    parser.pos += 1
    parser.skip()
    if parser.pos != len(text):
        raise Invalid('unexpected content after generated literal map')
    return result


def generated_equivalent(path: Path, expected: bytes, part_of: str, variable: str):
    try:
        return path.is_file() and generated_data(path.read_bytes(), part_of, variable) == generated_data(expected, part_of, variable)
    except (Invalid, UnicodeError, OSError):
        return False


def atomic_write(path: Path, data: bytes):
    # Validate all inputs before reaching this function. Identical output is not touched.
    if path.exists() and path.read_bytes() == data:
        return
    if not path.parent.is_dir():
        raise Invalid(f'output parent does not exist: {path.parent}')
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(dir=path.parent, prefix='.' + path.name + '.', delete=False) as stream:
            temporary = Path(stream.name)
            stream.write(data)
        os.replace(temporary, path)
    finally:
        if temporary is not None and temporary.exists():
            temporary.unlink()


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--app-root', type=Path, required=True)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--write', action='store_true', help='write both generated parts after all input validation')
    mode.add_argument('--check', action='store_true', help='read-only output comparison, exit 1 on drift/missing output')
    parser.add_argument('--template-json-dir', type=Path)
    parser.add_argument('--bloodwork-json-dir', type=Path)
    parser.add_argument('--template-output', type=Path)
    parser.add_argument('--bloodwork-output', type=Path)
    parser.add_argument('--reference-dir', type=Path, help='optional frozen common English JSON cross-check')
    parser.add_argument('--receipt', type=Path, help='explicit optional hash receipt path; stdout always has receipt')
    args = parser.parse_args(argv)
    try:
        app = args.app_root.resolve()
        expected_template, template_sources = template_source(app)
        expected_blood, blood_sources = bloodwork_source(app)
        if args.reference_dir:
            ref = args.reference_dir
            base = read_json_map(ref / 'template-en-source.json')
            enums = read_json_map(ref / 'template-en-enums.json')
            corrections_path = ref / 'TEMPLATE-SOURCE-CORRECTIONS.json'
            if corrections_path.exists():
                corrections = json.loads(corrections_path.read_text(encoding='utf-8'),
                                         object_pairs_hook=unique_pairs)
                if not isinstance(corrections, dict):
                    raise Invalid('template source corrections must be an object')
                overrides = string_map(corrections.get('source_value_overrides'),
                                       'template source corrections')
                if set(overrides) - set(base):
                    raise Invalid('template correction key absent from frozen source')
                base.update(overrides)
            merge(base, enums, 'reference template enums')
            blood = read_json_map(ref / 'bloodwork-en-source.json')
            if base != expected_template or blood != expected_blood:
                raise Invalid('frozen English reference values/keys differ from current Dart source')
        template_dir = args.template_json_dir or app / TEMPLATE_DIR / 'l10n'
        blood_dir = args.bloodwork_json_dir or app / BLOOD_DIR / 'l10n'
        template_locales, template_jsons = read_locales(template_dir, 'template', expected_template)
        blood_locales, blood_jsons = read_locales(blood_dir, 'bloodwork', expected_blood)
        template_out = args.template_output or app / TEMPLATE_DIR / 'template_locales.g.dart'
        blood_out = args.bloodwork_output or app / BLOOD_DIR / 'bloodwork_locales.g.dart'
        if template_out.resolve() == blood_out.resolve():
            raise Invalid('the two output paths must differ')
        inputs = template_sources + blood_sources + template_jsons + blood_jsons
        protected = {p.resolve() for p in inputs} | {Path(__file__).resolve()}
        if args.reference_dir:
            protected |= {p.resolve() for p in args.reference_dir.glob('*.json')}
        if any(p.resolve() in protected for p in (template_out, blood_out)):
            raise Invalid('generated output must not overwrite a source input')
        if args.receipt and args.receipt.resolve() in protected | {template_out.resolve(), blood_out.resolve()}:
            raise Invalid('receipt must not overwrite input or output')
        outputs = [(template_out, render(template_locales, 'template_l10n.dart', '_catalogLocales')),
                   (blood_out, render(blood_locales, 'bloodwork_catalog_copy.dart', '_bloodworkLocales'))]
        identities = [('template_l10n.dart', '_catalogLocales'),
                      ('bloodwork_catalog_copy.dart', '_bloodworkLocales')]
        drift = [str(path) for (path, content), (part, variable) in zip(outputs, identities)
                 if not generated_equivalent(path, content, part, variable)]
        formatting_only = [str(path) for path, content in outputs
                           if str(path) not in drift and path.read_bytes() != content]
        if args.write:
            for path in [template_out, blood_out] + ([args.receipt] if args.receipt else []):
                if not path.parent.is_dir():
                    raise Invalid(f'output parent does not exist: {path.parent}')
            # No output mutations occur before all twelve JSON maps and Dart sources validate.
            for path, content in outputs:
                atomic_write(path, content)
        receipt = {
            'schema_version': 1,
            'generator': 'lifeos-catalog-const-v1',
            'generator_sha256': sha(Path(__file__).read_bytes()),
            'mode': 'write' if args.write else 'check',
            'status': 'WRITTEN' if args.write else ('CURRENT' if not drift else 'DRIFT'),
            'locales': [locale for locale, _ in LOCALES],
            'expected_keys': {'template': len(expected_template), 'bloodwork': len(expected_blood)},
            'expected_keyset_sha256': {'template': sha(json_bytes(sorted(expected_template))),
                                      'bloodwork': sha(json_bytes(sorted(expected_blood)))},
            'sources': {str(path.relative_to(app)): sha(path.read_bytes())
                        for path in template_sources + blood_sources},
            'translation_inputs': {f'template/{path.name}': sha(path.read_bytes()) for path in template_jsons}
                                 | {f'bloodwork/{path.name}': sha(path.read_bytes()) for path in blood_jsons},
            'generated_outputs': {kind: {'file': path.name, 'sha256': sha(content), 'bytes': len(content)}
                                  for kind, (path, content) in zip(('template', 'bloodwork'), outputs)},
            'drift': drift if args.check else [],
            'formatting_only': formatting_only if args.check else [],
            'comparison': 'entire generated part: exact part identity and decoded literal map; formatting does not change data',
            'scope': 'ordinary const catalog maps only; no AppLocalizations/runtime/clinical/legal validation',
        }
        data = json_bytes(receipt)
        if args.receipt:
            atomic_write(args.receipt, data)
        sys.stdout.write(data.decode('utf-8'))
        return 1 if args.check and drift else 0
    except (Invalid, OSError, UnicodeError) as exc:
        print(json.dumps({'status': 'INVALID', 'error': str(exc)}, ensure_ascii=True), file=sys.stderr)
        return 2


if __name__ == '__main__':
    raise SystemExit(main())
