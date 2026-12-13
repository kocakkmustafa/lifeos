import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/narrative/narrative_item.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

import 'registry_test_support.dart';

/// (6, yalnız measurement) `kNarrativeKinds` içindeki sayısal ölçüm türleri
/// (para ve salt-metin hariç) `measurement` türüyle ifade edilebilir. Para
/// türleri `movement`, salt-metin türleri `memory` işidir (sonraki dilim).
void main() {
  test('kNarrativeKinds ölçüm girişleri measurement zarfına eşlenir', () {
    final measurable = kNarrativeKinds.entries
        .where((e) => !e.value.textOnly && e.value.unit != 'money')
        .toList();
    expect(measurable, isNotEmpty);
    final validator = RegistryValidator(nowMs: () => kTestNowMs);
    final t = kTestNowMs - 100000;

    for (final entry in measurable) {
      final spec = entry.value;
      expect(spec.unit, isNotNull, reason: entry.key);
      final env = RegistryEnvelope(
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
        payload: {
          'metric': entry.key,
          'unit': spec.unit,
          'value': spec.max ?? spec.min ?? 1,
        },
      );
      expect(validator.validate(env), isEmpty, reason: entry.key);
    }
  });
}
