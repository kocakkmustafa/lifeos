import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

import 'registry_test_support.dart';

const _validator = RegistryValidator(nowMs: _now);
int _now() => kTestNowMs;

/// Tek alanı bozar; sonuç MUTLAKA geçersiz olmalıdır.
typedef _Mutation = RegistryEnvelope Function(RegistryEnvelope e, Random r);

int _newestVersion(String kind) => kKindRegistry[kind]!.keys.reduce(max);

final Map<String, _Mutation> _mutations = {
  'id bozuk': (e, r) => e.copyWith(id: 'not-a-uuid'),
  'ownerRef boş': (e, r) => e.copyWith(ownerRef: ''),
  'ownerRef boşluk': (e, r) => e.copyWith(ownerRef: ' \t '),
  'occurredAt yıl 10000+': (e, r) =>
      e.copyWith(occurredAt: kMaxTimestampMs + 1 + r.nextInt(1000)),
  'occurredAt dev değer': (e, r) =>
      e.copyWith(occurredAt: 9000000000000000 + r.nextInt(1000)),
  'recordedAt eksi': (e, r) => e.copyWith(recordedAt: -1 - r.nextInt(1000)),
  'deletedAt eksi': (e, r) => e.copyWith(deletedAt: -1 - r.nextInt(1000)),
  'bilinmeyen kind': (e, r) => e.copyWith(kind: 'unknown_kind'),
  // Read from the registry: the newest version differs from kind to kind.
  'bilinmeyen sürüm': (e, r) =>
      e.copyWith(kindVersion: _newestVersion(e.kind) + 1 + r.nextInt(50)),
  'sürüm 0': (e, r) => e.copyWith(kindVersion: 0),
  'revision 0': (e, r) => e.copyWith(revision: -r.nextInt(5)),
  'recordedAt gelecekte': (e, r) =>
      e.copyWith(recordedAt: kTestNowMs + 1 + r.nextInt(100000)),
  'localDay başka gün': (e, r) {
    final shifted = LocalDay.fromUtc(
      e.occurredAt + 24 * 3600000 * (1 + r.nextInt(3)),
      e.utcOffsetMinutes,
    );
    return e.copyWith(localDay: shifted.toString());
  },
  'localDay biçimsiz': (e, r) => e.copyWith(localDay: '2026-13-40'),
  'ofset aralık dışı': (e, r) => e.copyWith(utcOffsetMinutes: 5000),
  'occurredAt eksi': (e, r) => e.copyWith(occurredAt: -1 - r.nextInt(1000)),
  'zorunlu yük alanı eksik': (e, r) {
    final spec = lookupKind(e.kind, e.kindVersion)!;
    final req = spec.requiredFields.toList();
    final p = Map<String, Object?>.of(e.payload)
      ..remove(req[r.nextInt(req.length)].name);
    return e.copyWith(payload: p);
  },
  'yük alanı yanlış tür': (e, r) {
    final spec = lookupKind(e.kind, e.kindVersion)!;
    final name = spec.requiredFields.first.name;
    final p = Map<String, Object?>.of(e.payload)..[name] = true;
    return e.copyWith(payload: p);
  },
  'fazladan yük alanı': (e, r) =>
      e.copyWith(payload: {...e.payload, 'extra': 1}),
};

/// Her mutasyonun üretmesi GEREKEN ihlal kodu.
const Map<String, RegistryViolation> _expected = {
  'id bozuk': RegistryViolation.invalidId,
  'ownerRef boş': RegistryViolation.emptyOwnerRef,
  'ownerRef boşluk': RegistryViolation.emptyOwnerRef,
  'bilinmeyen kind': RegistryViolation.unknownKind,
  'bilinmeyen sürüm': RegistryViolation.unknownKindVersion,
  'sürüm 0': RegistryViolation.unknownKindVersion,
  'revision 0': RegistryViolation.invalidRevision,
  'recordedAt gelecekte': RegistryViolation.recordedInFuture,
  'localDay başka gün': RegistryViolation.localDayMismatch,
  'localDay biçimsiz': RegistryViolation.invalidLocalDay,
  'ofset aralık dışı': RegistryViolation.invalidUtcOffset,
  'occurredAt eksi': RegistryViolation.invalidTimestamp,
  'occurredAt yıl 10000+': RegistryViolation.invalidTimestamp,
  'occurredAt dev değer': RegistryViolation.invalidTimestamp,
  'recordedAt eksi': RegistryViolation.invalidTimestamp,
  'deletedAt eksi': RegistryViolation.invalidTimestamp,
  'zorunlu yük alanı eksik': RegistryViolation.missingPayloadField,
  'yük alanı yanlış tür': RegistryViolation.wrongPayloadType,
  'fazladan yük alanı': RegistryViolation.invalidPayload,
};

