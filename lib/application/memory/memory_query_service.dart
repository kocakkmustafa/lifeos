import 'package:flutter/foundation.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/memory/memory_engine.dart';
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';

/// Servis sonucunun türü.
enum MemoryResultKind {
  /// Soru anlaşıldı; [MemoryQueryResult.answer] dolu.
  answered,

  /// Soru anlaşılamadı: arayüz örnek sorular önerir. Soru metni saklanmaz.
  notUnderstood,

  /// Depo okunamadı: "yetersiz/okunamadı"; ham hata sızdırılmaz.
  unreadable,
}

class MemoryQueryResult {
  const MemoryQueryResult._(this.kind, this.answer);

  const MemoryQueryResult.answered(MemoryAnswer answer)
    : this._(MemoryResultKind.answered, answer);
  static const notUnderstood = MemoryQueryResult._(
    MemoryResultKind.notUnderstood,
    null,
  );
  static const unreadable = MemoryQueryResult._(
    MemoryResultKind.unreadable,
    null,
  );

  final MemoryResultKind kind;
  final MemoryAnswer? answer;
}

/// LIFE-P0-05 — "Kayıtlarımdan sor": sahibin ONAYLI adaylarını okur, soruyu
/// ayrıştırır, motoru çalıştırır. Ağ/AI yok; sağlık izni okunmaz. Soru metni
/// hiçbir yere yazılmaz (kayda dönüşmez).
class MemoryQueryService {
  MemoryQueryService(this._store);

  final CaptureCandidateStore _store;

  Future<MemoryQueryResult> ask({
    required String question,
    required String ownerRef,
    required DateTime now,
  }) async {
    final query = MemoryQuestionParser.parse(question, now);
    if (query == null) return MemoryQueryResult.notUnderstood;
    final List<CaptureCandidate> confirmed;
    try {
      confirmed = await _store.confirmedFor(ownerRef);
    } on Object catch (e) {
      if (kDebugMode) debugPrint('MemoryQueryService.confirmedFor: $e');
      return MemoryQueryResult.unreadable;
    }
    return MemoryQueryResult.answered(
      MemoryEngine.answer(query, confirmed, now),
    );
  }
}
