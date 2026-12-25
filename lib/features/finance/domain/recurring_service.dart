import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/services/recurrence_engine.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

/// v2 L4.1 — tekrarlayan akış onay servisi.
///
/// Kural (araştırma 04 + dürüstlük ilkesi): SESSİZ otomatik kayıt YOK.
/// Vadesi gelen satır kullanıcıya gösterilir; **Onayla** → gerçek kayıt
/// (tek-yazar köprüden: Hive+Drift) + vade ileri sarılır; **Atla** →
/// yalnız vade ileri sarılır (kayıt yazılmaz). Vade ilerletme
/// [RecurrenceEngine]'in tek-doğruluk takvim kurallarıyla yapılır
/// (ay-sonu clamp dahil).
typedef RecordEntry =
    Future<void> Function({
      required String type,
      required double amount,
      String? category,
      String? note,
      DateTime? date,
    });
typedef AdvanceDue = Future<void> Function(String id, String nextChargeDate);

class RecurringService {
  const RecurringService(
    this._record,
    this._advance, [
    this._engine = const RecurrenceEngine(),
  ]);

  final RecordEntry _record;
  final AdvanceDue _advance;
  final RecurrenceEngine _engine;

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime _nextFrom(SubscriptionView s, DateTime now) {
    final due = s.nextChargeDate == null
        ? now
        : (DateTime.tryParse(s.nextChargeDate!) ?? now);
    var next = _engine.computeNextDueDate(
      fromDate: due,
      frequency: s.period,
      dayOfMonth: due.day,
    );
    // Çok gecikmiş vade: geçmişte kalan tekrarları tek tek onaya boğmadan
    // bir SONRAKİ gelecek tarihe sar (kaçan dönemler kullanıcıya
    // gösterilmiş ve tek karar verilmiştir — sessiz çoklu kayıt YOK).
    while (!next.isAfter(now)) {
      next = _engine.computeNextDueDate(
        fromDate: next,
        frequency: s.period,
        dayOfMonth: due.day,
      );
    }
    return next;
  }

  /// Onayla: vade tarihiyle gerçek kayıt + vadeyi ileri sar.
  Future<void> confirm(SubscriptionView s, {DateTime? now}) async {
    final n = now ?? DateTime.now();
    final due = s.nextChargeDate == null
        ? n
        : (DateTime.tryParse(s.nextChargeDate!) ?? n);
    await _record(
      type: s.txType,
      amount: s.amount,
      category: s.category,
      note: s.title,
      date: due,
    );
    await _advance(s.id, _iso(_nextFrom(s, n)));
  }

  /// Atla: kayıt YAZILMAZ, yalnız vade ileri sarılır.
  Future<void> skip(SubscriptionView s, {DateTime? now}) async {
    await _advance(s.id, _iso(_nextFrom(s, now ?? DateTime.now())));
  }
}

final recurringServiceProvider = Provider<RecurringService>((ref) {
  final entries = ref.watch(financeEntryServiceProvider);
  final repo = ref.watch(financePlanningRepoProvider);
  return RecurringService(
    ({required type, required amount, category, note, date}) => entries.record(
      type: type,
      amount: amount,
      category: category,
      note: note,
      date: date,
    ),
    repo.advanceSubscription,
  );
});
