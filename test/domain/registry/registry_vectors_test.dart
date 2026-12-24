import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/narrative/narrative_item.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

/// Dart↔Rust ortak vektörleri (`test/fixtures/registry/vectors.json`).
/// Biçim dosyanın `format` alanında belgelidir.

Map<String, Object?> _m(Object? o) => Map<String, Object?>.from(o! as Map);

Set<String> _codes(List<RegistryViolation> v) => v.map((x) => x.name).toSet();

Set<String> _expected(Map<String, Object?> vec) =>
    (vec['expected']! as List).cast<String>().toSet();

void main() {
  final doc = _m(
    jsonDecode(File('test/fixtures/registry/vectors.json').readAsStringSync()),
  );
  final nowMs = doc['nowMs']! as int;
  final validator = RegistryValidator(nowMs: () => nowMs);
  final valid = (doc['valid']! as List).map(_m).toList();
  final invalid = (doc['invalid']! as List).map(_m).toList();
  final transitions = (doc['transitions']! as List).map(_m).toList();
  final validByName = {for (final v in valid) v['name']! as String: v};

  test('format alanı belgelenmiş ve vektör adları benzersiz', () {
    expect(doc['format'], isA<String>());
    expect(
      (doc['format']! as String).startsWith('lifeos-registry-vectors/'),
      isTrue,
    );
    final names = [
      ...valid.map((v) => v['name']),
      ...invalid.map((v) => v['name']),
      ...transitions.map((v) => v['name']),
    ];
    expect(names.toSet().length, names.length);
  });

  test('vektör sayıları sabit (PR gövdesi ile eşleşir)', () {
    expect(valid.length, 38);
    expect(invalid.length, 102);
    expect(transitions.length, 11);
  });

  test('metrics[]: ortak liste kNarrativeKinds sayısal metrikleriyle aynı', () {
    final metrics = {
      for (final m in (doc['metrics']! as List).map(_m))
        m['metric']! as String: m,
    };
    final numeric = kNarrativeKinds.entries.where(
      (e) => !e.value.textOnly && e.value.unit != 'money',
    );
    expect(metrics.keys.toSet(), numeric.map((e) => e.key).toSet());
    for (final e in numeric) {
      final m = metrics[e.key]!;
      final s = e.value;
      expect(m['unit'], s.unit, reason: e.key);
      expect(m['min'], s.min, reason: e.key);
      expect(m['max'], s.max, reason: e.key);
      expect(m['integer'], s.integer, reason: e.key);
      expect(s.minExclusive, isFalse, reason: e.key);
    }
  });

  test('her tür için en az bir geçerli vektör var', () {
    final kinds = valid.map((v) => _m(v['envelope'])['kind']).toSet();
    expect(kinds.containsAll(kKindRegistry.keys), isTrue);
  });

  test('ihlal kodu kataloğu: format metni enum ile birebir', () {
    final text = doc['format']! as String;
    for (final c in RegistryViolation.values) {
      expect(text.contains(c.name), isTrue, reason: '${c.name} belgelenmemiş');
    }
  });

  test('her ihlal kodu en az bir vektörle (geçersiz ya da geçiş) sınanır', () {
    final seen = <String>{
      for (final v in [...invalid, ...transitions]) ..._expected(v),
    };
    expect(seen, RegistryViolation.values.map((c) => c.name).toSet());
  });

  for (final v in valid) {
    test('geçerli: ${v['name']}', () {
      expect(validator.validateJson(_m(v['envelope'])), isEmpty);
    });
  }

  for (final v in invalid) {
    test('geçersiz: ${v['name']}', () {
      final got = validator.validateJson(_m(v['envelope']));
      expect(_codes(got), _expected(v));
      expect(_expected(v).length, 1, reason: 'her vektör tek ihlal içerir');
    });
  }

  for (final t in transitions) {
    test('geçiş: ${t['name']}', () {
      final prevJson = _m(validByName[t['previous']]!['envelope']);
      final nextJson = {...prevJson, ..._m(t['next'])};
      final prev = RegistryEnvelope.fromJson(prevJson);
      final next = RegistryEnvelope.fromJson(nextJson);
      expect(_codes(validator.validateTransition(prev, next)), _expected(t));
    });
  }
}
