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
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart'
    show captureWaterSources;

enum EraseKind {
  water,
  sleep,
  expense,
  income,
  mood,
  lab,

  /// Another entry of the day (steps, stress, …), only by its id: it has no
  /// day cell and no money.
  entry,
}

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
    this.entryId,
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

  /// L2-093: the id of the entry itself, when the caller knows it (a found
  /// record). Then exactly this entry is erased, whatever its source, and
  /// never another one of the same value.
  final String? entryId;
}

enum CaptureEraseOutcome {
  /// Kayıt ve tüm izleri silindi.
  erased,

  /// Kayıt artık yok (başka yerden silinmiş/değişmiş): hiçbir şeye dokunulmadı.
  notFound,

  /// Silmek kullanıcının başka verisini de götürürdü: hiçbir şeye dokunulmadı.
  /// Kayıt kilidi beklenirken hesap değişirse de bu döner.
  blocked,

  /// İlk yazmadan SONRA hesap değişti: kalan adımlar yazılmadı (yeni hesabın
  /// verisine dokunulmadı). Eski hesapta kalan adımların kalıcı niyeti durur
  /// ([CaptureEraseIntents]); açılışta ya da hesaba dönüşte tamamlanır
  /// ([CaptureRecordEraser.recover]).
  interrupted,
}

/// [CaptureRecordEraser.recover] sonucu (içeriksiz).
final class CaptureEraseRecoveryReport {
  const CaptureEraseRecoveryReport({this.completed = 0, this.left = const []});
  final int completed;

  /// Tamamlanamayan her niyetin hata türü adı; niyetler yerinde durur.
  final List<String> left;
}

/// Niyet güvenle tamamlanamıyor: tahmin yürütülmez, niyet yerinde kalır.
class _CannotComplete implements Exception {
  const _CannotComplete();
}

/// Erase başında yakalanan nesil, ilk yazmadan sonra değişti.
class _Interrupted implements Exception {
  const _Interrupted();
}

/// İlk yazmadan ÖNCE nesil değişti: hiçbir şeye dokunulmadı (blocked).
class _BlockedByScope implements Exception {
  const _BlockedByScope();
}

/// Kapsamı çağrı anında çözen depo yazmalarını, erase başında yakalanan nesille
/// karşılaştırır. Denetim ile depo çağrısı aynı eşzamanlı adımdadır (arada
/// await yok). Okumalar denetlenmez.
class _GuardedStores implements CaptureEraseStores {
  _GuardedStores(this._s)
    : gen = ScopeService.generation,
      scope = ScopeService.currentScope();
  final CaptureEraseStores _s;
  final int gen;
  final String scope;

  /// En az bir yazma denendi (ilk yazmadan sonra uyuşmazlık = interrupted).
  bool wrote = false;

  /// Kalıcı niyet yazıldı ya da eskisi sürdürülüyor: silme artık başlamıştır,
  /// hata olsa da sonraki açılış kaldığı yerden devam eder.
  bool started = false;

  bool get changed => ScopeService.generation != gen;

  /// Yazmadan hemen önce çağrılır.
  void check() {
    if (changed) {
      throw wrote ? const _Interrupted() : const _BlockedByScope();
    }
    wrote = true;
  }

  @override
  Future<List<DailyEntry>> healthEntries(DateTime day) => _s.healthEntries(day);
  @override
  Future<void> deleteHealthEntry(String id, DateTime day) async {
    check();
    await _s.deleteHealthEntry(id, day);
    if (changed) throw const _Interrupted();
  }

  @override
  Future<List<DailyFinanceEntry>> financeEntries(DateTime day) =>
      _s.financeEntries(day);
  @override
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  }) async {
    check();
    // Depo, kapsamı ayrı ayrı çözen her alt yazmadan hemen önce denetler.
    await _s.deleteFinanceEntry(id, day, beforeWrite: check);
    if (changed) throw const _Interrupted();
  }

  @override
  Future<bool> journalHas(String id) => _s.journalHas(id);
  @override
  Future<double?> financeAmount(String id) => _s.financeAmount(id);
  @override
  String spendingCellId(DateTime day) => _s.spendingCellId(day);
  @override
  Future<Cell?> brainCell(String id) => _s.brainCell(id);
  @override
  Future<void> putBrainCell(Cell cell) async {
    check();
    await _s.putBrainCell(cell);
    if (changed) throw const _Interrupted();
  }

  @override
  Future<void> removeBrainCell(String id) async {
    check();
    await _s.removeBrainCell(id);
    if (changed) throw const _Interrupted();
  }

  @override
  Future<void> removeBrainCellLocked(String id) async {
    check();
    await _s.removeBrainCellLocked(id);
    if (changed) throw const _Interrupted();
  }

  @override
  Future<void> removeCandidate(String id, String ownerRef) async {
    check();
    await _s.removeCandidate(id, ownerRef);
    if (changed) throw const _Interrupted();
  }

  @override
  Future<bool> bloodworkExists(String id) => _s.bloodworkExists(id);
  @override
  Future<void> deleteBloodworkEntry(String id) async {
    check();
    await _s.deleteBloodworkEntry(id);
    if (changed) throw const _Interrupted();
  }
}

/// Silmenin dokunduğu depolar. Üretimde Riverpod'a bağlanır; testte bellekte.
abstract interface class CaptureEraseStores {
  Future<List<DailyEntry>> healthEntries(DateTime day);
  Future<void> deleteHealthEntry(String id, DateTime day);

  Future<List<DailyFinanceEntry>> financeEntries(DateTime day);

  /// Hive girişi + Drift işlemi + AD-06 günlük satırı birlikte. Kapsamı ayrı
  /// ayrı çözen HER alt yazmadan hemen önce (arada await yok) [beforeWrite]
  /// çağrılır; fırlatırsa o ve sonraki alt yazmalar yapılmaz.
  Future<void> deleteFinanceEntry(
    String id,
    DateTime day, {
    void Function()? beforeWrite,
  });

