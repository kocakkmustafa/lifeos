import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/record_decision.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Same file and same expectations as `registry/tests.rs` and
/// `rust/test/registry_bridge_test.dart`.
void main() {
  final doc =
      jsonDecode(File('test/fixtures/registry/vectors.json').readAsStringSync())
          as Map<String, Object?>;
  List<Map<String, Object?>> list(String key) =>
      (doc[key]! as List).cast<Map<String, Object?>>();
  final nowMs = doc['nowMs']! as int;
  final decisions = list('decisions');

  test('number of examples is fixed, names are unique', () {
    expect(decisions, hasLength(30));
    expect(decisions.map((d) => d['name']).toSet(), hasLength(30));
    expect(
      decisions.map((d) => d['access']).toSet(),
      RecordAccess.values.map((a) => a.name).toSet(),
    );
  });

  for (final d in decisions) {
    test('decision: ${d['name']}', () {
      final text = d['text']! as String;
      final got = decideRecord(text, nowMs: nowMs);
      expect(got.access.name, d['access']);
      expect(got.violations.map((v) => v.name).toList(), d['violations']);
      if (got.access == RecordAccess.rejected || d['onlyText'] == true) return;

      final record = jsonDecode(text) as Map<String, Object?>;
      expect(
        jsonEncode(RegistryEnvelope.fromJson(record).toJson()),
        jsonEncode(record),
        reason: 'unchanged on the way back',
      );
    });
  }

  test('every valid record comes back unchanged and is editable', () {
    for (final v in list('valid')) {
      final record = v['envelope']! as Map<String, Object?>;
      final back = RegistryEnvelope.fromJson(record).toJson();
      // An absent or null optional field is written with its default.
      final given = {...record}..removeWhere((_, value) => value == null);
      expect({...back, ...given}, back, reason: '${v['name']}');
      expect(
        decideRecord(jsonEncode(record), nowMs: nowMs).access,
        RecordAccess.editable,
        reason: '${v['name']}',
      );
    }
  });
}
