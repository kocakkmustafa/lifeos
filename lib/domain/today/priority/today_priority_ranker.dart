import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_priority_card.dart';

/// LIFE-P0-04 — Bugün öncelik sırası. Saf Dart, deterministik: aynı girdi
/// (adaylar + `now` + odak türleri) her zaman aynı sırayı verir. Rastgelelik,
/// saat okuma ve ağ yok; `now` dışarıdan verilir.
///
/// Puan = aciliyet + tür ağırlığı + hedef artısı + güncellik (hepsi tam sayı).
///  - Aciliyet: gecikmiş `100 + min(gecikme günü, 7)`; bugün `100`;
///    ileride `100 - 6*gün` (fatura/randevu); garanti `100 - 3*gün`.
///  - Tür ağırlığı: fatura 30, randevu 25, garanti 10.
///  - Hedef artısı: kullanıcının seçtiği odak türüyse +15 (odak yoksa 0).
///  - Güncellik: son 48 saatte onaylandıysa +5, son 7 günde +2 (en çok +5).
/// Eşit puanda: tarih (erken önce), sonra kaynak kimliği (alfabetik).
class TodayPriorityRanker {
  const TodayPriorityRanker._();

  /// Ekranda gösterilecek en çok kart.
  static const int maxCards = 5;

  /// Fatura/randevu penceresi (takvim günü): 7 gün gecikmiş … 14 gün sonra.
  static const int overdueWindowDays = 7;
  static const int upcomingWindowDays = 14;

  /// Garanti penceresi: bitişine 30 gün kala görünür; bitmiş garanti kart
  /// üretmez (kullanıcıya yapılacak bir şey kalmadı).
  static const int warrantyWindowDays = 30;

  static const int kindWeightBill = 30;
  static const int kindWeightAppointment = 25;
  static const int kindWeightWarranty = 10;
  static const int focusBoost = 15;

  static const Duration freshWithin = Duration(hours: 48);
  static const Duration recentWithin = Duration(days: 7);
  static const int freshBonus = 5;
  static const int recentBonus = 2;

  /// Kart üretebilen türler (diğer onaylı adaylar Bugün önceliğine girmez).
  static bool isEligibleKind(CandidateKind k) =>
      k == CandidateKind.bill ||
      k == CandidateKind.appointment ||
      k == CandidateKind.warranty;

  /// Yalnız ONAYLI (durum + kullanıcı onayı + onay anı) fatura/randevu/garanti
  /// adaylarından, penceredekiler için kart üretir; puana göre sıralar ve
  /// [limit] ile keser. Girdi boşsa ya da uygun aday yoksa liste boştur.
  static List<TodayPriorityCard> rank(
    Iterable<CaptureCandidate> candidates, {
    required DateTime now,
    Set<CandidateKind> focusKinds = const {},
    int limit = maxCards,
  }) {
    final today = _dayNumber(now.isUtc ? now.toLocal() : now);
    final cards = <TodayPriorityCard>[];
    for (final c in candidates) {
      final card = _cardFor(c, now: now, today: today, focus: focusKinds);
      if (card != null) cards.add(card);
    }
    cards.sort(_compare);
    return List.unmodifiable(cards.take(limit < 0 ? 0 : limit));
  }

  static int _compare(TodayPriorityCard a, TodayPriorityCard b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byDay = a.dayOffset.compareTo(b.dayOffset);
    if (byDay != 0) return byDay;
    return a.sourceId.compareTo(b.sourceId);
  }

  static TodayPriorityCard? _cardFor(
    CaptureCandidate c, {
    required DateTime now,
    required int today,
    required Set<CandidateKind> focus,
  }) {
    if (!isEligibleKind(c.kind)) return null;
    if (c.status != CandidateStatus.confirmed ||
        !c.provenance.userConfirmed ||
        c.provenance.confirmedAt == null) {
      return null;
    }
    final key = c.dateKey;
    if (key == null) return null;
    final offset = _dayNumber(_parseKey(key)) - today;

    final isWarranty = c.kind == CandidateKind.warranty;
    final int urgency;
    if (isWarranty) {
      if (offset < 0 || offset > warrantyWindowDays) return null;
      urgency = 100 - 3 * offset;
    } else {
      if (offset < -overdueWindowDays || offset > upcomingWindowDays) {
        return null;
      }
      // Geçmiş randevuda kullanıcıya yapılacak bir şey kalmaz ("gecikme"
      // yalnız fatura için anlamlıdır); kart üretme.
      if (c.kind == CandidateKind.appointment && offset < 0) return null;
      urgency = offset < 0
          ? 100 + (-offset).clamp(0, overdueWindowDays)
          : 100 - 6 * offset;
    }

    final score =
        urgency +
        _kindWeight(c.kind) +
        (focus.contains(c.kind) ? focusBoost : 0) +
        _freshness(c.provenance.confirmedAt!, now);

    return TodayPriorityCard(
      sourceId: sourceIdOf(c),
      kind: c.kind,
      reason: _reasonFor(c.kind, offset),
      score: score,
      dayOffset: offset,
      candidate: c,
    );
  }

  static int _kindWeight(CandidateKind k) => switch (k) {
    CandidateKind.bill => kindWeightBill,
    CandidateKind.appointment => kindWeightAppointment,
    CandidateKind.warranty => kindWeightWarranty,
    _ => 0,
  };

  static int _freshness(DateTime confirmedAt, DateTime now) {
    final age = now.difference(confirmedAt);
    if (age.isNegative || age <= freshWithin) return freshBonus;
    if (age <= recentWithin) return recentBonus;
    return 0;
  }

  static TodayPriorityReason _reasonFor(CandidateKind kind, int offset) {
    if (kind == CandidateKind.warranty) {
      return switch (offset) {
        0 => const TodayPriorityReason(
          TodayPriorityReasonCode.warrantyEndsToday,
        ),
        1 => const TodayPriorityReason(
          TodayPriorityReasonCode.warrantyEndsTomorrow,
          days: 1,
        ),
        _ => TodayPriorityReason(
          TodayPriorityReasonCode.warrantyEndsInDays,
          days: offset,
        ),
      };
    }
    if (offset < 0) {
      return TodayPriorityReason(
        TodayPriorityReasonCode.overdue,
        days: -offset,
      );
    }
    return switch (offset) {
      0 => const TodayPriorityReason(TodayPriorityReasonCode.dueToday),
      1 => const TodayPriorityReason(
        TodayPriorityReasonCode.dueTomorrow,
        days: 1,
      ),
      _ => TodayPriorityReason(TodayPriorityReasonCode.dueInDays, days: offset),
    };
  }

  /// Kaynak kaydın kararlı kimliği. Depo satır kimliğini listeyle birlikte
  /// vermediği için kaynak + başvuru (yoksa oluşturma anı) + içerik parmak
  /// iziyle kurulur; aynı aday her zaman aynı kimliği alır.
  static String sourceIdOf(CaptureCandidate c) {
    final p = c.provenance;
    final ref =
        p.effectiveRef ?? '${p.createdAt.toUtc().microsecondsSinceEpoch}';
    return '${p.source.wireName}|$ref|${c.fingerprint}';
  }

  static DateTime _parseKey(String ymd) {
    final p = ymd.split('-');
    return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  /// Saat dilimi/DST etkisiz gün numarası (UTC gece yarısı / 1 gün).
  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}
