import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/narrative/narrative_item.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

import 'registry_test_support.dart';

/// (6, yalnız measurement) Seçilen yol: `metric` alanı `kNarrativeKinds`
/// anahtarlarına bağlıdır; doğrulayıcı birim ve min/max/tamsayı/açık-alt-sınır
/// kısıtlarını uygular. Para türleri `movement`, salt-metin türleri `memory`
/// işidir (sonraki dilim) ve measurement'ta reddedilir.
void main() {
  final validator = RegistryValidator(nowMs: () => kTestNowMs);
  final t = kTestNowMs - 100000;

  RegistryEnvelope env(Map<String, Object?> payload) => RegistryEnvelope(
    id: '00000000-0000-4000-8000-000000000001',
    ownerRef: kGuestOwnerRef,
    kind: kKindMeasurement,
    kindVersion: 1,
    occurredAt: t,
    recordedAt: t + 1,
    localDay: LocalDay.fromUtc(t, 0).toString(),
    utcOffsetMinutes: 0,
    source: RegistrySource.userStated,
    revision: 1,
    payload: payload,
  );

  final measurable = kNarrativeKinds.entries
      .where((e) => !e.value.textOnly && e.value.unit != 'money')
      .toList();

  test('her sayısal kNarrativeKinds girişi measurement olarak geçerli', () {
    expect(measurable, isNotEmpty);
    for (final entry in measurable) {
      final s = entry.value;
      // Sınırlar: alt (açıksa biraz üstü) ve üst.
      final lo = s.minExclusive ? (s.min! + 1) : (s.min ?? 0);
      final hi = s.max ?? lo + 1;
      for (final value in [lo, hi]) {
        expect(
          validator.validate(
            env({'metric': entry.key, 'unit': s.unit, 'value': value}),
          ),
          isEmpty,
          reason: '${entry.key}=$value',
        );
      }
    }
  });

  test('sınır dışı değer, yanlış birim ve tamsayı ihlali reddedilir', () {
    for (final entry in measurable) {
      final s = entry.value;
      Map<String, Object?> p(num v) => {
        'metric': entry.key,
        'unit': s.unit,
        'value': v,
      };
      if (s.min != null) {
        final below = s.minExclusive ? s.min! : s.min! - 1;
        expect(
          validator.validate(env(p(below))),
          contains(RegistryViolation.invalidPayload),
          reason: '${entry.key} alt sınır',
        );
      }
      if (s.max != null) {
        expect(
          validator.validate(env(p(s.max! + 1))),
          contains(RegistryViolation.invalidPayload),
          reason: '${entry.key} üst sınır',
        );
      }
      if (s.integer) {
        expect(
          validator.validate(env(p((s.min ?? 0) + 1.5))),
          contains(RegistryViolation.invalidPayload),
          reason: '${entry.key} tamsayı',
        );
      }
      expect(
        validator.validate(
          env({'metric': entry.key, 'unit': 'bogus', 'value': s.min ?? 0}),
        ),
        contains(RegistryViolation.invalidPayload),
        reason: '${entry.key} birim',
      );
    }
  });

  test('bilinmeyen, para ve salt-metin metric reddedilir', () {
    final bad = [
      'no_such_metric',
      ...kNarrativeKinds.entries
          .where((e) => e.value.textOnly || e.value.unit == 'money')
          .map((e) => e.key),
    ];
    for (final m in bad) {
      expect(
        validator.validate(env({'metric': m, 'unit': 'count', 'value': 1})),
        contains(RegistryViolation.invalidPayload),
        reason: m,
      );
    }
  });
}
