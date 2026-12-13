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

final Map<String, _Mutation> _mutations = {
  'id bozuk': (e, r) => e.copyWith(id: 'not-a-uuid'),
  'ownerRef boş': (e, r) => e.copyWith(ownerRef: ''),
  'bilinmeyen kind': (e, r) => e.copyWith(kind: 'unknown_kind'),
  'bilinmeyen sürüm': (e, r) => e.copyWith(kindVersion: 2 + r.nextInt(50)),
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

void main() {
  group('RegistryValidator', () {
    test('(1) her çekirdek tür için örnek geçerli; 8 tür var', () {
      expect(kKindRegistry.keys.toSet(), {
        'capture_input', 'event', 'measurement', 'movement', 'asset',
        'memory', 'intent', 'inference', //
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
            isNotEmpty,
            reason: '$name · örnek $i · ${broken.toJson()}',
          );
          rejected++;
        }
        expect(rejected, 600);
      },
    );
  });
}
