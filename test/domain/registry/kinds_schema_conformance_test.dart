import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

/// `assets/registry/kinds.schema.json` ile `kKindRegistry` birebir uyum testi.
/// JSON Schema kütüphanesi yok; şema yapısı elle okunur. Tür, sürüm, zorunlu
/// alan kümesi, alan kümesi ve alan tipi iki yönde eşleşir.

Map<String, Object?> _loadSchema() {
  final f = File('assets/registry/kinds.schema.json');
  return Map<String, Object?>.from(jsonDecode(f.readAsStringSync()) as Map);
}

Map<String, Object?> _m(Object? o) => Map<String, Object?>.from(o! as Map);

/// Şema parçasını Dart `PayloadFieldType` adlarına indirger.
String _shape(Map<String, Object?> s) {
  switch (s['type']) {
    case 'string':
      if (s['format'] == 'uuid') return 'uuid';
      return s['pattern'] == r'\S' ? 'string' : 'rawString';
    case 'array':
      return 'array<${_shape(_m(s['items']))}>';
    case null:
      // Any JSON value: the empty schema.
      return s.isEmpty ? 'any' : 'unknown $s';
    default:
      return '${s['type']}';
  }
}

String _dartShape(PayloadFieldType t) => switch (t) {
  PayloadFieldType.string => 'string',
  PayloadFieldType.integer => 'integer',
  PayloadFieldType.number => 'number',
  PayloadFieldType.boolean => 'boolean',
  PayloadFieldType.stringList => 'array<string>',
  PayloadFieldType.uuidList => 'array<uuid>',
  PayloadFieldType.text => 'rawString',
  PayloadFieldType.any => 'any',
};

/// Şemadaki her `oneOf` girdisi: (kind, kindVersion) → tanım.
Map<(String, int), Map<String, Object?>> _schemaKinds(
  Map<String, Object?> schema,
) {
  final defs = _m(schema['\$defs']);
  final out = <(String, int), Map<String, Object?>>{};
  for (final ref in schema['oneOf']! as List) {
    final name = (_m(ref)['\$ref']! as String).split('/').last;
    final def = _m(defs[name]);
    final props = _m(def['properties']);
    final key = (
      _m(props['kind'])['const']! as String,
      _m(props['kindVersion'])['const']! as int,
    );
    if (out.containsKey(key)) throw StateError('şemada yinelenen $key');
    out[key] = def;
  }
  return out;
}

