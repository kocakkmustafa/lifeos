import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

import 'registry_test_support.dart';

// L2-047 · kinds version 2 (contract L2-045 section 6). Version 2 is
// additive: version 1 of every kind keeps its fields and its records stay
// valid; version 2 carries the old Drift fields, takes any text, and keeps the
// version 1 rules for a version 1 field that is present.

const _validator = RegistryValidator(nowMs: _now);
int _now() => kTestNowMs;

/// Version 1 as it was before L2-047: kind → field → (type, required).
const Map<String, Map<String, (PayloadFieldType, bool)>> _v1 = {
  'capture_input': {
    'rawText': (PayloadFieldType.string, true),
    'channel': (PayloadFieldType.string, true),
  },
  'event': {
    'title': (PayloadFieldType.string, true),
    'durationMs': (PayloadFieldType.integer, false),
  },
  'measurement': {
    'metric': (PayloadFieldType.string, true),
    'unit': (PayloadFieldType.string, true),
    'value': (PayloadFieldType.number, false),
    'absent': (PayloadFieldType.boolean, false),
  },
  'movement': {
    'amountMinor': (PayloadFieldType.integer, true),
    'currency': (PayloadFieldType.string, true),
    'direction': (PayloadFieldType.string, true),
    'category': (PayloadFieldType.string, false),
  },
  'asset': {
    'name': (PayloadFieldType.string, true),
    'assetType': (PayloadFieldType.string, true),
    'amountMinor': (PayloadFieldType.integer, false),
    'currency': (PayloadFieldType.string, false),
  },
  'memory': {
    'text': (PayloadFieldType.string, true),
    'relatedIds': (PayloadFieldType.uuidList, false),
  },
  'intent': {
    'title': (PayloadFieldType.string, true),
    'status': (PayloadFieldType.string, true),
  },
  'inference': {
    'statement': (PayloadFieldType.string, true),
    'confidence': (PayloadFieldType.number, true),
    'basisIds': (PayloadFieldType.uuidList, true),
  },
  // L2-230: a kind of its own since its version 1.
  'setting': {
    'key': (PayloadFieldType.string, true),
    'value': (PayloadFieldType.any, false),
  },
};

RegistryEnvelope _v2(String kind, Map<String, Object?> payload) =>
    randomValidEnvelope(
      Random(kSeed),
    ).copyWith(kind: kind, kindVersion: 2, payload: payload);

List<RegistryViolation> _check(String kind, Map<String, Object?> payload) =>
    _validator.validate(_v2(kind, payload));

