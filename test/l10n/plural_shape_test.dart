// A count is chosen once: a plural inside a plural of the same count picks
// nothing and hides that the sentence itself has no separate form for one.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Names of the arguments that a plural in [message] uses again inside itself.
Set<String> _nestedPlurals(String message) {
  final opening = RegExp(r'^\{\s*(\w+)\s*,\s*plural\s*,');
  final open = <String?>[];
  final nested = <String>{};
  for (var i = 0; i < message.length; i++) {
    if (message[i] == '{') {
      final name = opening.firstMatch(message.substring(i))?.group(1);
      if (name != null && open.contains(name)) nested.add(name);
      open.add(name);
    } else if (message[i] == '}' && open.isNotEmpty) {
      open.removeLast();
    }
  }
  return nested;
}

void main() {
  test('no language file nests a plural inside a plural of the same count', () {
    final found = <String>[];
    final files = Directory(
      'lib/l10n',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.arb'));
    for (final file in files) {
      final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      for (final entry in arb.entries) {
        final value = entry.value;
        if (entry.key.startsWith('@') || value is! String) continue;
        if (_nestedPlurals(value).isNotEmpty) {
          found.add('${file.path}: ${entry.key}');
        }
      }
    }
    expect(files, isNotEmpty);
    expect(found, isEmpty);
  });
}
