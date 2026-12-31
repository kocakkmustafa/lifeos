import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart'
    show kCellHoldsImported;
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show kStoryEntrySource;

/// Günlük ruh hali + enerji girdisi (1..5). [factors] etkileyen faktör etiketleri.
///
/// v2 L-034/L-039 — [note] (günlük/serbest metin) ve [gratitude] (şükran notu)
/// gün-başına saklanır. İki kaynak besler: kullanıcının kendi mood ekranı ve
/// Daylio içe aktarımı (yıllarca tutulmuş günlük metni). Metin uçmasın diye
/// yazım yolu TEK: mood hücresinin `data`'sı.
class MoodEntry {
  final int mood;
  final int energy;

  /// Raw daily user-stated anxiety, 1..10. null means absent/untouched.
  final int? anxiety;
  final List<String> factors;
  final DateTime date;

  /// Serbest günlük metni (Daylio import'unda: başlık + gövde + aktiviteler).
  final String? note;

  /// Şükran notu (yalnız uygulamanın kendi mood ekranı doldurur).
  final String? gratitude;

  const MoodEntry({
    required this.mood,
    required this.energy,
    this.anxiety,
    this.factors = const [],
    required this.date,
    this.note,
    this.gratitude,
  });
}

/// **Mood + Enerji → Beyin** (P0 — denetimin #1 eksik subjektif girdisi).
///
/// Rakiplerin tümünde olan, beynin korelasyon motorunun en çok ihtiyaç duyduğu
/// girdi. Ayrı persistence YOK: doğrudan beyin **measurement** hücrelerine yazar
/// (`mood` + `energy`, kTrackedMetricKinds'te zaten kanonik) → "mood ↔ uyku ↔
/// antrenman" örüntüleri kendiliğinden doğar. Gün-başına idempotent.
///
/// Claude Design ekranı yalnız değerleri toplayıp [submit] çağırır; persistence +
/// beyin entegrasyonu burada.
class MoodBrainController {
  MoodBrainController(this._brain);
  final BrainService _brain;

  /// Günün ruh hâlini oku-değiştir-yaz. Silme de aynı kilidi tutar: araya
  /// giren kayıt silmeyle ezilmez, silinen ruh hâli yeni kayda taşınmaz.
  /// The cell write inside [body] goes through the gate, which asks for the
  /// same key again; the lock is re-entrant for this call chain, so it does
  /// not wait for itself (test/features/brain/mood_gate_lock_test.dart).
  Future<void> _moodLocked(String day, Future<void> Function() body) =>
      RecordErasureHook.guard<void>(['mood:$day'], body);

  /// Bugünün ruh hali + enerjisini beyne yazar (gün-başına üzerine yazar).
  ///
  /// v2 L-039 — [MoodEntry.note] / [MoodEntry.gratitude] doluysa mood
  /// hücresine yazılır. BOŞ bırakılırsa o günün mevcut metni KORUNUR
  /// (üzerine yazıp sessizce silmek, düzeltmeye çalıştığımız hatanın ta
  /// kendisi olurdu).
  Future<void> submit(MoodEntry e) async {
    final anxiety = e.anxiety;
    if (anxiety != null && (anxiety < 1 || anxiety > 10)) {
      throw ArgumentError.value(anxiety, 'anxiety', 'Must be an integer 1..10');
    }
    await HealthValueConsent.require();
    final occurredAt = DateTime(e.date.year, e.date.month, e.date.day);
    final day = _dayKey(e.date);

    Future<void> put(String kind, int value, String label) async {
      final isMood = kind == 'mood';
      final existing = isMood ? await _brain.repo.cellById('mood:$day') : null;
      final isAnxiety = kind == 'anxiety';
      // Anxiety retains the supplied instant for latest-observation reads.
      // Existing mood/energy IDs and midnight timestamps stay unchanged.
      final instant = isAnxiety ? e.date.toLocal() : occurredAt;
      final cell = Cell(
        id: '$kind:${isAnxiety ? _dayKey(instant) : day}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: label,
        occurredAt: instant,
        recordedAt: DateTime.now(),
        provenance: Provenance.userStated,
        confidence: 1.0,
        data: <String, Object?>{
          'value': value,
          if (e.factors.isNotEmpty) 'factors': e.factors,
          if (isMood) ...{
            'note': ?_keep(e.note, existing?.data['note']),
            'gratitude': ?_keep(e.gratitude, existing?.data['gratitude']),
          },
          'source': 'mood_checkin',
        },
      );
      await _brain.repo.upsertCell(cell);
      await _brain.indexAndLink(cell); // model yoksa güvenli no-op
    }

    await _moodLocked(day, () => put('mood', e.mood.clamp(1, 5), 'Ruh hali'));
    await put('energy', e.energy.clamp(1, 5), 'Enerji');
    // Omission preserves an existing measurement; it never writes a default.
    if (anxiety != null) await put('anxiety', anxiety, 'Kaygı');
  }

