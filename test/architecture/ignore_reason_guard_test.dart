// L2-193: a silenced rule says why. The reason is a comment line right above
// the ignore, or words after it on the same line. Generated files are left out.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _generated = RegExp(
  r'\.(g|freezed|mocks)\.dart$|^lib/l10n/|frb_generated',
);

final _kotlin = (
  RegExp(r'^\s*@(?:file:)?Suppress(?:Lint|Warnings)?\((.*)$'),
  RegExp(r'^[^)]*\)?'),
);

/// Per file ending: the ignore itself, and what may follow it as rule names.
final _kinds = {
  '.dart': (
    RegExp(r'//\s*ignore(?:_for_file)?:(.*)$'),
    RegExp(r'^\s*(type=)?\w+(\s*,\s*(type=)?\w+)*'),
  ),
  '.ts': (
    RegExp(
      r'//\s*(?:deno-lint-ignore(?:-file)?|@ts-(?:ignore|expect-error))(.*)$',
    ),
    RegExp(r'^\s*[a-z]+(-[a-z]+)+(\s+[a-z]+(-[a-z]+)+)*(?=\s|$)'),
  ),
  '.rs': (RegExp(r'^\s*#!?\[allow\((.*)$'), RegExp(r'^[\w:,\s]*\)?\]?')),
  '.kt': _kotlin,
  '.kts': _kotlin,
};

/// The lines (from 1) of [text] that silence a rule without a reason.
List<int> silentIgnores(String text, String ending) {
  final (ignore, rules) = _kinds[ending]!;
  final lines = text.split('\n');
  bool reason(String s) => RegExp(r'\p{L}{3}', unicode: true).hasMatch(s);
  return [
    for (final (i, line) in lines.indexed)
      if (ignore.firstMatch(line) case final m?)
        if (!reason(m[1]!.replaceFirst(rules, '')))
          if (i == 0 ||
              !RegExp(r'^\s*//(?![/!])').hasMatch(lines[i - 1]) ||
              ignore.hasMatch(lines[i - 1]) ||
              !reason(lines[i - 1]))
            i + 1,
  ];
}

void main() {
  test('every ignored rule has a reason', () {
    final silent = <String>[];
    var seen = 0;
    for (final dir in [
      'lib',
      'test',
      'integration_test',
      'tool',
      'supabase/functions',
      'rust/crate',
      'android',
    ]) {
      if (!Directory(dir).existsSync()) continue;
      for (final f in Directory(dir).listSync(recursive: true)) {
        final path = f.path.replaceAll(r'\', '/');
        final ending = _kinds.keys.where(path.endsWith).firstOrNull;
        if (f is! File ||
            ending == null ||
            path.contains('/target/') ||
            path.contains('/build/') ||
            path.contains('/.gradle/') ||
            path.contains('/node_modules/') ||
            path.endsWith('ignore_reason_guard_test.dart') ||
            _generated.hasMatch(path)) {
          continue;
        }
        final text = f.readAsStringSync();
        final head = text.substring(0, text.length.clamp(0, 600)).toLowerCase();
        if (head.contains('generated') && head.contains('do not')) continue;
        seen++;
        silent.addAll([
          for (final n in silentIgnores(text, ending)) '$path:$n',
        ]);
      }
    }
    expect(seen, greaterThan(1000), reason: 'the folders were really read');
    expect(silent, isEmpty);
  });

  test('the guard tells a reason from rule names', () {
    for (final (ending, text, found) in [
      ('.dart', '// ignore: avoid_print\nprint(1);', [1]),
      ('.dart', '// ignore_for_file: a_b, type=lint', [1]),
      ('.dart', '/// Doc.\n// ignore: avoid_print', [2]),
      ('.dart', '// ignore: a_b\n// ignore: c_d', [1, 2]),
      ('.dart', '// Shows the numbers.\n// ignore: avoid_print', <int>[]),
      ('.dart', '// ignore: avoid_print, shows the numbers', <int>[]),
      ('.ts', '// deno-lint-ignore no-explicit-any', [1]),
      ('.ts', '// deno-lint-ignore no-explicit-any -- a fake', <int>[]),
      ('.ts', '// @ts-ignore: needed by fetch', <int>[]),
      ('.ts', '// @ts-ignore', [1]),
      ('.rs', '#![allow(', [1]),
      ('.rs', '// Test kodu.\n#![allow(', <int>[]),
      ('.rs', '//! Doc.\n#[allow(dead_code)]', [2]),
      ('.kt', '    @Suppress("DEPRECATION")\n    old()', [1]),
      ('.kt', '@SuppressLint("NewApi")', [1]),
      ('.kt', '// Only below 14.\n@Suppress("DEPRECATION")', <int>[]),
      ('.kt', '@Suppress("DEPRECATION") // only below 14', <int>[]),
      ('.kts', '@file:Suppress("DEPRECATION")', [1]),
    ]) {
      expect(silentIgnores(text, ending), found, reason: text);
    }
  });
}