  /// AD-06 günlük satırı var mı (yalnız sohbet/hızlı kayıt harcaması taşır;
  /// elle girilen harcama taşımaz).
  Future<bool> journalHas(String id);

  /// Bu hesabın [id] finans işleminin tutarı; yumuşak silinmiş satır da okunur
  /// (deftersiz hücrede yarım kalmış düşüm için). Bilinmiyorsa null.
  Future<double?> financeAmount(String id);

  /// Harcama beyin hücresi kimliği (sahip nitelikli).
  String spendingCellId(DateTime day);
  Future<Cell?> brainCell(String id);
  Future<void> putBrainCell(Cell cell);
  Future<void> removeBrainCell(String id);

  /// Aynı kimliğin kayıt kilidini ZATEN tutan çağıran için silme (no second
  /// hold of the lock; it is re-entrant for the holder's call chain).
  Future<void> removeBrainCellLocked(String id);

  Future<void> removeCandidate(String id, String ownerRef);

  Future<bool> bloodworkExists(String id);
  Future<void> deleteBloodworkEntry(String id);
}

enum _Sel { none, deleted, blocked }

/// Bir silmenin kalıcı niyetinin ömrü. Yalnız [begin] fırlatır; ilerleme ve
/// kaldırma hatası silmeyi düşürmez (niyet kalır, adımlar tekrarlanabilir).
class _Track {
  _Track(this._store, [this._key]);
  final CaptureEraseIntents? _store;
  String? _key;

  Future<void> begin(String scope, CaptureEraseIntent intent) async {
    if (_key != null) return;
    _key = await _store?.begin(scope, intent);
  }

  /// [scope]'ta silmesi bitmemiş ana kayıtlar.
  Future<Set<String>> held(String scope) async {
    final s = _store;
    if (s == null) return const {};
    return {
      for (final k in await s.pending(scope)) ?(await s.read(k))?.entryId,
    };
  }

  Future<void> step(int n) => _quiet((s, k) => s.advance(k, n));
  Future<void> done() => _quiet((s, k) => s.clear(k));

  Future<void> _quiet(
    Future<void> Function(CaptureEraseIntents store, String key) run,
  ) async {
    final s = _store;
    final k = _key;
    if (s == null || k == null) return;
    try {
      await run(s, k);
    } catch (_) {
      // Niyet kalır; sonraki deneme aynı adımları zararsızca yineler.
    }
  }
}

class CaptureRecordEraser {
  const CaptureRecordEraser(this._s, {this._intents});
  final CaptureEraseStores _s;

  /// Kalıcı niyet deposu (üretimde her zaman bağlı); null = niyet yazılmaz.
  final CaptureEraseIntents? _intents;

  /// Bu süreçte kalıcı niyetten TAMAMLANMIŞ silmeler (`<kapsam>::<aday>`).
  /// Kullanıcıya "olmadı" denip arkada biten silmenin kartına yeniden basılırsa
  /// eş değerli başka kayıt seçilmesin. Anahtar: depo örneği.
  static final _finished = Expando<Set<String>>();

  static DateTime _d(DateTime x) => DateTime(x.year, x.month, x.day);
  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static bool _eq(double a, double b) => (a - b).abs() < 1e-6;

  Future<DailyEntry?> _health(
    CaptureRecordSpec spec,
    String tracker,
    double value,
  ) async {
    final id = spec.entryId;
    for (final e in await _s.healthEntries(_d(spec.day))) {
      if (id != null) {
        if (e.id == id) return e;
        continue;
      }
      if (e.trackerType == tracker &&
          e.source == 'quick_capture' &&
          _eq(e.value, value)) {
        return e;
      }
    }
    return null;
  }

  /// Eşleşen finans girişi. Elle girilmiş aynı tutar/not kaydı seçilmez:
  /// harcamada AD-06 günlük satırı şartı; gelirde kategorisiz giriş önce gelir,
  /// yalnız kategorili eşleşmeler varsa tek olmaları gerekir (belirsizse
  /// [ambiguous]: dokunulmaz). [held]: başka bir işlemin yarım kalmış
  /// silmesindeki kayıtlar; eş değerli de olsalar o işlemindir.
  Future<({DailyFinanceEntry? entry, bool ambiguous})> _finance(
    CaptureRecordSpec spec,
    String type, [
    Set<String> held = const {},
  ]) async {
    if (spec.entryId case final String id) {
      return (
        entry: await _financeById(id, _d(spec.day), type),
        ambiguous: false,
      );
    }
    final a = spec.amount;
    if (a == null) return (entry: null, ambiguous: false);
    final hits = <DailyFinanceEntry>[];
    for (final e in await _s.financeEntries(_d(spec.day))) {
      if (held.contains(e.id)) continue;
      // Farklı not = başka kayıt: eşleşmez.
      if (e.type != type || !_eq(e.amount, a) || (e.note ?? '') != spec.raw) {
        continue;
      }
      if (type == 'expense' && !await _s.journalHas(e.id)) continue;
      hits.add(e);
    }
    if (hits.isEmpty) return (entry: null, ambiguous: false);
    if (type == 'expense') return (entry: hits.first, ambiguous: false);
    bool plain(DailyFinanceEntry e) =>
        e.category == null || e.category!.isEmpty || e.category == 'general';
    for (final e in hits) {
      if (plain(e)) return (entry: e, ambiguous: false);
    }
    return hits.length == 1
        ? (entry: hits.single, ambiguous: false)
        : (entry: null, ambiguous: true);
  }

  /// Whether the expense [id] counts in the spending of [day]: a told one has
  /// a journal row, one of the story only its share in the day's cell. One
  /// entered by hand has neither.
  static Future<bool> countsAsSpending(
    CaptureEraseStores s,
    String id,
    DateTime day,
  ) async {
    if (await s.journalHas(id)) return true;
    final shares = (await s.brainCell(
      s.spendingCellId(_d(day)),
    ))?.data['contributions'];
    return shares is Map && shares.containsKey(id);
  }