  /// Metin birleştirme kuralı:
  ///  * dolu metin → yazılır;
  ///  * **null** = "bu çağrı metne hiç dokunmuyor" (hızlı kayıt/import) →
  ///    mevcut metin KORUNUR;
  ///  * **boş string** = kullanıcı alanı bilerek TEMİZLEDİ → metin SİLİNİR.
  ///
  /// Denetim bulgusu: eskiden boş string de "koru" sayılıyordu; kullanıcı
  /// yanlışlıkla yazdığı hassas bir günlüğü temizleyip kaydettiğinde eski
  /// metin hücrede kalıyor ve listede görünmeye devam ediyordu.
  static String? _keep(String? incoming, Object? existing) {
    if (incoming != null) {
      final fresh = incoming.trim();
      return fresh.isEmpty ? null : fresh;
    }
    final old = existing is String ? existing.trim() : '';
    return old.isEmpty ? null : old;
  }

  /// [day] gününün kayıtlı ruh hâli; yoksa null.
  Future<int?> moodOn(DateTime day) async {
    final cell = await _brain.repo.cellById('mood:${_dayKey(day)}');
    return (cell?.data['value'] as num?)?.toInt();
  }

  /// v2 L3 — yalnız mood yazımı (hızlı-kayıt "mood 4"). Energy CELL'İ
  /// YAZILMAZ: kullanıcı beyan etmediği bir enerji değerini uydurmak
  /// dürüstlük ihlali olur; check-in ekranı iki değeri de sormaya devam eder.
  ///
  /// v2 L-034 — [note] Daylio içe aktarımının günlük metnini taşır (hızlı
  /// kayıt yolunda null). Not verilmezse o günün mevcut metni KORUNUR.
  /// Günün eski ruh hâli hücrede saklanır; geri alma onu geri getirir.
  ///
  /// [captureKey] (L2-040): the capture that sets the value. When the day's
  /// cell already carries it (on top or under a later mood), nothing is
  /// written: a retry of the same capture does not stack it over itself.
  Future<void> submitMoodOnly(
    int mood,
    DateTime date, {
    String? note,
    String? captureKey,
  }) => HealthValueConsent.guard(
    () => _moodLocked(
      _dayKey(date),
      () => _writeMoodOnly(mood, date, note, captureKey: captureKey),
    ),
  );

  /// Kilit çağıranda.
  Future<void> _writeMoodOnly(
    int mood,
    DateTime date,
    String? note, {
    String? captureKey,
    bool imported = false,
  }) async {
    final occurredAt = DateTime(date.year, date.month, date.day);
    final day = _dayKey(date);
    final existing = await _brain.repo.cellById('mood:$day');
    if (captureKey != null &&
        existing != null &&
        moodCarriesCapture(existing, captureKey)) {
      return;
    }
    final keptNote = _keep(note, existing?.data['note']);
    final keptGratitude = _keep(null, existing?.data['gratitude']);
    // Hızlı kayıt yalnız DEĞERİ beyan eder; check-in'de girilmiş faktörleri
    // sessizce silmemeli (aynı sessiz-kayıp sınıfı).
    final keptFactors = existing?.data['factors'];
    final cell = Cell(
      id: 'mood:$day',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'mood',
      label: 'Ruh hali',
      occurredAt: occurredAt,
      recordedAt: DateTime.now(),
      provenance: Provenance.userStated,
      confidence: 1.0,
      data: moodDataReplacing(existing, <String, Object?>{
        'value': mood.clamp(1, 5),
        'note': ?keptNote,
        'gratitude': ?keptGratitude,
        if (keptFactors is List && keptFactors.isNotEmpty)
          'factors': keptFactors,
        'source': 'quick_capture',
        kMoodCaptureKey: ?captureKey,
        // L2-175: from a file, not given here by the person.
        if (imported) kCellHoldsImported: true,
      }),
    );
    await _brain.repo.upsertCell(cell);
    await _brain.indexAndLink(cell);
  }

