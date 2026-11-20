// LIFE-UI-11 — sohbetle yazılan ölçüm/finans/tahlil kaydı için TEK silme API'si.
//
// Yazma yolu (CaptureCommitService) kayıt kimliği döndürmediği için kayıt,
// yazılırken bilinen DEĞERLERLE ([CaptureRecordSpec]) bulunur: aynı gün, aynı
// tür, aynı değer ve `quick_capture` kaynağı. Bu eşdeğer kayıtlar birbirinin
// yerine geçer (hangisinin silineceği içerik olarak ayırt edilemez).
//
// "Tümünü sil" (DEL-02): kayıt ve türev/aday izleri birlikte silinir:
//   su/uyku    → Today-Hive girişi + beyin gün hücresi (düşülür/silinir) + aday
//   harcama    → Hive girişi + Drift işlemi + AD-06 günlüğü + beyin harcama
//                katkısı + aday
//   gelir      → Hive girişi + Drift işlemi + aday
//   ruh hâli   → beyin ruh hâli hücresi + aday
//   tahlil     → tahlil kutusu satırı
// Önce TÜM engeller denetlenir; engel varsa hiçbir depoya dokunulmaz.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

enum EraseKind { water, sleep, expense, income, mood, lab }

/// Silinecek kaydın yazılırken bilinen değerleri.
class CaptureRecordSpec {
  const CaptureRecordSpec({
    required this.kind,
    required this.day,
    this.amount,
    this.raw = '',
    this.candidateId,
    this.ownerRef = '',
    this.labId,
  });

  final EraseKind kind;

  /// Yerel gün (saat bileşeni yok sayılır).
  final DateTime day;

  /// su: ml · uyku: saat · harcama/gelir: tutar · ruh hâli: 1–5.
  final double? amount;

  /// Harcama/gelir notu (yazılırken `raw`).
  final String raw;

  /// Kalıcı aday deposu satırı; yoksa aday izi aranmaz.
  final String? candidateId;
  final String ownerRef;

  /// Tahlil kutusu satır kimliği.
  final String? labId;
}

enum CaptureEraseOutcome {
  /// Kayıt ve tüm izleri silindi.
  erased,

  /// Kayıt artık yok (başka yerden silinmiş/değişmiş): hiçbir şeye dokunulmadı.
  notFound,

  /// Silmek kullanıcının başka verisini de götürürdü: hiçbir şeye dokunulmadı.
  blocked,
}

/// Silmenin dokunduğu depolar. Üretimde Riverpod'a bağlanır; testte bellekte.
abstract interface class CaptureEraseStores {
  Future<List<DailyEntry>> healthEntries(DateTime day);
  Future<void> deleteHealthEntry(String id, DateTime day);

  Future<List<DailyFinanceEntry>> financeEntries(DateTime day);

  /// Hive girişi + Drift işlemi + AD-06 günlük satırı birlikte.
  Future<void> deleteFinanceEntry(String id, DateTime day);

  /// Harcama beyin hücresi kimliği (sahip nitelikli).
  String spendingCellId(DateTime day);
  Future<Cell?> brainCell(String id);
  Future<void> putBrainCell(Cell cell);
  Future<void> removeBrainCell(String id);

  Future<void> removeCandidate(String id, String ownerRef);

  Future<bool> bloodworkExists(String id);
  Future<void> deleteBloodworkEntry(String id);
}

class CaptureRecordEraser {
  const CaptureRecordEraser(this._s);
  final CaptureEraseStores _s;

  static DateTime _d(DateTime x) => DateTime(x.year, x.month, x.day);
  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static bool _eq(double a, double b) => (a - b).abs() < 1e-6;

  Future<DailyEntry?> _health(
    CaptureRecordSpec spec,
    String tracker,
    double value,
  ) async {
    for (final e in await _s.healthEntries(_d(spec.day))) {
      if (e.trackerType == tracker &&
          e.source == 'quick_capture' &&
          _eq(e.value, value)) {
        return e;
      }
    }
    return null;
  }

  Future<DailyFinanceEntry?> _finance(
    CaptureRecordSpec spec,
    String type,
  ) async {
    final a = spec.amount;
    if (a == null) return null;
    for (final e in await _s.financeEntries(_d(spec.day))) {
      // Farklı not = başka kayıt: eşleşmez.
      if (e.type == type && _eq(e.amount, a) && (e.note ?? '') == spec.raw) {
        return e;
      }
    }
    return null;
  }

  /// Silme sonrası hâlâ iz taşıyan depolar (boşsa hiç iz kalmadı). Silmeden önce
  /// de çağrılır: kartta ve doğrulamada aynı bakış.
  Future<List<String>> traces(CaptureRecordSpec spec) async {
    final out = <String>[];
    final day = _d(spec.day);
    final a = spec.amount ?? 0;
    switch (spec.kind) {
      case EraseKind.water:
        if (await _health(spec, TrackerTypes.hydrationMl, a) != null) {
          out.add('hive');
        }
        if (await _s.brainCell('water:${_key(day)}') != null) out.add('brain');
      case EraseKind.sleep:
        if (await _health(spec, TrackerTypes.sleepTstMin, a * 60) != null) {
          out.add('hive');
        }
        final c = await _s.brainCell('sleep:${_key(day)}');
        if (c != null && _eq(_val(c), a)) out.add('brain');
      case EraseKind.expense:
      case EraseKind.income:
        final f = await _finance(
          spec,
          spec.kind == EraseKind.expense ? 'expense' : 'income',
        );
        if (f != null) out.add('finance');
        if (spec.kind == EraseKind.expense) {
          final c = await _s.brainCell(_s.spendingCellId(day));
          final contrib = c?.data['contributions'];
          if (f != null && contrib is Map && contrib.containsKey(f.id)) {
            out.add('brain');
          }
        }
      case EraseKind.mood:
        final c = await _s.brainCell('mood:${_key(day)}');
        if (c != null && _eq(_val(c), a)) out.add('brain');
      case EraseKind.lab:
        final id = spec.labId;
        if (id != null && await _s.bloodworkExists(id)) out.add('bloodwork');
    }
    return out;
  }