void main() {
  test('version 1 of every kind is unchanged', () {
    expect(kKindRegistry.keys.toSet(), _v1.keys.toSet());
    for (final MapEntry(key: kind, value: fields) in _v1.entries) {
      final spec = lookupKind(kind, 1)!;
      expect(
        {for (final f in spec.fields) f.name: (f.type, f.required)},
        fields,
        reason: kind,
      );
    }
  });

  test('version 1 records of every kind still validate', () {
    final r = Random(kSeed + 47);
    for (var i = 0; i < 400; i++) {
      final e = randomValidEnvelope(r);
      expect(e.kindVersion, 1);
      expect(_validator.validate(e), isEmpty, reason: e.kind);
    }
  });

  test('version 2 exists for the five kinds of the old sources and, for the '
      'stores not moved yet, memory', () {
    expect(
      {
        for (final e in kKindRegistry.entries)
          if (e.value.containsKey(2)) e.key,
      },
      {
        kKindMovement,
        kKindMeasurement,
        kKindEvent,
        kKindIntent,
        kKindAsset,
        kKindMemory,
      },
    );
    for (final e in kKindRegistry.entries) {
      expect(
        e.value.keys.toSet().difference({1, 2, 3}),
        isEmpty,
        reason: e.key,
      );
      final v2 = e.value[2];
      if (v2 == null) continue;
      final v1 = e.value[1]!;
      expect(v2.userVisible, v1.userVisible, reason: e.key);
      expect(v2.visibleGroup, v1.visibleGroup, reason: e.key);
      // Every version 1 field is still there, optional; strings are text
      // except the money and metric codes, which keep their rule.
      for (final f in v1.fields) {
        final g = v2.field(f.name);
        expect(g, isNotNull, reason: '${e.key}.${f.name}');
        expect(g!.required, isFalse, reason: '${e.key}.${f.name}');
      }
      expect(
        v2.requiredFields.map((f) => f.name).toSet(),
        e.key == kKindAsset ? {'assetClass'} : <String>{},
        reason: e.key,
      );
    }
  });

  test('text takes the empty and the blank string; v1 string does not', () {
    expect(_check(kKindIntent, {'title': '', 'description': ' \t'}), isEmpty);
    final v1 = randomValidEnvelope(Random(kSeed)).copyWith(
      kind: kKindIntent,
      kindVersion: 1,
      payload: {'title': '', 'status': 'active'},
    );
    expect(_validator.validate(v1), [RegistryViolation.invalidPayload]);
  });

  test('movement v2: money and direction rules apply when present', () {
    expect(
      _check(kKindMovement, {'amount': 3.25, 'txType': 'saving'}),
      isEmpty,
    );
    expect(
      _check(kKindMovement, {
        'amountMinor': 1250,
        'currency': 'TRY',
        'direction': 'out',
      }),
      isEmpty,
    );
    expect(_check(kKindMovement, {'amountMinor': 0, 'currency': 'TRY'}), [
      RegistryViolation.invalidMoney,
    ]);
    expect(_check(kKindMovement, {'amountMinor': 5, 'currency': 'try'}), [
      RegistryViolation.invalidMoney,
    ]);
    expect(_check(kKindMovement, {'currency': 'TRY'}), [
      RegistryViolation.invalidMoney,
    ]);
    expect(_check(kKindMovement, {'direction': 'sideways'}), [
      RegistryViolation.invalidPayload,
    ]);
  });

  test('measurement v2: a metric present follows the v1 metric rule', () {
    expect(
      _check(kKindMeasurement, {
        'metric': 'sleep_hours',
        'unit': 'h',
        'value': 7.5,
      }),
      isEmpty,
    );
    expect(
      _check(kKindMeasurement, {
        'metric': 'sleep_hours',
        'unit': 'kg',
        'value': 7,
      }),
      [RegistryViolation.invalidPayload],
    );
    // A value without a metric is not a measurement of the v1 kind.
    expect(_check(kKindMeasurement, {'value': 3}), [
      RegistryViolation.invalidPayload,
    ]);
    expect(
      _check(kKindMeasurement, {'goalId': 'g-1', 'progressPercent': 40.0}),
      isEmpty,
    );
  });

  test('asset v2: a closed class from the source; money only with amount', () {
    for (final c in kAssetClasses) {
      expect(_check(kKindAsset, {'assetClass': c}), isEmpty, reason: c);
    }
    expect(_check(kKindAsset, {}), [RegistryViolation.missingPayloadField]);
    expect(_check(kKindAsset, {'assetClass': 'vehicle'}), [
      RegistryViolation.invalidPayload,
    ]);
    expect(
      _check(kKindAsset, {
        'assetClass': 'financial',
        'amountMinor': 100,
        'currency': 'EUR',
      }),
      isEmpty,
    );
    expect(
      _check(kKindAsset, {'assetClass': 'financial', 'amountMinor': 100}),
      [RegistryViolation.invalidMoney],
    );
    expect(
      _check(kKindAsset, {'assetClass': 'physical', 'currency': 'usd'}),
      isEmpty,
    );
  });

  test('version 3 is additive: every version 2 field with its type; only a '
      'unit may be empty now', () {
    expect(
      {
        for (final e in kKindRegistry.entries)
          if (e.value.containsKey(3)) e.key,
      },
      {kKindEvent, kKindMeasurement, kKindMovement, kKindIntent},
    );
    for (final versions in kKindRegistry.values) {
      final v2 = versions[2], v3 = versions[3];
      if (v2 == null || v3 == null) continue;
      expect(v3.userVisible, v2.userVisible);
      expect(v3.visibleGroup, v2.visibleGroup);
      expect(v3.requiredFields, isEmpty, reason: v3.kind);
      for (final f in v2.fields) {
        expect(
          v3.field(f.name)?.type,
          f.name == 'unit' ? PayloadFieldType.text : f.type,
          reason: '${v3.kind}.${f.name}',
        );
      }
    }
  });

  test('version 2 payload stays strict; kinds without v2 refuse it', () {
    expect(_check(kKindEvent, {'note': 'x', 'place': 'home'}), [
      RegistryViolation.invalidPayload,
    ]);
    expect(_check(kKindEvent, {'note': 5}), [
      RegistryViolation.wrongPayloadType,
    ]);
    expect(_check(kKindEvent, {'updatedAt': 1.5}), [
      RegistryViolation.wrongPayloadType,
    ]);
    for (final k in [kKindSetting, kKindInference, kKindCaptureInput]) {
      expect(_check(k, {'text': 'x'}), [
        RegistryViolation.unknownKindVersion,
      ], reason: k);
    }
  });
}
