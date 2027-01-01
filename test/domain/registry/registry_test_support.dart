import 'dart:math';

import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Sabit "şimdi" (2027-01-15 08:00 UTC civarı).
const int kTestNowMs = 1800000000000;
const int kSeed = 20261213;

const List<int> kOffsets = [-720, -300, 0, 180, 330, 545, 840];

String randomUuid(Random r) {
  String hex(int n) =>
      List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join();
  return '${hex(8)}-${hex(4)}-${hex(4)}-${hex(4)}-${hex(12)}';
}

Map<String, Object?> randomPayload(Random r, String kind) {
  switch (kind) {
    case kKindCaptureInput:
      return {'rawText': 'metin ${r.nextInt(999)}', 'channel': 'text'};
    case kKindEvent:
      return {
        'title': 'olay ${r.nextInt(999)}',
        if (r.nextBool()) 'durationMs': r.nextInt(3600000),
      };
    case kKindMeasurement:
      if (r.nextInt(4) == 0) {
        return {'metric': 'mood_score', 'unit': 'score5', 'absent': true};
      }
      return r.nextBool()
          ? {'metric': 'steps', 'unit': 'count', 'value': r.nextInt(20000)}
          : {
              'metric': 'water_ml',
              'unit': 'ml',
              'value': r.nextDouble() * 9000,
            };
    case kKindMovement:
      return {
        'amountMinor': 1 + r.nextInt(100000000),
        'currency': ['TRY', 'USD', 'EUR'][r.nextInt(3)],
        'direction': r.nextBool() ? 'in' : 'out',
      };
    case kKindAsset:
      return r.nextBool()
          ? {'name': 'varlık', 'assetType': 'cash'}
          : {
              'name': 'varlık',
              'assetType': 'cash',
              'amountMinor': r.nextInt(1000000) - 500,
              'currency': 'TRY',
            };
    case kKindMemory:
      return {
        'text': 'anı',
        if (r.nextBool()) 'relatedIds': [randomUuid(r)],
      };
    case kKindIntent:
      return {'title': 'hedef', 'status': 'active'};
    case kKindSetting:
      return {
        'key': 'ayar',
        'value': [true, 3, 'x'][r.nextInt(3)],
      };
    default:
      return {
        'statement': 'önerme',
        'confidence': r.nextDouble(),
        'basisIds': [randomUuid(r)],
      };
  }
}

RegistryEnvelope randomValidEnvelope(Random r) {
  final kinds = kKindRegistry.keys.toList();
  final kind = kinds[r.nextInt(kinds.length)];
  final offset = kOffsets[r.nextInt(kOffsets.length)];
  final occurredAt = 1500000000000 + r.nextInt(250000000) * 1000;
  final recordedAt = occurredAt + r.nextInt(100000);
  return RegistryEnvelope(
    id: randomUuid(r),
    ownerRef: r.nextBool() ? kGuestOwnerRef : 'user-${r.nextInt(50)}',
    kind: kind,
    kindVersion: 1,
    occurredAt: occurredAt,
    recordedAt: recordedAt,
    localDay: LocalDay.fromUtc(occurredAt, offset).toString(),
    utcOffsetMinutes: offset,
    source: RegistrySource.values[r.nextInt(RegistrySource.values.length)],
    revision: 1 + r.nextInt(20),
    deletedAt: r.nextInt(5) == 0 ? recordedAt + 1 : null,
    visible: r.nextBool(),
    group: r.nextBool()
        ? kVisibleGroups.elementAt(r.nextInt(kVisibleGroups.length))
        : null,
    payload: randomPayload(r, kind),
  );
}
