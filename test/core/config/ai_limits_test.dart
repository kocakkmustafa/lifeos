import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/config/ai_limits.dart';

/// L2-113: the server's policy row decides; the app only says the number.
void main() {
  test('the app says the limit the server enforces', () {
    final migrations =
        Directory('supabase/migrations')
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.sql'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final set = RegExp(r'^(?!\s*--).*\bdaily_requests\s*=\s*(\d+)\b');
    final values = [
      for (final file in migrations)
        for (final line in file.readAsLinesSync())
          if (set.firstMatch(line) case final match?) int.parse(match[1]!),
    ];

    expect(values, isNotEmpty);
    expect(kAiDailyRequestLimit, values.last);
  });
}
