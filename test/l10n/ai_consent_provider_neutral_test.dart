import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no ARB file names a specific AI provider in user-facing copy', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(files.length, greaterThanOrEqualTo(17));
    for (final f in files) {
      expect(
        f.readAsStringSync().toLowerCase(),
        isNot(contains('gemini')),
        reason: f.path,
      );
    }
  });
}
