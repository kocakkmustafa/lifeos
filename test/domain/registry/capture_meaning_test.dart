// L2-036 — a captured sentence keeps its day and value as a record of the
// shared schema. The Rust core judges the same record texts
// (`registry/tests.rs`); it does not read sentences.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/record_decision.dart';

/// The Dart program of the Flutter SDK this test runs with.
String _dart() {
  final config = File('.dart_tool/package_config.json').absolute;
  final packages =
      (jsonDecode(config.readAsStringSync())
              as Map<String, Object?>)['packages']!
          as List;
  final flutter = packages.cast<Map<String, Object?>>().singleWhere(
    (p) => p['name'] == 'flutter',
  );
  final sdk = Directory.fromUri(
    config.uri.resolve(flutter['rootUri']! as String),
  ).parent.parent;
  return '${sdk.path}/bin/cache/dart-sdk/bin/dart';
}

/// The records the sentences of [zone] become, made in a process that lives in
/// that time zone: a running process cannot change its own.
Future<Map<String, Object?>> _recordsIn(String zone) async {
  final process = await Process.start(
    _dart(),
    [
      '--packages=.dart_tool/package_config.json',
      'test/fixtures/capture_meaning_case.dart',
      zone,
    ],
    environment: {'TZ': zone},
  );
  final limit = Timer(const Duration(seconds: 90), process.kill);
  final out = process.stdout.transform(utf8.decoder).join();
  final err = process.stderr.transform(utf8.decoder).join();
  final code = await process.exitCode;
  limit.cancel();
  expect(code, 0, reason: '$zone: ${await err}');
  return jsonDecode(await out) as Map<String, Object?>;
}

void main() {
  final doc =
      jsonDecode(
            File(
              'test/fixtures/registry/capture_meaning.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;
  List<Map<String, Object?>> list(String key) =>
      (doc[key]! as List).cast<Map<String, Object?>>();
  final nowMs = doc['nowMs']! as int;
  final all = [for (final k in _counts.keys) ...list(k)];

  test('number of examples is fixed, names are unique', () {
    expect({for (final k in _counts.keys) k: list(k).length}, _counts);
    expect(all.map((r) => r['name']).toSet(), hasLength(all.length));
  });

  for (final (zone, count) in [
    ('Europe/Istanbul', 37),
    ('Europe/Berlin', 2),
    ('America/New_York', 2),
    ('Africa/Cairo', 2),
    ('Asia/Kolkata', 1),
  ]) {
    test('sentences said in $zone', () async {
      final want = {
        for (final row in [...list('said'), ...list('asked')])
          if (row['zone'] == zone) row['name']! as String: row['record'],
      };
      expect(want, hasLength(count));
      expect(await _recordsIn(zone), want);
    }, timeout: const Timeout(Duration(seconds: 110)));
  }

  for (final (key, access) in [
    ('said', RecordAccess.editable),
    ('wrong', RecordAccess.rejected),
    // Wrong, but nothing in the record shows it: the writer has to prevent it.
    ('unseen', RecordAccess.editable),
  ]) {
    for (final row in list(key)) {
      test('$key: ${row['name']}', () {
        final got = decideRecord(row['record']! as String, nowMs: nowMs);
        expect(got.access, access);
        expect(
          got.violations.map((v) => v.name).toList(),
          row['violations'] ?? isEmpty,
        );
      });
    }
  }
}

const _counts = {'said': 42, 'asked': 2, 'wrong': 8, 'unseen': 3};