  /// LIFE-P1-01b — içe aktarma yolu: o güne kullanıcı kaydı (mood hücresi)
  /// zaten varsa değer ve dolu not KORUNUR, hücreye hiç dokunulmaz; yalnız
  /// kullanıcı notu BOŞSA içe aktarılan not boşluğa yazılır. Kayıt yoksa
  /// normal [submitMoodOnly]. Tekrar içe aktarma bu yüzden idempotenttir.
  Future<void> importMood(int mood, DateTime date, {String? note}) =>
      HealthValueConsent.guard(
        () => _moodLocked(_dayKey(date), () => _importMood(mood, date, note)),
      );

  Future<void> _importMood(int mood, DateTime date, String? note) async {
    final existing = await _brain.repo.cellById('mood:${_dayKey(date)}');
    if (existing == null) {
      await _writeMoodOnly(mood, date, note, imported: true);
      return;
    }
    final incoming = note?.trim() ?? '';
    final kept = _keep(null, existing.data['note']);
    if (kept != null || incoming.isEmpty) return;
    final cell = _withFileNote(existing, mood, incoming, DateTime.now());
    await _brain.repo.upsertCell(cell);
    await _brain.indexAndLink(cell);
  }

  /// [cell] with the file's [note]. Under a mood said in the chat the file's
  /// entry is kept as well: when the said one is deleted, the day is what it
  /// would be without it, and the note does not go along.
  static Cell _withFileNote(Cell cell, int mood, String note, DateTime at) {
    var data = <String, Object?>{...cell.data, 'note': note};
    if (cell.data['source'] == kStoryEntrySource) {
      final before = replacedMood(cell);
      data = moodDataReplacing(
        before == null
            ? _at(cell, at, {
                'value': mood.clamp(1, 5),
                'note': note,
                'source': 'quick_capture',
                kCellHoldsImported: true,
              })
            : _withFileNote(before, mood, note, before.recordedAt),
        data..remove(kReplacedMood),
      );
    }
    return _at(cell, at, data);
  }

  static Cell _at(Cell c, DateTime at, Map<String, Object?> data) => Cell(
    id: c.id,
    family: c.family,
    domain: c.domain,
    kind: c.kind,
    label: c.label,
    occurredAt: c.occurredAt,
    recordedAt: at,
    provenance: c.provenance,
    confidence: c.confidence,
    data: data,
  );

  /// Bugün girildi mi? Girildiyse [MoodEntry], yoksa null (ekran "bugünkü mood"
  /// özetini / boş durumu buna göre çizer).
  Future<MoodEntry?> entryFor(DateTime day) async {
    final key = _dayKey(day);
    final moodCell = await _brain.repo.cellById('mood:$key');
    final energyCell = await _brain.repo.cellById('energy:$key');
    final localDay = day.toLocal();
    final anxietyCells = await _brain.repo.queryCells(
      domain: LifeDomain.health,
      family: CellFamily.measurement,
      kind: 'anxiety',
      since: DateTime(localDay.year, localDay.month, localDay.day),
      until: DateTime(localDay.year, localDay.month, localDay.day + 1),
    );
    final anxiety = _anxietyValue(
      _latestAnxietyByDay(anxietyCells)[_dayKey(localDay)]?.data['value'],
    );
    if (moodCell == null && energyCell == null && anxiety == null) return null;
    final factors = moodCell?.data['factors'];
    return MoodEntry(
      mood: (moodCell?.data['value'] as num?)?.toInt() ?? 0,
      energy: (energyCell?.data['value'] as num?)?.toInt() ?? 0,
      anxiety: anxiety,
      factors: factors is List ? factors.map((e) => '$e').toList() : const [],
      date: day,
      note: _text(moodCell?.data['note']),
      gratitude: _text(moodCell?.data['gratitude']),
    );
  }

