// LIFE-P0-04 inceleme bulgusu: hesap değişince eski sahibin kartı yeni sahibin
// altında görünmemeli (sağlayıcı sahip dönemini izler).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';

import '../../support/in_memory_capture_candidate_store.dart';

CaptureCandidate _bill(String raw, String ref) {
  final n = DateTime.now();
  return CaptureCandidate(
    kind: CandidateKind.bill,
    raw: raw,
    date: DateTime(n.year, n.month, n.day + 1),
    status: CandidateStatus.confirmed,
    provenance: SourceProvenance(
      source: CaptureSource.userManual,
      sourceRef: ref,
      createdAt: n,
      confidence: 1,
      userConfirmed: true,
      confirmedAt: n,
    ),
  );
}

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));

  test(
    'hesap A -> B: A\'nın kartı B\'de görünmez, A\'ya dönünce geri gelir',
    () async {
      final store = InMemoryCaptureCandidateStore();
      ScopeService.setCurrentUserId('priority-user-a');
      expect(
        (await store.write(
          _bill('A faturası', 'a1'),
          ownerRef: currentCaptureOwnerRef(),
        )).written,
        isTrue,
      );

      final container = ProviderContainer(
        overrides: [captureCandidateStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      // Sağlayıcıyı canlı tut (ekran izliyor gibi).
      final sub = container.listen(todayPriorityCardsProvider, (_, _) {});
      addTearDown(sub.close);

      var cards = await container.read(todayPriorityCardsProvider.future);
      expect([for (final c in cards) c.candidate.raw], ['A faturası']);

      ScopeService.setCurrentUserId('priority-user-b');
      cards = await container.read(todayPriorityCardsProvider.future);
      expect(cards, isEmpty);

      ScopeService.setCurrentUserId('priority-user-a');
      cards = await container.read(todayPriorityCardsProvider.future);
      expect([for (final c in cards) c.candidate.raw], ['A faturası']);
    },
  );
}