  static double _val(Cell c) => (c.data['value'] as num?)?.toDouble() ?? 0;

  Future<CaptureEraseOutcome> erase(CaptureRecordSpec spec) async {
    final day = _d(spec.day);
    final a = spec.amount ?? 0;
    switch (spec.kind) {
      case EraseKind.water:
        final e = await _health(spec, TrackerTypes.hydrationMl, a);
        if (e == null) return CaptureEraseOutcome.notFound;
        await _subtractAdditive('water:${_key(day)}', a);
        await _s.deleteHealthEntry(e.id, day);
      case EraseKind.sleep:
        final e = await _health(spec, TrackerTypes.sleepTstMin, a * 60);
        if (e == null) return CaptureEraseOutcome.notFound;
        final c = await _s.brainCell('sleep:${_key(day)}');
        // Gün değeri sonradan başka beyanla değiştiyse bizim izimiz değildir.
        if (c != null && _eq(_val(c), a)) {
          await _s.removeBrainCell(c.id);
        }
        await _s.deleteHealthEntry(e.id, day);
      case EraseKind.expense:
        final f = await _finance(spec, 'expense');
        if (f == null) return CaptureEraseOutcome.notFound;
        await _removeSpending(day, f);
        await _s.deleteFinanceEntry(f.id, day);
      case EraseKind.income:
        final f = await _finance(spec, 'income');
        if (f == null) return CaptureEraseOutcome.notFound;
        await _s.deleteFinanceEntry(f.id, day);
      case EraseKind.mood:
        final c = await _s.brainCell('mood:${_key(day)}');
        if (c == null || !_eq(_val(c), a)) {
          return CaptureEraseOutcome.notFound;
        }
        final d = c.data;
        bool filled(Object? v) =>
            v is String ? v.trim().isNotEmpty : v is List && v.isNotEmpty;
        // Aynı gün hücresinde kullanıcının notu/şükrü/faktörü varsa onu da
        // götürürdük: dokunma.
        if (filled(d['note']) ||
            filled(d['gratitude']) ||
            filled(d['factors'])) {
          return CaptureEraseOutcome.blocked;
        }
        await _s.removeBrainCell(c.id);
      case EraseKind.lab:
        final id = spec.labId;
        if (id == null || !await _s.bloodworkExists(id)) {
          return CaptureEraseOutcome.notFound;
        }
        await _s.deleteBloodworkEntry(id);
    }
    final cid = spec.candidateId;
    if (cid != null) await _s.removeCandidate(cid, spec.ownerRef);
    return CaptureEraseOutcome.erased;
  }

  /// Toplanan gün hücresinden [amount] düşer; kalan 0 ise hücre silinir.
  Future<void> _subtractAdditive(String id, double amount) async {
    final c = await _s.brainCell(id);
    if (c == null) return;
    final left = _val(c) - amount;
    if (left <= 1e-6) {
      await _s.removeBrainCell(id);
    } else {
      await _s.putBrainCell(c.copyWith(data: {...c.data, 'value': left}));
    }
  }

  /// AD-06: katkı defteri varsa o girdinin katkısı düşülür, yoksa tutar.
  Future<void> _removeSpending(DateTime day, DailyFinanceEntry f) async {
    final id = _s.spendingCellId(day);
    final c = await _s.brainCell(id);
    if (c == null) return;
    final raw = c.data['contributions'];
    if (raw is! Map) {
      await _subtractAdditive(id, f.amount);
      return;
    }
    if (!raw.containsKey(f.id)) return;
    final contrib = <String, double>{
      for (final e in raw.entries)
        if ('${e.key}' != f.id) '${e.key}': (e.value as num).toDouble(),
    };
    final base = (c.data['base'] as num?)?.toDouble() ?? 0;
    final total = base + contrib.values.fold<double>(0, (s, v) => s + v);
    if (contrib.isEmpty && base <= 1e-6) {
      await _s.removeBrainCell(id);
    } else {
      await _s.putBrainCell(
        c.copyWith(data: {...c.data, 'value': total, 'contributions': contrib}),
      );
    }
  }
}

/// [CaptureCandidate] türünden silme türü; silinemeyen türler null.
EraseKind? eraseKindOf(CandidateKind k) => switch (k) {
  CandidateKind.water => EraseKind.water,
  CandidateKind.sleep => EraseKind.sleep,
  CandidateKind.expense => EraseKind.expense,
  CandidateKind.income => EraseKind.income,
  CandidateKind.mood => EraseKind.mood,
  _ => null,
};