  /// The entry [id] itself. An expense only while it counts in the day's
  /// spending ([countsAsSpending]; what makes it count goes with the entry,
  /// so a second erasure subtracts nothing). A movement without a day entry (an
  /// earlier version, another device) is known by its amount.
  Future<DailyFinanceEntry?> _financeById(
    String id,
    DateTime day,
    String type,
  ) async {
    if (type == 'expense' && !await countsAsSpending(_s, id, day)) return null;
    for (final e in await _s.financeEntries(day)) {
      if (e.id == id) return e;
    }
    final amount = await _s.financeAmount(id);
    return amount == null
        ? null
        : DailyFinanceEntry(id: id, date: day, type: type, amount: amount);
  }

  static const _qc = 'quick_capture';

  static String _cellIdOf(EraseKind kind, DateTime day) =>
      '${kind.name}:${_key(_d(day))}';

  /// L2-080: the brain's cell of [day] for a water or sleep entry.
  Future<Cell?> dayCell(EraseKind kind, DateTime day) =>
      _s.brainCell(_cellIdOf(kind, day));

  /// L2-080: the day cell follows the entries that stand now, after one of
  /// them was corrected, deleted or brought back. [gone]: the cell as it was
  /// before the deletion, put back first when the deletion took it away.
  Future<void> settleDay(EraseKind kind, DateTime day, {Cell? gone}) async {
    assert(kind == EraseKind.water || kind == EraseKind.sleep);
    if (gone != null) {
      await _cellLocked(gone.id, () async {
        if (await _s.brainCell(gone.id) == null) await _s.putBrainCell(gone);
      });
    }
    await (kind == EraseKind.water
        ? _recomputeWater(_d(day), forGood: false)
        : _recomputeSleep(_d(day), forGood: false));
  }

