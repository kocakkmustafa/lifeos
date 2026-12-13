import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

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
    expect(dart.length, 8);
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
}
