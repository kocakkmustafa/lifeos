import 'package:flutter/foundation.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/today/priority/today_priority_card.dart';
import 'package:lifeos/domain/today/priority/today_priority_ranker.dart';

/// LIFE-P0-04 — Bugün öncelik kartlarını sahibin ONAYLI adaylarından kurar.
///
/// Tek veri kaynağı [CaptureCandidateStore.confirmedFor] (sahip kapsamlı).
/// Sağlık verisi/izni okunmaz: sağlık izni reddedilse ya da okunamasa da
/// kartlar çalışır. Depo hata verirse hata yutulur ve liste boş döner; Bugün
/// ekranı çökmez, sahte öneri üretilmez.
class TodayPriorityService {
  TodayPriorityService(this._store);

  final CaptureCandidateStore _store;

  /// [focusKinds]: kullanıcının seçtiği hedeften türeyen odak türleri.
  /// Henüz böyle bir kullanıcı ayarı yoktur; verilmezse hedef artısı 0'dır.
  Future<List<TodayPriorityCard>> cardsFor({
    required String ownerRef,
    required DateTime now,
    Set<CandidateKind> focusKinds = const {},
  }) async {
    final List<CaptureCandidate> confirmed;
    try {
      confirmed = await _store.confirmedFor(ownerRef);
    } on Object catch (e) {
      if (kDebugMode) debugPrint('TodayPriorityService.confirmedFor: $e');
      return const [];
    }
    return TodayPriorityRanker.rank(
      confirmed,
      now: now,
      focusKinds: focusKinds,
    );
  }
}