  /// L2-080: the other entries of the kind of [e] on its day, newest last.
  Future<List<DailyEntry>> othersOf(DailyEntry e) async => [
    for (final x in await _s.healthEntries(e.date))
      if (x.id != e.id && x.trackerType == e.trackerType) x,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  /// L2-080: the spending of [day] counts the expense [id] by its own id.
  Future<bool> countsSpending(DateTime day, String id) async {
    final c = await _s.brainCell(_s.spendingCellId(_d(day)));
    final counted = c?.data['contributions'];
    return counted is Map && counted.containsKey(id);
  }

  /// The amount the spending of [day] holds under [id]; null when it names
  /// none.
  Future<double?> countedSpending(DateTime day, String id) async {
    final c = await _s.brainCell(_s.spendingCellId(_d(day)));
    final counted = c?.data['contributions'];
    final amount = counted is Map ? counted[id] : null;
    return amount is num ? amount.toDouble() : null;
  }

  /// L2-080: the spending of [day] holds at least [amount] that no entry names,
  /// as an amount read from a file is counted, and that was not taken out.
  Future<bool> holdsUnnamed(DateTime day, double amount) async {
    final c = await _s.brainCell(_s.spendingCellId(_d(day)));
    if (c == null) return false;
    final parts = c.data['contributions'];
    if (parts is! Map) return _val(c) - storyShareOf(c) >= amount - 1e-6;
    var left = (c.data['base'] as num?)?.toDouble() ?? 0;
    for (final MapEntry(:key, value: v) in parts.entries) {
      // One that stands against a named amount takes nothing of the others.
      final of = '$key'.startsWith('file:') ? '$key'.substring(5) : null;
      if (v is num && v < 0 && !parts.containsKey(of)) left += v;
    }
    return left >= amount - 1e-6;
  }

  /// L2-080: takes the expense [id] out of the spending of [day], once.
  Future<void> dropSpending(DateTime day, String id) =>
      _removeSpending(_d(day), id, null, forGood: false);

  /// Kalan hızlı-kayıt girişleri (en yeni sonda).
  Future<List<DailyEntry>> _quickEntries(
    DateTime day,
    String tracker, {
    Set<String> sources = const {_qc},
  }) async {
    final out = [
      for (final e in await _s.healthEntries(day))
        if (e.trackerType == tracker && sources.contains(e.source)) e,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return out;
  }

  /// Su gün hücresini KALAN hızlı-kayıt girişlerinden yeniden hesaplar
  /// (idempotent: yeniden denemede çift düşme olmaz). Hücre yoksa ya da
  /// hızlı-kayıt kaynaklı değilse dokunmaz.
  Future<void> _recomputeWater(DateTime day, {bool forGood = true}) =>
      _cellLocked('water:${_key(day)}', () async {
        final c = await _s.brainCell('water:${_key(day)}');
        if (c == null || c.data['source'] != _qc) return;
        // The onboarding's first water writes the cell the same way (L2-040).
        // L2-100: what story entries added to the day stays.
        final sum =
            storyShareOf(c) +
            (await _quickEntries(
              day,
              TrackerTypes.hydrationMl,
              sources: captureWaterSources,
            )).fold<double>(0, (t, e) => t + e.value);
        if (sum <= 1e-6) {
          await _s.removeBrainCell(c.id);
        } else if (!_eq(sum, _val(c))) {
          await _putRest(
            c.copyWith(data: {...c.data, 'value': sum}),
            forGood: forGood,
          );
        }
      });

  /// Paylaşılan beyin gün hücresinin oku-değiştir-yaz adımını (okuma → hesap →
  /// put/remove) hücre anahtarıyla serileştirir. Anahtar `cell:<kimlik>`: hücre
  /// kimliğinin kendisi DEĞİL, çünkü beyin deposunun removeCell'i hücre
  /// kimliğiyle guard alır (the same key would only be reused, not
  /// serialised against the record lock). Kilit sırası
  /// sabit: kayıt kilidi → hücre kilidi; hücre kilidi içindeyken kayıt kilidi
  /// ALINMAZ (ters sıra alan yol yok) ve hücre kilidi iç içe alınmaz.
  Future<void> _cellLocked(String cellId, Future<void> Function() body) =>
      RecordErasureHook.guard<void>(['cell:$cellId'], body);

  /// Uyku gün hücresi: kalan hızlı-kayıt girişi varsa EN YENİSİNİN değeri
  /// (son beyan günü belirler), yoksa hücre silinir.
  Future<void> _recomputeSleep(DateTime day, {bool forGood = true}) async {
    await _sleepFromQuick(day, forGood);
    // L2-100: a story entry of the day decides again now.
    HealthEntryStore.changed();
  }

  Future<void> _sleepFromQuick(DateTime day, bool forGood) =>
      _cellLocked('sleep:${_key(day)}', () async {
        final c = await _s.brainCell('sleep:${_key(day)}');
        if (c == null || c.data['source'] != _qc) return;
        // L2-100: the day's sleep is a story entry's: not the erased one's.
        if (storyShareOf(c) != 0) return;
        final left = await _quickEntries(day, TrackerTypes.sleepTstMin);
        if (left.isEmpty) {
          await _s.removeBrainCell(c.id);
        } else {
          final h = left.last.value / 60;
          if (!_eq(h, _val(c))) {
            await _putRest(
              c.copyWith(data: {...c.data, 'value': h}),
              forGood: forGood,
            );
          }
        }
      });

  Future<void> _dropCandidate(CaptureRecordSpec spec) async {
    final cid = spec.candidateId;
    if (cid != null && spec.ownerRef.isNotEmpty) {
      await _s.removeCandidate(cid, spec.ownerRef);
    }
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
        final wc = await _s.brainCell('water:${_key(day)}');
        if (wc != null &&
            storyShareOf(wc) == 0 &&
            (await _quickEntries(day, TrackerTypes.hydrationMl)).isEmpty) {
          out.add('brain'); // girişsiz kalmış gün hücresi
        }
      case EraseKind.sleep:
        if (await _health(spec, TrackerTypes.sleepTstMin, a * 60) != null) {
          out.add('hive');
        }
        final c = await _s.brainCell('sleep:${_key(day)}');
        if (c != null &&
            c.data['source'] == _qc &&
            storyShareOf(c) == 0 &&
            (await _quickEntries(day, TrackerTypes.sleepTstMin)).isEmpty) {
          out.add('brain');
        }
      case EraseKind.entry:
        if (await _health(spec, '', a) != null) out.add('hive');
      case EraseKind.expense:
      case EraseKind.income:
        final f = (await _finance(
          spec,
          spec.kind == EraseKind.expense ? 'expense' : 'income',
        )).entry;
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
        if (c != null && c.data['source'] == _qc && _eq(_val(c), a)) {
          out.add('brain');
        }
      case EraseKind.lab:
        final id = spec.labId;
        if (id != null && await _s.bloodworkExists(id)) out.add('bloodwork');
    }
    return out;
  }

  static double _val(Cell c) => (c.data['value'] as num?)?.toDouble() ?? 0;

  /// Kayıt bulunamazsa ([CaptureEraseOutcome.notFound]) türev hücre yine
  /// gerçek duruma göre düzeltilir ve yetim aday satırı silinir; engelde
  /// ([CaptureEraseOutcome.blocked]) hiçbir şeye dokunulmaz.
  ///
  /// K2(c): her depo yazması, erase başında yakalanan nesille YAZMADAN hemen
  /// önce karşılaştırılır ([_GuardedStores]). İlk yazmadan önce uyuşmazlık
  /// [CaptureEraseOutcome.blocked], sonra [CaptureEraseOutcome.interrupted].
  /// YENİ-66a: gövdenin TAMAMI (ilk okuma → aday silme) hesap değişimi
  /// bariyerini tutar; nesil bariyer içinde alınır, böylece geçiş beklerken
  /// başlayan silme yeni hesapta başlar.
  ///
  /// Hata yükselir. Silme o sırada BAŞLAMIŞSA önce [onUnfinished] çağrılır:
  /// çağıran "hiçbir şey silinmedi" diyemez. Çağrılmadıysa kalıcı niyet de
  /// yoktur: hiçbir kayıt silinmemiştir ve sonraki açılış bir şey sürdürmez.
  Future<CaptureEraseOutcome> erase(
    CaptureRecordSpec spec, {
    void Function()? onUnfinished,
  }) => AccountSwitchBarrier.hold(() async {
    final g = _GuardedStores(_s);
    final t = _Track(_intents);
    try {
      final resumed = await _resumeSame(spec, g);
      if (resumed != null) return resumed;
      final out = await CaptureRecordEraser(g)._erase(spec, g, t);
      await t.done();
      return out;
    } on _Interrupted {
      return CaptureEraseOutcome.interrupted; // niyet yerinde kalır
    } on _BlockedByScope {
      await t.done(); // hiçbir şeye dokunulmadı
      return CaptureEraseOutcome.blocked;
    } catch (_) {
      if (g.started) onUnfinished?.call();
      rethrow;
    }
  });

  /// AYNI işlemin yarım kalmış niyeti varsa yeniden kayıt SEÇMEZ, onu
  /// tamamlar: seçim değere göredir ve başlanan kayıt gizli ya da silinmiş
  /// olduğundan eş değerli ikinci kayıt seçilirdi. İşlem kimliği: tür, gün ve
  /// aday (tahlilde kayıt kimliği). null: yarım iş yok, olağan silme koşar.
  Future<CaptureEraseOutcome?> _resumeSame(
    CaptureRecordSpec spec,
    _GuardedStores g,
  ) async {
    final intents = _intents;
    if (intents == null || !_ownedNow(spec)) return null;
    final cand = spec.ownerRef.isEmpty ? null : spec.candidateId;
    final day = _key(_d(spec.day));
    for (final key in await intents.pending(g.scope)) {
      final x = await intents.read(key);
      if (x == null ||
          x.kind != spec.kind.name ||
          x.day != day ||
          x.candidateId != cand ||
          (spec.entryId != null && x.entryId != spec.entryId) ||
          (spec.kind == EraseKind.lab && x.entryId != spec.labId)) {
        continue;
      }
      await _finish(intents, key, x, g);
      return x.entryId == null && spec.kind != EraseKind.mood
          ? CaptureEraseOutcome.notFound
          : CaptureEraseOutcome.erased;
    }
    return cand != null &&
            (_finished[_s]?.contains('${g.scope}::$cand') ?? false)
        ? CaptureEraseOutcome.erased
        : null;
  }

  Future<void> _finish(
    CaptureEraseIntents intents,
    String key,
    CaptureEraseIntent x,
    _GuardedStores g,
  ) async {
    g.started = true;
    await CaptureRecordEraser(g)._resume(x, g, _Track(intents, key));
    final cand = x.candidateId;
    if (cand != null) {
      (_finished[_s] ??= <String>{}).add('${g.scope}::$cand');
    }
    await intents.clear(key);
  }

  static bool _ownedNow(CaptureRecordSpec spec) =>
      spec.ownerRef.isEmpty ||
      spec.ownerRef == FinanceOwnerRefs.forScope(ScopeService.currentScope());

  /// YENİ-66c: geçerli hesabın yarım kalmış silmelerini TAMAMLAR (geri almaz:
  /// kullanıcı silmeyi onayladı ve silinen içerik hiçbir yerde tutulmaz).
  /// Kimlikle çalışır, tekrarlanabilir; yarıda kesilirse niyet yine kalır.
  /// Okunamayan niyet ve güvenle bitirilemeyen iş yerinde bırakılır. Başka
  /// hesabın niyetine bakılmaz: o hesabın satırlarını ancak o hesap okur,
  /// niyeti de o etkin olunca koşar. Asla fırlatmaz.
  Future<CaptureEraseRecoveryReport> recover() async {
    final intents = _intents;
    if (intents == null) return const CaptureEraseRecoveryReport();
    final scope = ScopeService.currentScope();
    final List<String> keys;
    try {
      keys = await intents.pending(scope);
    } catch (e) {
      return CaptureEraseRecoveryReport(left: ['${e.runtimeType}']);
    }
    var completed = 0;
    final left = <String>[];
    for (final key in keys) {
      try {
        await AccountSwitchBarrier.hold(() async {
          final g = _GuardedStores(_s);
          if (g.scope != scope) throw const _BlockedByScope();
          final intent = await intents.read(key);
          if (intent == null) throw const _CannotComplete();
          await _finish(intents, key, intent, g);
        });
        completed++;
      } catch (e) {
        left.add('${e.runtimeType}'); // yalnız tür adı: içerik yok
      }
    }
    return CaptureEraseRecoveryReport(completed: completed, left: left);
  }

  /// Sıra: önce ANA KAYIT (yarım satır listede görünmesin), sonra türev hücre,
  /// sonra aday. Adımlar birbirinden bağımsız denenir: biri düşerse öbürleri
  /// yine koşar, ilk hata en sonda yükselir (niyet kalır).
  Future<void> _resume(CaptureEraseIntent x, _GuardedStores g, _Track t) async {
    final kind = EraseKind.values.asNameMap()[x.kind];
    final day = DateTime.tryParse(x.day);
    final id = x.entryId;
    if (kind == null || day == null) throw const _CannotComplete();
    if (id == null &&
        (kind == EraseKind.expense ||
            kind == EraseKind.income ||
            kind == EraseKind.entry ||
            kind == EraseKind.lab)) {
      throw const _CannotComplete();
    }

    Object? error;
    StackTrace? stack;
    Future<void> attempt(Future<void> Function() step) async {
      try {
        await step();
      } on _Interrupted {
        rethrow;
      } on _BlockedByScope {
        rethrow;
      } catch (e, s) {
        error ??= e;
        stack ??= s;
      }
    }

    // İlerlemeye bakılmaksızın kimlikle yeniden silinir (zararsız): satır güç
    // kesintisinde geri gelmiş olabilir.
    Future<void> primary(Future<void> Function(String id) delete) async {
      if (id == null) return;
      await attempt(() async {
        await _forGood(id, () => delete(id));
        await t.step(1);
      });
    }

    // Kilit sırası silmedekiyle aynı: kayıt kilidi → hücre kilidi.
    await RecordErasureHook.guard<void>(
      [if (kind == EraseKind.mood) 'mood:${x.day}' else ?id],
      () async {
        switch (kind) {
          case EraseKind.water:
          case EraseKind.sleep:
          case EraseKind.entry:
            await primary((id) => _s.deleteHealthEntry(id, day));
          case EraseKind.expense:
            await primary((id) => _s.deleteFinanceEntry(id, day));
            if (x.step < 2) await attempt(() => _resumeSpending(x, day, id!));
          case EraseKind.income:
            await primary((id) => _s.deleteFinanceEntry(id, day));
          case EraseKind.mood:
            if (x.step < 1) await attempt(() => _resumeMood(x));
          case EraseKind.lab:
            await primary(_s.deleteBloodworkEntry);
        }
      },
    );
    if (kind == EraseKind.water) await attempt(() => _recomputeWater(day));
    if (kind == EraseKind.sleep) await attempt(() => _recomputeSleep(day));
    final cand = x.candidateId;
    if (cand != null) {
      await attempt(
        () => _s.removeCandidate(cand, FinanceOwnerRefs.forScope(g.scope)),
      );
    }
    if (error != null) Error.throwWithStackTrace(error!, stack!);
  }

  /// Defterli hücrede katkı kimlikle düşer. Deftersiz hücrede düşüm yapıldıysa
  /// işareti hücrededir ([_settledKey]). Hücre o zamandan beri başka bir
  /// yazımla değiştiyse işaret kaybolur: karar [_settleRewritten]'dadır.
  Future<void> _resumeSpending(CaptureEraseIntent x, DateTime day, String id) {
    final cellId = _s.spendingCellId(day);
    if (x.ledger) return _removeSpending(day, id, null);
    return _cellLocked(cellId, () async {
      final c = await _s.brainCell(cellId);
      if (c == null || x.cellRev == null || _settled(c).contains(id)) return;
      final amount = await _s.financeAmount(id);
      if (amount == null) throw const _CannotComplete();
      if (_rev(c) != x.cellRev) return _settleRewritten(c, day, id, amount);
      await _subtractAdditive(cellId, amount, id);
    });
  }

  /// Yeniden yazılmış hücre. Defter dışı pay (defter yoksa toplamın tamamı)
  /// KALAN girişlerin toplamıyla sınanır: eşitse düşüm zaten yapılmış; tam
  /// silinen tutar kadar fazlaysa düşülür. Başka her fark bilinmeyen bir
  /// kaynaktır: tahmin yürütülmez, niyet kalır. Hücre kilidi içinde çağrılır.
  Future<void> _settleRewritten(
    Cell c,
    DateTime day,
    String id,
    double amount,
  ) async {
    final ledger = c.data['contributions'];
    final base = ledger is Map
        ? (c.data['base'] as num?)?.toDouble() ?? 0
        : _val(c);
    var left = 0.0;
    var decoy = false; // fazlalık silinen kayıttan değil bundan da olabilir
    for (final e in await _s.financeEntries(day)) {
      if (e.type != 'expense' || e.id == id) continue;
      if (ledger is Map && ledger.containsKey(e.id)) continue;
      if (await _s.journalHas(e.id)) {
        left += e.amount;
      } else if (_eq(e.amount, amount)) {
        decoy = true;
      }
    }
    if (_eq(base, left)) return;
    if (decoy) throw const _CannotComplete();
    if (!_eq(base, left + amount)) throw const _CannotComplete();
    final value = _val(c) - amount;
    if (value <= 1e-6) return _s.removeBrainCell(c.id);
    await _putRest(
      c.copyWith(
        data: {...c.data, 'value': value, if (ledger is Map) 'base': left},
      ),
      forGood: true,
    );
  }

  /// Yalnız silinen beyan gider ve yerine geçtiği eski ruh hâli geri gelir.
  /// Sonradan yazılmış ruh hâli yeni bir beyandır: kalır, altındaki silinen
  /// beyanın izi çıkar. Kullanıcının notunu taşıyan hücre de kalır.
  Future<void> _resumeMood(CaptureEraseIntent x) async {
    final c = await _s.brainCell('mood:${x.day}');
    if (c == null) return;
    final undo = undoMood(
      c,
      (m) => m.data['source'] == _qc && _rev(m) == x.cellRev,
    );
    if (undo.state == MoodUndo.done) await _putOrRemoveMood(c.id, undo.cell);
  }

  /// Kayıt kilidi (erase:mood:<gün>) çağıranda tutuluyor; the put goes
  /// through the gate, which reuses that key in this call chain.
  Future<void> _putOrRemoveMood(String id, Cell? restored) async {
    if (restored == null) return _s.removeBrainCellLocked(id);
    // The day goes on with its earlier mood: the copy takes that one, and no
    // undo brings the erased one back.
    await _forGood(id, () => _s.putBrainCell(restored));
  }

  /// [write] takes the record [id] out for good: also its undo data and its
  /// protected copy, when it is cut in between at the next start.
  Future<void> _forGood(String id, Future<void> Function() write) async {
    await RecordErasureHook.duringErasure([id], write);
    await RecordErasureHook.erased(id);
  }

  /// A day cell without the part of a record that left the day. [forGood]:
  /// that record was erased, so the protected copy loses the part too.
  Future<void> _putRest(Cell cell, {required bool forGood}) async {
    if (!forGood) return _s.putBrainCell(cell);
    final owner = RecordErasureHook.currentOwnerRef();
    await RecordErasureHook.duringErasure(
      [cell.id],
      () => _s.putBrainCell(cell),
      ownerRef: owner,
    );
    await RecordErasureHook.forgotten(cell.id, ownerRef: owner);
  }

  Future<CaptureEraseOutcome> _erase(
    CaptureRecordSpec spec,
    _GuardedStores g,
    _Track t,
  ) async {
    final day = _d(spec.day);
    final a = spec.amount ?? 0;
    var found = true;
    final cand = spec.ownerRef.isEmpty ? null : spec.candidateId;
    // An entry named by its id and not found says nothing about its capture.
    final orphan = cand != null && spec.entryId == null;
    // YENİ-66c: niyet, seçimden sonra ve İLK yazmadan önce kalıcı olur.
    // Yazılamazsa fırlatır: henüz hiçbir şey silinmemiştir.
    Future<void> begin({
      String? entryId,
      int? cellRev,
      bool ledger = false,
    }) async {
      await t.begin(
        g.scope,
        CaptureEraseIntent(
          kind: spec.kind.name,
          day: _key(day),
          entryId: entryId,
          candidateId: cand,
          cellRev: cellRev,
          ledger: ledger,
        ),
      );
      g.started = true;
    }

    // Kayıt kilidi beklenirken hesap değişirse silme çağrıları YENİ hesabın
    // kapsamını çözer; bu yüzden nesil her guard gövdesinde yeniden denetlenir
    // ve değişmişse silme + sonraki adımlar atlanır (bool: silindi mi).
    // Kilit sırası SABİT: kayıt kilidi → hücre kilidi. Hücre kilidi içindeyken
    // hiçbir kayıt kilidi alınmaz.
    Future<bool> lockedBody(String id, Future<void> Function() body) {
      return RecordErasureHook.guard<bool>([id], () async {
        if (g.changed) {
          // Yazma olduysa yarım kesildi; olmadıysa hiçbir şeye dokunulmadı.
          if (g.wrote) throw const _Interrupted();
          return false;
        }
        await body();
        return true;
      });
    }

    // Kilit, KİLİT DIŞINDA seçilen girişin kimliğine alınır; gövdede hedef
    // yeniden bulunur. Aynı değerli iki kayıt (h1, h2) iki kartta aynı anda
    // silinirse ikisi de h1'i seçer: ilk gövde h1'i siler, ikinci gövde h1'i
    // yok bulur ve kalan eşdeğer girişi (h2) seçip DIŞ DÖNGÜDE onun kilidiyle
    // yeniden dener (iç içe kilit yok). Hiç eşleşme kalmadıysa [_Sel.none].
    Future<_Sel> eraseSelected<E>(
      Future<E?> Function() find,
      String Function(E) idOf,
      Future<void> Function(E) act,
    ) async {
      for (;;) {
        final first = await find();
        if (first == null) return _Sel.none;
        final id = idOf(first);
        var retry = false;
        var deleted = false;
        if (!await lockedBody(id, () async {
          final cur = await find();
          if (cur == null) return;
          if (idOf(cur) != id) {
            retry = true;
            return;
          }
          await act(cur);
          deleted = true;
        })) {
          return _Sel.blocked;
        }
        if (retry) continue;
        return deleted ? _Sel.deleted : _Sel.none;
      }
    }

    Future<_Sel> eraseHealth(String tracker, double value) => eraseSelected(
      () => _health(spec, tracker, value),
      (e) => e.id,
      (e) async {
        await begin(entryId: e.id);
        await _forGood(e.id, () => _s.deleteHealthEntry(e.id, day));
        await t.step(1);
      },
    );

    // Hesap A'nın kartı ekranda kalıp B aktifken "sil" basılırsa B'nin aynı
    // gün/değer kaydı silinmesin: sahip güncel hesapla eşleşmiyorsa blocked.
    if (!_ownedNow(spec)) {
      return CaptureEraseOutcome.blocked;
    }

    switch (spec.kind) {
      case EraseKind.water:
        // Önce ana kayıt, sonra türev: türev kalan girişlerden yeniden
        // hesaplanır, yeniden deneme çift düşme üretmez.
        final r = await eraseHealth(TrackerTypes.hydrationMl, a);
        if (r == _Sel.blocked) return CaptureEraseOutcome.blocked;
        if (g.wrote && g.changed) throw const _Interrupted();
        // Kayıt yoksa da iki yazma olabilir (türev + yetim aday).
        if (r == _Sel.none && orphan) await begin();
        await _recomputeWater(day);
        await t.step(2);
        found = r == _Sel.deleted;
      case EraseKind.sleep:
        final r = await eraseHealth(TrackerTypes.sleepTstMin, a * 60);
        if (r == _Sel.blocked) return CaptureEraseOutcome.blocked;
        if (g.wrote && g.changed) throw const _Interrupted();
        if (r == _Sel.none && orphan) await begin();
        await _recomputeSleep(day);
        await t.step(2);
        found = r == _Sel.deleted;
      case EraseKind.entry:
        // Without an id nothing is chosen by value here.
        if (spec.entryId == null) return CaptureEraseOutcome.notFound;
        final r = await eraseHealth('', a);
        if (r == _Sel.blocked) return CaptureEraseOutcome.blocked;
        found = r == _Sel.deleted;
      case EraseKind.expense:
        // Kayıt yoksa katkıya dokunulmaz (tutar eşleşmesiyle katkı silinmez;
        // katkı kimliğe bağlıdır, kayıt silinmeden önce düşülür).
        final r = await eraseSelected<DailyFinanceEntry>(
          () async =>
              (await _finance(spec, 'expense', await t.held(g.scope))).entry,
          (f) => f.id,
          (f) async {
            // Katkı defteri finans KİMLİĞİYLE tutulur: katkı düşümü kimlikle
            // idempotenttir. Sıra, KAYIT KİLİDİ İÇİNDE: nesil denetimi → katkı
            // düşümü → kayıt silme. Silme fırlatırsa kayıt durur, yeniden
            // denemede aynı kimlik no-op düşer ve silme tamamlanır (yetim/çift
            // düşme yok). Kilit beklerken hesap değişirse gövde hiç çalışmaz.
            // Katkı/harcama hücresi kimliği, tutulan kayıt kilidinden (finans
            // kimliği) farklıdır: removeBrainCell'in guard'ı ayrı anahtardır.
            // Aynı anahtar yalnız mood dalında çakışır (removeBrainCellLocked).
            // Eski (deftersiz, toplamlı) hücrede düşüm kimlikle idempotent
            // olamaz: sıra yine kilit GÖVDESİNDE, nesil denetiminden sonra:
            // önce kayıt silinir, sonra aynı gövdede düşülür; düşüm fırlatırsa
            // hata yükselir. Defter kararı gövde içinde yeniden okunur.
            // Kabul edilen risk: deftersiz eski hücrede silme sonrası düşüm
            // çökerse toplam fazla kalır (yeniden denemede kayıt yok → düşüm
            // tekrarlanmaz; çift düşmeye tercih edilen daha zararsız yön).
            // Deftersiz dalda giriş gövdede yeniden okunur (eşzamanlı ikinci silme
            // girişi çoktan silmişse düşüm yapılmaz) ve `erased` düşümden ÖNCE
            // çağrılır (düşüm çökse de kanca atlanmaz).
            // Hedef gövdede yeniden bulunur (eraseSelected): başka silme girişi
            // çoktan götürdüyse düşüm yapılmaz.
            // YENİ-66c: izlenen yol ve hücrenin sürümü niyete yazılır.
            final c = await _s.brainCell(_s.spendingCellId(day));
            final ledger = c != null && c.data['contributions'] is Map;
            await begin(
              entryId: f.id,
              cellRev: c == null ? null : _rev(c),
              ledger: ledger,
            );
            if (ledger) {
              await _removeSpending(day, f.id, f.amount);
              await _forGood(f.id, () => _s.deleteFinanceEntry(f.id, day));
            } else {
              await _forGood(f.id, () => _s.deleteFinanceEntry(f.id, day));
              await t.step(1);
              await _removeSpending(day, f.id, f.amount);
            }
            await t.step(2);
          },
        );
        if (r == _Sel.blocked) return CaptureEraseOutcome.blocked;
        found = r == _Sel.deleted;
      case EraseKind.income:
        var ambiguous = false;
        final r = await eraseSelected<DailyFinanceEntry>(
          () async {
            final x = await _finance(spec, 'income', await t.held(g.scope));
            ambiguous = x.ambiguous;
            return x.entry;
          },
          (f) => f.id,
          (f) async {
            await begin(entryId: f.id);
            await _forGood(f.id, () => _s.deleteFinanceEntry(f.id, day));
            await t.step(2);
          },
        );
        if (r == _Sel.blocked || ambiguous) return CaptureEraseOutcome.blocked;
        found = r == _Sel.deleted;
      case EraseKind.mood:
        // Okuma + silme kilit ve nesil denetimli gövdede (hesap değişirse
        // yeni hesabın hücresi silinmez).
        var userData = false;
        final mid = 'mood:${_key(day)}';
        if (!await lockedBody(mid, () async {
          final c = await _s.brainCell(mid);
          if (c == null) {
            found = false;
            return;
          }
          // mood_checkin ile yazılmış kullanıcı check-in'i bizim kaydımız
          // değil. Yerine geçtiği eski ruh hâli varsa o geri gelir.
          int? rev;
          final undo = undoMood(c, (x) {
            final ours = x.data['source'] == _qc && _eq(_val(x), a);
            if (ours) rev = _rev(x);
            return ours;
          });
          if (undo.state != MoodUndo.done) {
            found = false;
            // Kullanıcının notu/şükrü/faktörü de giderdi: dokunma.
            userData = undo.state == MoodUndo.userText;
            return;
          }
          // Niyet SİLİNEN beyanın sürümünü taşır, günün üstteki hücresininkini
          // değil: tamamlama yalnız onu çıkarır, geri gelen eskisini değil.
          await begin(cellRev: rev);
          await _putOrRemoveMood(mid, undo.cell);
          await t.step(2);
        })) {
          return CaptureEraseOutcome.blocked;
        }
        if (userData) return CaptureEraseOutcome.blocked;
      case EraseKind.lab:
        final lid = spec.labId;
        final r = await eraseSelected<String>(
          () async => lid != null && await _s.bloodworkExists(lid) ? lid : null,
          (x) => x,
          (x) async {
            await begin(entryId: x);
            await _forGood(x, () => _s.deleteBloodworkEntry(x));
          },
        );
        if (r == _Sel.blocked) return CaptureEraseOutcome.blocked;
        found = r == _Sel.deleted;
    }
    if (found || spec.entryId == null) await _dropCandidate(spec);
    return found ? CaptureEraseOutcome.erased : CaptureEraseOutcome.notFound;
  }

  /// Toplanan gün hücresinden [amount] düşer; kalan 0 ise hücre silinir.
  /// YALNIZ hücre kilidi içinden çağrılır ([_removeSpending]); kendisi kilit
  /// almaz (the cell lock is already held by its caller).
  /// Düşümün işareti ([_settledKey]) aynı yazımda konur: yarıda kesilen silme
  /// tamamlanırken ikinci kez düşülmez.
  Future<void> _subtractAdditive(
    String id,
    double amount,
    String entryId, {
    bool forGood = true,
  }) async {
    final c = await _s.brainCell(id);
    if (c == null) return;
    final left = _val(c) - amount;
    if (left <= 1e-6) {
      await _s.removeBrainCell(id);
    } else {
      await _putRest(
        c.copyWith(
          data: {
            ...c.data,
            'value': left,
            _settledKey: [..._settled(c), entryId],
          },
        ),
        forGood: forGood,
      );
    }
  }

  /// Deftersiz hücrede tutarı düşülmüş (silinmiş) finans kimlikleri.
  static const _settledKey = 'settledErasures';
  static List<String> _settled(Cell c) => [
    if (c.data[_settledKey] case final List<Object?> ids)
      for (final id in ids) '$id',
  ];

  /// Hücrenin sürümü: her yeni beyan `recordedAt`i yeniler, silmenin kendi
  /// düşümü (copyWith) yenilemez.
  static int _rev(Cell c) => c.recordedAt.millisecondsSinceEpoch;

  /// AD-06: katkı defteri varsa o girdinin katkısı düşülür, yoksa [amount]
  /// (null: deftersiz hücreye dokunulmaz).
  Future<void> _removeSpending(
    DateTime day,
    String entryId,
    double? amount, {
    bool forGood = true,
  }) {
    final id = _s.spendingCellId(day);
    // İki farklı harcama aynı gün hücresini paylaşır: oku-değiştir-yaz hücre
    // kilidi altında (kayıt kilidi → hücre kilidi sırası).
    return _cellLocked(id, () async {
      final c = await _s.brainCell(id);
      if (c == null) return;
      final raw = c.data['contributions'];
      if (raw is! Map) {
        if (amount != null) {
          await _subtractAdditive(id, amount, entryId, forGood: forGood);
        }
        return;
      }
      if (!raw.containsKey(entryId)) return;
      final contrib = <String, double>{
        for (final e in raw.entries)
          // With what a delete from its list set against it.
          if ('${e.key}' != entryId && '${e.key}' != 'file:$entryId')
            '${e.key}': (e.value as num).toDouble(),
      };
      final base = (c.data['base'] as num?)?.toDouble() ?? 0;
      final total = base + contrib.values.fold<double>(0, (s, v) => s + v);
      if (contrib.isEmpty && base <= 1e-6) {
        await _s.removeBrainCell(id);
      } else {
        await _putRest(
          c.copyWith(
            data: {...c.data, 'value': total, 'contributions': contrib},
          ),
          forGood: forGood,
        );
      }
    });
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
