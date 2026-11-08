import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/today/priority/today_priority_ranker.dart';

/// LIFE-P0-05 — onaylı kayıtlardan yapısal sorgu. Saf Dart, deterministik;
/// LLM/ağ yok. Maddeler yalnız KAYITTAN gelir: motor hiçbir tarih/tutar
/// türetmez, yuvarlamaz, tahmin etmez (sayım = madde sayısı).
///
/// Sahip süzmesi burada DEĞİL servis/depoda yapılır; motor verilen listeyi
/// okur ve savunma olarak onaysız/reddedilmiş adayları dışlar.
class MemoryEngine {
  const MemoryEngine._();

  static MemoryAnswer answer(
    MemoryQuery query,
    List<CaptureCandidate> confirmed,
    DateTime now,
  ) {
    final kind = query.topic.kind;
    if (kind == null) {
      return MemoryAnswer(
        query: query,
        status: MemoryAnswerStatus.unsupported,
        limits: const [MemoryLimit.onlyConfirmed],
      );
    }
    // Fatura cevabında ödeme-durumu sınırı İLK sırada (arayüz başlığın hemen
    // altında gösterir).
    final limits = <MemoryLimit>[
      if (kind == CandidateKind.bill) MemoryLimit.billNoPaymentStatus,
      MemoryLimit.onlyConfirmed,
      if (kind == CandidateKind.warranty) MemoryLimit.warrantyDateIsEnd,
    ];

    final ofTopic = [
      for (final c in confirmed)
        if (c.kind == kind && _isConfirmed(c)) c,
    ];
    if (ofTopic.isEmpty) {
      return MemoryAnswer(
        query: query,
        status: MemoryAnswerStatus.noRecords,
        limits: limits,
      );
    }

    final range = _range(query.period, now);
    final items = <MemoryItem>[];
    for (final c in ofTopic) {
      if (range != null) {
        final d = c.date;
        if (d == null) continue;
        final n = _dayNumber(d);
        if (n < range.$1 || n > range.$2) continue;
      }
      items.add(_itemOf(c));
    }
    items.sort(_compare);

    return MemoryAnswer(
      query: query,
      status: items.isEmpty
          ? MemoryAnswerStatus.none
          : MemoryAnswerStatus.found,
      items: List.unmodifiable(items),
      limits: limits,
    );
  }

  static bool _isConfirmed(CaptureCandidate c) =>
      c.status == CandidateStatus.confirmed &&
      c.provenance.userConfirmed &&
      c.provenance.confirmedAt != null;

  static MemoryItem _itemOf(CaptureCandidate c) => MemoryItem(
    sourceId: TodayPriorityRanker.sourceIdOf(c),
    kind: c.kind,
    raw: c.raw,
    date: c.date,
    amount: c.amount,
    unit: c.unit,
    source: c.provenance.source,
    confirmedAt: c.provenance.confirmedAt!,
  );

  /// Tarih (erken önce, tarihsiz sonda), sonra kaynak kimliği, sonra ham metin.
  static int _compare(MemoryItem a, MemoryItem b) {
    final ad = a.date, bd = b.date;
    if (ad != null && bd != null) {
      final byDay = _dayNumber(ad).compareTo(_dayNumber(bd));
      if (byDay != 0) return byDay;
    } else if (ad != null) {
      return -1;
    } else if (bd != null) {
      return 1;
    }
    final byId = a.sourceId.compareTo(b.sourceId);
    return byId != 0 ? byId : a.raw.compareTo(b.raw);
  }

  /// Dönemin [başlangıç, bitiş] gün numaraları (dahil); `all` için null.
  /// Gün numarası UTC gece yarısı / 1 gün: saat dilimi/DST etkisizdir.
  static (int, int)? _range(MemoryPeriod p, DateTime now) {
    final local = now.isUtc ? now.toLocal() : now;
    final today = _dayNumber(local);
    final first = _dayNumber(DateTime.utc(local.year, local.month, 1));
    final nextFirst = _dayNumber(DateTime.utc(local.year, local.month + 1, 1));
    final prevFirst = _dayNumber(DateTime.utc(local.year, local.month - 1, 1));
    final weekday = DateTime.utc(local.year, local.month, local.day).weekday;
    final monday = today - (weekday - 1);
    return switch (p.kind) {
      MemoryPeriodKind.all => null,
      MemoryPeriodKind.today => (today, today),
      MemoryPeriodKind.tomorrow => (today + 1, today + 1),
      MemoryPeriodKind.thisWeek => (monday, monday + 6),
      MemoryPeriodKind.lastWeek => (monday - 7, monday - 1),
      MemoryPeriodKind.thisMonth => (first, nextFirst - 1),
      MemoryPeriodKind.lastMonth => (prevFirst, first - 1),
      MemoryPeriodKind.upcoming => (today, today + MemoryPeriod.upcomingDays),
      MemoryPeriodKind.nextDays => (today, today + p.days - 1),
      MemoryPeriodKind.lastDays => (today - p.days + 1, today),
    };
  }

  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}
