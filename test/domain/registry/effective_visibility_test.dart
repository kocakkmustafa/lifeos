import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/effective_visibility.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

/// LIFE-133b (D10): tür + kayıt görünürlük birleşimi; ortak vektörlerle Rust
/// eşi aynı sonucu verir.
RegistryEnvelope _env(String kind, {bool visible = true, String? group}) =>
    RegistryEnvelope(
      id: '11111111-1111-4111-8111-111111111111',
      ownerRef: 'guest',
      kind: kind,
      kindVersion: 1,
      occurredAt: 1700000000000,
      recordedAt: 1700000001000,
      localDay: '2023-11-15',
      utcOffsetMinutes: 180,
      source: RegistrySource.userStated,
      revision: 1,
      payload: const {},
      visible: visible,
      group: group,
    );

void main() {
  final doc = Map<String, Object?>.from(
    jsonDecode(File('test/fixtures/registry/vectors.json').readAsStringSync())
        as Map,
  );
  final items = (doc['effective']! as List)
      .map((o) => Map<String, Object?>.from(o! as Map))
      .toList();

  test('ortak vektör sayısı sabit', () => expect(items.length, 9));

  for (final v in items) {
    test('etkin: ${v['name']}', () {
      final got = effectiveVisibility(
        _env(
          v['kind']! as String,
          visible: v['visible']! as bool,
          group: v['group'] as String?,
        ),
      );
      expect(
        got,
        EffectiveVisibility(
          visible: v['expectedVisible']! as bool,
          group: v['expectedGroup']! as String,
        ),
      );
    });
  }

  test('görünmez türün görünür işaretli kaydı etkin görünmezdir', () {
    final got = effectiveVisibility(_env(kKindCaptureInput));
    expect(got!.visible, isFalse);
  });

  test('sonuç değer eşitliği: eşit sonuç eşit, farklı alan farklı', () {
    const a = EffectiveVisibility(visible: true, group: 'daily');
    const same = EffectiveVisibility(visible: true, group: 'daily');
    expect(a == same, isTrue);
    expect(a.hashCode, same.hashCode);
    expect(
      a == const EffectiveVisibility(visible: false, group: 'daily'),
      isFalse,
    );
    expect(
      a == const EffectiveVisibility(visible: true, group: 'money'),
      isFalse,
    );
    // Compares unlike types on purpose: a value never equals its group name.
    // ignore: unrelated_type_equality_checks
    expect(a == 'daily', isFalse);
    expect(
      <EffectiveVisibility>{}
        ..add(a)
        ..add(same),
      hasLength(1),
    );
  });

  test('toString alanları gösterir', () {
    const a = EffectiveVisibility(visible: false, group: 'system');
    expect(a.toString(), contains('visible: false'));
    expect(a.toString(), contains('group: system'));
  });

  test('bilinmeyen tür için karar yok', () {
    expect(effectiveVisibility(_env('nope')), isNull);
  });

  test('küme dışı kayıt grubu doğrulayıcıda reddedilir, kümedeki geçer', () {
    final v = RegistryValidator(nowMs: () => 1800000000000);
    final payload = {'title': 'x'};
    expect(
      v.validate(_env('event', group: 'work').copyWith(payload: payload)),
      [RegistryViolation.invalidGroup],
    );
    for (final g in kVisibleGroups) {
      expect(
        v.validate(_env('event', group: g).copyWith(payload: payload)),
        isEmpty,
        reason: g,
      );
    }
  });
}