  /// Son [days] günün mood girdileri (en yeni → en eski) — geçmiş ekranı için.
  /// mood + energy ayrı hücrelerdir; güne göre eşlenir.
  Future<List<MoodEntry>> history({int days = 30}) async {
    final moodCells = await _brain.repo.queryCells(
      family: CellFamily.measurement,
      kind: 'mood',
    );
    final energyCells = await _brain.repo.queryCells(
      family: CellFamily.measurement,
      kind: 'energy',
    );
    final anxietyCells = await _brain.repo.queryCells(
      domain: LifeDomain.health,
      family: CellFamily.measurement,
      kind: 'anxiety',
    );
    final anxietyByDay = _latestAnxietyByDay(anxietyCells);
    // History is consumed as a current-device local calendar day by trend
    // bars and note labels. Drift returns UTC instants; convert at this read
    // boundary without changing storage, write IDs or historical travel policy.
    final energyByDay = <String, int>{
      for (final c in energyCells)
        _dayKey(c.occurredAt.toLocal()):
            (c.data['value'] as num?)?.toInt() ?? 0,
    };
    final out = <MoodEntry>[];
    final moodDays = <String>{};
    for (final c in moodCells) {
      final v = c.data['value'];
      if (v is! num) continue;
      final day = _dayKey(c.occurredAt.toLocal());
      moodDays.add(day);
      final factors = c.data['factors'];
      out.add(
        MoodEntry(
          mood: v.toInt(),
          energy: energyByDay[_dayKey(c.occurredAt.toLocal())] ?? 0,
          anxiety: _anxietyValue(anxietyByDay[day]?.data['value']),
          factors: factors is List
              ? factors.map((e) => '$e').toList()
              : const [],
          date: c.occurredAt.toLocal(),
          note: _text(c.data['note']),
          gratitude: _text(c.data['gratitude']),
        ),
      );
    }
    // A standalone measurement is visible without inventing a mood value.
    for (final entry in anxietyByDay.entries) {
      if (moodDays.contains(entry.key)) continue;
      final anxiety = _anxietyValue(entry.value.data['value']);
      if (anxiety == null) continue;
      out.add(
        MoodEntry(
          mood: 0,
          energy: energyByDay[entry.key] ?? 0,
          anxiety: anxiety,
          date: entry.value.occurredAt.toLocal(),
        ),
      );
    }
    out.sort((a, b) => b.date.compareTo(a.date)); // en yeni önce
    return out.take(days).toList();
  }

  Map<String, Cell> _latestAnxietyByDay(List<Cell> cells) {
    final byDay = <String, Cell>{};
    for (final cell in cells) {
      final day = _dayKey(cell.occurredAt.toLocal());
      final previous = byDay[day];
      if (previous == null ||
          cell.occurredAt.isAfter(previous.occurredAt) ||
          (cell.occurredAt.isAtSameMomentAs(previous.occurredAt) &&
              (cell.recordedAt.isAfter(previous.recordedAt) ||
                  (cell.recordedAt.isAtSameMomentAs(previous.recordedAt) &&
                      cell.id.compareTo(previous.id) > 0)))) {
        byDay[day] = cell;
      }
    }
    return byDay;
  }

  static int? _anxietyValue(Object? raw) {
    if (raw is! num || !raw.isFinite || raw < 1 || raw > 10) return null;
    final value = raw.toInt();
    return raw == value ? value : null;
  }

  static String? _text(Object? raw) {
    if (raw is! String) return null;
    final t = raw.trim();
    return t.isEmpty ? null : t;
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Üretim provider'ı.
final moodBrainControllerProvider = Provider<MoodBrainController>(
  (ref) => MoodBrainController(ref.watch(brainServiceProvider)),
);

/// Bugünün mood girdisi (FutureProvider) — ekran "bugün girildi mi" durumunu okur.
/// Submit sonrası `ref.invalidate(moodTodayProvider)` ile tazelenir.
final moodTodayProvider = FutureProvider<MoodEntry?>(
  (ref) => ref
      .watch(moodBrainControllerProvider)
      .entryFor(ref.watch(appDayProvider)),
);

/// Son 30 günün mood geçmişi (geçmiş ekranı / sparkline).
final moodHistoryProvider = FutureProvider<List<MoodEntry>>((ref) {
  ref.watch(appDayProvider);
  return ref.watch(moodBrainControllerProvider).history();
});
