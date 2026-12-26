// L2-194 point 4: a guard over the source. A control that shows no text must
// carry a name for the screen reader, taken from the app language (never a
// literal in code), and must not shrink its touch area below 48 dp. The scan
// walks every file of lib/, so a new control without a name turns this red.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Wrappers whose CHILD supplies the text; checked by hand, named with why.
const _wrappers = <String, String>{
  'lib/shared/widgets/glass_card.dart':
      'card wrapper: takes semanticLabel, child carries the text',
  'lib/shared/design/aurora_glass.dart':
      'glass wrapper: the child is the labelled content',
  'lib/features/nehir/nehir_satir_karti.dart':
      'row card: the row text is the child',
};

String _body(String s, int open) {
  var depth = 1;
  var i = open;
  while (depth > 0 && i < s.length) {
    final c = s[i];
    if (c == '(') depth++;
    if (c == ')') depth--;
    i++;
  }
  return s.substring(open, i);
}

Iterable<File> _libFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'));

void main() {
  test('every IconButton has a tooltip or sits in a Semantics', () {
    final bad = <String>[];
    final re = RegExp(r'\bIconButton(\.\w+)?\(');
    for (final f in _libFiles()) {
      final s = f.readAsStringSync();
      for (final m in re.allMatches(s)) {
        final body = _body(s, m.end);
        final before = s.substring(m.start < 250 ? 0 : m.start - 250, m.start);
        if (!body.contains('tooltip:') && !before.contains('Semantics(')) {
          bad.add('${f.path}:${s.substring(0, m.start).split('\n').length}');
        }
      }
    }
    expect(bad, isEmpty, reason: 'IconButton without a name: $bad');
  });

  test('a tap area without a text has a Semantics label or a tooltip', () {
    final bad = <String>[];
    final re = RegExp(r'\b(GestureDetector|InkWell)\(');
    final textHint = RegExp(r'\bText\(|Text\.rich|\.text\b|label');
    for (final f in _libFiles()) {
      if (_wrappers.containsKey(f.path)) continue;
      final s = f.readAsStringSync();
      for (final m in re.allMatches(s)) {
        final body = _body(s, m.end);
        if (!body.contains('onTap') && !body.contains('onLongPress')) continue;
        final before = s.substring(m.start < 400 ? 0 : m.start - 400, m.start);
        final named =
            before.contains('Semantics(') ||
            before.contains('Tooltip(') ||
            before.contains('MergeSemantics') ||
            body.contains('semanticLabel');
        if (!named && !textHint.hasMatch(body)) {
          bad.add('${f.path}:${s.substring(0, m.start).split('\n').length}');
        }
      }
    }
    expect(bad, isEmpty, reason: 'tap area without a name: $bad');
  });

  test('the wrapper list names only files that exist', () {
    for (final p in _wrappers.keys) {
      expect(File(p).existsSync(), isTrue, reason: p);
    }
  });

  test('names are never a literal in code', () {
    final bad = <String>[];
    final re = RegExp(
      r"""(tooltip|semanticLabel|semanticsLabel):\s*['"][^'"$]*[A-Za-zÇĞİÖŞÜçğıöşü]""",
    );
    for (final f in _libFiles()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (re.hasMatch(lines[i])) bad.add('${f.path}:${i + 1}');
      }
    }
    expect(bad, isEmpty, reason: 'literal name: $bad');
  });

  test('no control shrinks its touch area below the minimum', () {
    final bad = <String>[];
    final re = RegExp(
      r'MaterialTapTargetSize\.shrinkWrap|minimumSize:\s*(const\s+)?Size(\.zero|\(0,\s*0\))',
    );
    for (final f in _libFiles()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (re.hasMatch(lines[i])) bad.add('${f.path}:${i + 1}');
      }
    }
    expect(bad, isEmpty, reason: 'shrunk touch area: $bad');
  });

  test('the shared touch minimum is 48 dp', () {
    final s = File('lib/shared/design/life_kit.dart').readAsStringSync();
    expect(s, contains('const double kLifeTouchTarget = 48;'));
  });

  test('the scan sees controls (it is not an empty pass)', () {
    var icon = 0;
    for (final f in _libFiles()) {
      icon += RegExp(r'\bIconButton\(').allMatches(f.readAsStringSync()).length;
    }
    expect(icon, greaterThan(20));
  });
}