void main() {
  final schema = _loadSchema();
  final kinds = _schemaKinds(schema);

  test('şema Draft 2020-12 ve sürümlü', () {
    expect(schema[r'$schema'], 'https://json-schema.org/draft/2020-12/schema');
    expect(schema['x-registryVersion'], isA<int>());
  });

  test('tür+sürüm kümesi iki yönde aynı', () {
    final dart = <(String, int)>{
      for (final e in kKindRegistry.entries)
        for (final v in e.value.keys) (e.key, v),
    };
    expect(kinds.keys.toSet(), dart);
    // 8 kinds; version 2 (L2-047) for movement, measurement, event, intent
    // and asset. Version 1 of every kind stays. L2-230: the kind `setting`,
    // version 3 of event, measurement, movement and intent, memory 2.
    expect(kKindRegistry.length, 9);
    expect(dart.length, 19);
    for (final k in kKindRegistry.keys) {
      expect(dart, contains((k, 1)), reason: k);
    }
  });

  test('LIFE-133a: görünür alan/grup Dart tablosu = şema = ortak vektör', () {
    final vectors = _m(
      jsonDecode(
        File('test/fixtures/registry/vectors.json').readAsStringSync(),
      ),
    );
    expect(
      (schema['x-visibleGroups']! as List).cast<String>(),
      kVisibleGroups.toList(),
    );
    expect(
      (vectors['visibleGroups']! as List).cast<String>(),
      kVisibleGroups.toList(),
    );
    // LIFE-133b: kayıt group enum'u kapalı kümeyle aynı.
    final groupProp = _m(
      _m(_m(_m(schema['\$defs'])['envelope'])['properties'])['group'],
    );
    expect(
      (groupProp['enum']! as List).cast<String>(),
      kVisibleGroups.toList(),
    );
    final ui = {
      for (final r in (vectors['kindUi']! as List).map(_m))
        r['kind']! as String: r,
    };
    expect(ui.keys.toSet(), kKindRegistry.keys.toSet());
    for (final entry in kKindRegistry.entries) {
      for (final spec in entry.value.values) {
        final def = kinds[(spec.kind, spec.version)]!;
        expect(def['x-userVisible'], spec.userVisible, reason: spec.kind);
        expect(def['x-visibleGroup'], spec.visibleGroup, reason: spec.kind);
        expect(ui[spec.kind]!['userVisible'], spec.userVisible);
        expect(ui[spec.kind]!['visibleGroup'], spec.visibleGroup);
        expect(kVisibleGroups.contains(spec.visibleGroup), isTrue);
        expect(spec.visibleGroup == kVisibleGroupSystem, !spec.userVisible);
      }
    }
  });

  for (final entry in kKindRegistry.entries) {
    for (final spec in entry.value.values) {
      test('${spec.kind} v${spec.version}: yük alanları şemayla eşleşir', () {
        final def = kinds[(spec.kind, spec.version)]!;
        final payload = _m(_m(def['properties'])['payload']);
        final props = _m(payload['properties']);
        // Alan adı kümesi iki yönde aynı.
        expect(props.keys.toSet(), spec.fields.map((f) => f.name).toSet());
        // Zorunlu alan kümesi iki yönde aynı.
        expect(
          (payload['required']! as List).cast<String>().toSet(),
          spec.requiredFields.map((f) => f.name).toSet(),
        );
        // Alan tipi eşleşir.
        for (final f in spec.fields) {
          expect(
            _shape(_m(props[f.name])),
            _dartShape(f.type),
            reason: '${spec.kind}.${f.name}',
          );
          expect(
            _m(props[f.name])['x-local'] ?? false,
            f.local,
            reason: '${spec.kind}.${f.name}',
          );
        }
        // Yük sıkıdır (bilinmeyen alan reddi).
        expect(payload['additionalProperties'], false);
        expect(def['unevaluatedProperties'], false);
      });
    }
  }

  test('zarf tanımı RegistryEnvelope.toJson alanlarıyla eşleşir', () {
    final env = _m(_m(schema['\$defs'])['envelope']);
    final json = const RegistryEnvelope(
      id: 'x',
      ownerRef: 'x',
      kind: 'x',
      kindVersion: 1,
      occurredAt: 0,
      recordedAt: 0,
      localDay: '2000-01-01',
      utcOffsetMinutes: 0,
      source: RegistrySource.sync,
      revision: 1,
      payload: {},
    ).toJson();
    expect(_m(env['properties']).keys.toSet(), json.keys.toSet());
    final required = (env['required']! as List).cast<String>().toSet();
    expect(
      required,
      json.keys.toSet()..removeAll({'deletedAt', 'visible', 'group'}),
    );
    expect(
      (_m(_m(env['properties'])['source'])['enum']! as List).toSet(),
      RegistrySource.values.map((s) => s.name).toSet(),
    );
  });

  test('şema sınırları doğrulayıcı sabitleriyle eşleşir', () {
    final defs = _m(schema['\$defs']);
    final props = _m(_m(defs['envelope'])['properties']);
    for (final k in ['occurredAt', 'recordedAt', 'deletedAt']) {
      expect(_m(props[k])['minimum'], 0, reason: k);
      expect(_m(props[k])['maximum'], kMaxTimestampMs, reason: k);
    }
    final off = _m(props['utcOffsetMinutes']);
    expect(off['minimum'], kMinUtcOffsetMinutes);
    expect(off['maximum'], kMaxUtcOffsetMinutes);
    expect(_m(props['revision'])['minimum'], 1);
    final conf = _m(
      _m(_m(_m(defs['inference_v1'])['properties'])['payload'])['properties'],
    )['confidence'];
    expect(_m(conf)['minimum'], 0);
    expect(_m(conf)['maximum'], 1);
  });

  test('UUID pattern şemada var ve doğrulayıcıyla aynı kümeyi kabul eder', () {
    final defs = _m(schema['\$defs']);
    final idSchema = _m(_m(_m(defs['envelope'])['properties'])['id']);
    final re = RegExp(idSchema['pattern']! as String);
    final r = RegistryValidator(nowMs: () => 1800000000000);
    const samples = [
      '11111111-1111-4111-8111-111111111111',
      'ABCDEF01-2345-6789-abcd-ef0123456789',
      'not-a-uuid',
      '',
      '1111111-1111-4111-8111-111111111111',
      '11111111-1111-4111-8111-11111111111g',
    ];
    for (final s in samples) {
      final base = RegistryEnvelope(
        id: s,
        ownerRef: 'guest',
        kind: kKindIntent,
        kindVersion: 1,
        occurredAt: 1700000000000,
        recordedAt: 1700000001000,
        localDay: '2023-11-15',
        utcOffsetMinutes: 180,
        source: RegistrySource.userStated,
        revision: 1,
        payload: {'title': 't', 'status': 's'},
      );
      expect(
        re.hasMatch(s),
        !r.validate(base).contains(RegistryViolation.invalidId),
        reason: s,
      );
    }
    for (final path in [
      ['memory_v1', 'relatedIds'],
      ['inference_v1', 'basisIds'],
    ]) {
      final items = _m(
        _m(
          _m(_m(_m(defs[path[0]])['properties'])['payload'])['properties'],
        )[path[1]],
      )['items'];
      expect(_m(items)['pattern'], idSchema['pattern'], reason: path[1]);
    }
  });
}