void main() {
  group('RegistryValidator', () {
    test('mutasyon tablosu ile beklenen kodlar aynı anahtarlara sahip', () {
      expect(_mutations.keys.toSet(), _expected.keys.toSet());
    });

    test('doğrulayıcı hiçbir zaman fırlatmaz: uç zaman damgaları', () {
      final r = Random(kSeed + 9);
      final base = randomValidEnvelope(r);
      for (final t in [
        -1,
        0,
        kMaxTimestampMs,
        kMaxTimestampMs + 1,
        8640000000000000,
        9223372036854775807,
        -9223372036854775808,
      ]) {
        for (final off in [-720, 0, 840]) {
          expect(
            () => _validator.validate(
              base.copyWith(occurredAt: t, utcOffsetMinutes: off),
            ),
            returnsNormally,
            reason: 't=$t off=$off',
          );
        }
      }
      // 9999-12-31 23:59 UTC + 14 saat: yıl 10000'e taşar; ihlal döner.
      final edge = base.copyWith(
        occurredAt: kMaxTimestampMs,
        recordedAt: 0,
        utcOffsetMinutes: 840,
        localDay: '9999-12-31',
      );
      expect(
        _validator.validate(edge),
        contains(RegistryViolation.localDayMismatch),
      );
    });

    test('measurement: value/absent çelişkisi ve eksikliği reddedilir', () {
      final r = Random(kSeed + 10);
      final base = randomValidEnvelope(r).copyWith(kind: kKindMeasurement);
      Map<String, Object?> p(Map<String, Object?> extra) => {
        'metric': 'steps',
        'unit': 'count',
        ...extra,
      };
      expect(
        _validator.validate(base.copyWith(payload: p({'value': 5}))),
        isEmpty,
      );
      expect(
        _validator.validate(base.copyWith(payload: p({'absent': true}))),
        isEmpty,
      );
      for (final extra in <Map<String, Object?>>[
        {},
        {'absent': false},
        {'value': 5, 'absent': true},
      ]) {
        expect(
          _validator.validate(base.copyWith(payload: p(extra))),
          contains(RegistryViolation.invalidPayload),
          reason: '$extra',
        );
      }
    });

    test('asset: yarım Money reddedilir', () {
      final r = Random(kSeed + 11);
      final base = randomValidEnvelope(r).copyWith(kind: kKindAsset);
      Map<String, Object?> p(Map<String, Object?> extra) => {
        'name': 'a',
        'assetType': 'cash',
        ...extra,
      };
      expect(
        _validator.validate(
          base.copyWith(payload: p({'amountMinor': -5, 'currency': 'TRY'})),
        ),
        isEmpty,
      );
      for (final extra in <Map<String, Object?>>[
        {'amountMinor': 5},
        {'currency': 'TRY'},
      ]) {
        expect(
          _validator.validate(base.copyWith(payload: p(extra))),
          contains(RegistryViolation.invalidMoney),
          reason: '$extra',
        );
      }
      expect(
        _validator.validate(
          base.copyWith(payload: p({'amountMinor': 5, 'currency': 'try'})),
        ),
        contains(RegistryViolation.invalidMoney),
      );
    });

    test('inference: confidence 0..1 aralığı', () {
      final r = Random(kSeed + 12);
      final base = randomValidEnvelope(r).copyWith(kind: kKindInference);
      Map<String, Object?> p(num c) => {
        'statement': 's',
        'confidence': c,
        'basisIds': <String>[],
      };
      for (final ok in [0, 0.5, 1]) {
        expect(_validator.validate(base.copyWith(payload: p(ok))), isEmpty);
      }
      for (final bad in [-0.01, 1.01, 5]) {
        expect(
          _validator.validate(base.copyWith(payload: p(bad))),
          contains(RegistryViolation.invalidPayload),
          reason: '$bad',
        );
      }
    });

    test('copyWith: clearDeletedAt / clearGroup null\'a döndürür', () {
      final r = Random(kSeed + 13);
      final e = randomValidEnvelope(r).copyWith(deletedAt: 5, group: 'g');
      final c = e.copyWith(clearDeletedAt: true, clearGroup: true);
      expect(c.deletedAt, isNull);
      expect(c.group, isNull);
    });

    test('(1) her çekirdek tür için örnek geçerli; 9 tür var', () {
      expect(kKindRegistry.keys.toSet(), {
        'capture_input', 'event', 'measurement', 'movement', 'asset',
        'memory', 'intent', 'inference', 'setting', //
      });
      final r = Random(kSeed);
      for (final kind in kKindRegistry.keys) {
        final e = randomValidEnvelope(
          r,
        ).copyWith(kind: kind, payload: randomPayload(r, kind));
        expect(_validator.validate(e), isEmpty, reason: kind);
      }
    });

    test('(2) occurredAt/recordedAt ayrı; recordedAt gelecekte reddedilir', () {
      final r = Random(kSeed + 2);
      final e = randomValidEnvelope(r).copyWith(
        occurredAt: kTestNowMs - 10000,
        recordedAt: kTestNowMs - 1,
        localDay: LocalDay.fromUtc(kTestNowMs - 10000, 0).toString(),
        utcOffsetMinutes: 0,
      );
      expect(_validator.validate(e), isEmpty);
      // occurredAt gelecekte olabilir (niyet/plan); recordedAt olamaz.
      final planned = e.copyWith(
        occurredAt: kTestNowMs + 86400000,
        localDay: LocalDay.fromUtc(kTestNowMs + 86400000, 0).toString(),
      );
      expect(_validator.validate(planned), isEmpty);
      expect(
        _validator.validate(e.copyWith(recordedAt: kTestNowMs + 1)),
        contains(RegistryViolation.recordedInFuture),
      );
      // Saat enjekte: ilerletilen saatte aynı kayıt geçerli.
      final later = RegistryValidator(nowMs: () => kTestNowMs + 5);
      expect(later.validate(e.copyWith(recordedAt: kTestNowMs + 1)), isEmpty);
    });

    test('(3) para: movement Money zorunlu, tutar > 0, ISO kod', () {
      final r = Random(kSeed + 3);
      final base = randomValidEnvelope(r).copyWith(
        kind: kKindMovement,
        payload: {'amountMinor': 1250, 'currency': 'TRY', 'direction': 'out'},
      );
      expect(_validator.validate(base), isEmpty);
      for (final p in <Map<String, Object?>>[
        {'currency': 'TRY', 'direction': 'out'},
        {'amountMinor': 1250, 'direction': 'out'},
        {'amountMinor': 12.5, 'currency': 'TRY', 'direction': 'out'},
        {'amountMinor': 0, 'currency': 'TRY', 'direction': 'out'},
        {'amountMinor': -5, 'currency': 'TRY', 'direction': 'out'},
        {'amountMinor': 5, 'currency': 'try', 'direction': 'out'},
        {'amountMinor': 5, 'currency': 'TRY', 'direction': 'sideways'},
      ]) {
        expect(
          _validator.validate(base.copyWith(payload: p)),
          isNotEmpty,
          reason: '$p',
        );
      }
    });

    test(
      '(4) yerel gün: ofsetle uyumsuz gün reddedilir, gece yarısı sınırı',
      () {
        final r = Random(kSeed + 4);
        // 2026-12-13 23:30 UTC, +03:00 → yerel gün 2026-12-14
        final t = DateTime.utc(2026, 12, 13, 23, 30).millisecondsSinceEpoch;
        final e = randomValidEnvelope(r).copyWith(
          occurredAt: t,
          recordedAt: t + 1000,
          utcOffsetMinutes: 180,
          localDay: '2026-12-14',
        );
        expect(_validator.validate(e), isEmpty);
        expect(
          _validator.validate(e.copyWith(localDay: '2026-12-13')),
          contains(RegistryViolation.localDayMismatch),
        );
      },
    );

    test('(5) revizyon yalnız +1 artar; kimlik değişmez', () {
      final r = Random(kSeed + 5);
      for (var i = 0; i < 100; i++) {
        final prev = randomValidEnvelope(r);
        final ok = prev.copyWith(revision: prev.revision + 1);
        expect(_validator.validateTransition(prev, ok), isEmpty);
        for (final bad in [
          prev.revision,
          prev.revision - 1,
          prev.revision + 2,
        ]) {
          expect(
            _validator.validateTransition(prev, prev.copyWith(revision: bad)),
            contains(RegistryViolation.revisionNotIncrement),
          );
        }
        expect(
          _validator.validateTransition(prev, ok.copyWith(id: randomUuid(r))),
          contains(RegistryViolation.identityChanged),
        );
      }
    });

    test(
      '(7) tohumlu döngü: 600 geçerli zarf geçer, tek alan bozulunca reddedilir',
      () {
        final r = Random(kSeed);
        final names = _mutations.keys.toList();
        var rejected = 0;
        for (var i = 0; i < 600; i++) {
          final e = randomValidEnvelope(r);
          expect(
            _validator.validate(e),
            isEmpty,
            reason: 'örnek $i: ${e.toJson()}',
          );
          final name = names[i % names.length];
          final broken = _mutations[name]!(e, r);
          expect(
            _validator.validate(broken),
            contains(_expected[name]),
            reason: '$name · örnek $i · ${broken.toJson()}',
          );
          rejected++;
        }
        expect(rejected, 600);
      },
    );
  });
}
