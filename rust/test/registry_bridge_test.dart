// LIFE-205: the shared registry examples through the bridge. Runs with
// `dart test` inside `rust/`; `cargo test` and `flutter test` read the same file.
import 'dart:convert';
import 'dart:io';

import 'package:lifeos_rust/lifeos_rust.dart';
import 'package:test/test.dart';

void main() {
  final doc =
      jsonDecode(
            File('../test/fixtures/registry/vectors.json').readAsStringSync(),
          )
          as Map<String, Object?>;
  final nowMs = doc['nowMs']! as int;

  setUpAll(
    () async => RustLib.init(
      externalLibrary: ExternalLibrary.open(
        '.dart_tool/lib/liblifeos_rust.dylib',
      ),
    ),
  );

  for (final d in (doc['decisions']! as List).cast<Map<String, Object?>>()) {
    test('decision: ${d['name']}', () {
      final got = registryDecide(text: d['text']! as String, nowMs: nowMs);
      expect(got.access.name, d['access']);
      expect(got.violations, d['violations']);
    });
  }

  test('valid and invalid records', () {
    for (final key in ['valid', 'invalid']) {
      for (final v in (doc[key]! as List).cast<Map<String, Object?>>()) {
        final got = registryDecide(
          text: jsonEncode(v['envelope']),
          nowMs: nowMs,
        );
        expect(
          got.violations,
          v['expected'] ?? isEmpty,
          reason: '${v['name']}',
        );
      }
    }
  });
}
