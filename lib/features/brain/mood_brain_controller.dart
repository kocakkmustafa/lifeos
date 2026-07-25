import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Günlük ruh hali + enerji girdisi (1..5). [factors] etkileyen faktör etiketleri.
///
/// v2 L-034/L-039 — [note] (günlük/serbest metin) ve [gratitude] (şükran notu)
/// gün-başına saklanır. İki kaynak besler: kullanıcının kendi mood ekranı ve
/// Daylio içe aktarımı (yıllarca tutulmuş günlük metni). Metin uçmasın diye
/// yazım yolu TEK: mood hücresinin `data`'sı.
class MoodEntry {
  final int mood;
  final int energy;
  final List<String> factors;
  final DateTime date;

  /// Serbest günlük metni (Daylio import'unda: başlık + gövde + aktiviteler).
  final String? note;

  /// Şükran notu (yalnız uygulamanın kendi mood ekranı doldurur).
  final String? gratitude;

  const MoodEntry({
    required this.mood,
    required this.energy,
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

  /// Bugünün ruh hali + enerjisini beyne yazar (gün-başına üzerine yazar).
  ///
  /// v2 L-039 — [MoodEntry.note] / [MoodEntry.gratitude] doluysa mood
  /// hücresine yazılır. BOŞ bırakılırsa o günün mevcut metni KORUNUR
  /// (üzerine yazıp sessizce silmek, düzeltmeye çalıştığımız hatanın ta
  /// kendisi olurdu).
  Future<void> submit(MoodEntry e) async {
    final occurredAt = DateTime(e.date.year, e.date.month, e.date.day);
    final day = _dayKey(e.date);
    final existing = await _brain.repo.cellById('mood:$day');

    Future<void> put(String kind, int value, String label) async {
      final isMood = kind == 'mood';
      final cell = Cell(
        id: '$kind:$day',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: label,
        occurredAt: occurredAt,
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

    await put('mood', e.mood.clamp(1, 5), 'Ruh hali');
    await put('energy', e.energy.clamp(1, 5), 'Enerji');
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

  /// v2 L3 — yalnız mood yazımı (hızlı-kayıt "mood 4"). Energy CELL'İ
  /// YAZILMAZ: kullanıcı beyan etmediği bir enerji değerini uydurmak
  /// dürüstlük ihlali olur; check-in ekranı iki değeri de sormaya devam eder.
  ///
  /// v2 L-034 — [note] Daylio içe aktarımının günlük metnini taşır (hızlı
  /// kayıt yolunda null). Not verilmezse o günün mevcut metni KORUNUR.
  Future<void> submitMoodOnly(int mood, DateTime date, {String? note}) async {
    final occurredAt = DateTime(date.year, date.month, date.day);
    final day = _dayKey(date);
    final existing = await _brain.repo.cellById('mood:$day');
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
      data: <String, Object?>{
        'value': mood.clamp(1, 5),
        'note': ?keptNote,
        'gratitude': ?keptGratitude,
        if (keptFactors is List && keptFactors.isNotEmpty)
          'factors': keptFactors,
        'source': 'quick_capture',
      },
    );
    await _brain.repo.upsertCell(cell);
    await _brain.indexAndLink(cell);
  }

  /// Bugün girildi mi? Girildiyse [MoodEntry], yoksa null (ekran "bugünkü mood"
  /// özetini / boş durumu buna göre çizer).
  Future<MoodEntry?> entryFor(DateTime day) async {
    final key = _dayKey(day);
    final moodCell = await _brain.repo.cellById('mood:$key');
    final energyCell = await _brain.repo.cellById('energy:$key');
    if (moodCell == null && energyCell == null) return null;
    final factors = moodCell?.data['factors'];
    return MoodEntry(
      mood: (moodCell?.data['value'] as num?)?.toInt() ?? 0,
      energy: (energyCell?.data['value'] as num?)?.toInt() ?? 0,
      factors: factors is List ? factors.map((e) => '$e').toList() : const [],
      date: day,
      note: _text(moodCell?.data['note']),
      gratitude: _text(moodCell?.data['gratitude']),
    );
  }

  /// Son [days] günün mood girdileri (en yeni → en eski) — geçmiş ekranı için.
  /// mood + energy ayrı hücrelerdir; güne göre eşlenir.
  Future<List<MoodEntry>> history({int days = 30}) async {
    final moodCells =
        await _brain.repo.queryCells(family: CellFamily.measurement, kind: 'mood');
    final energyCells = await _brain.repo
        .queryCells(family: CellFamily.measurement, kind: 'energy');
    final energyByDay = <String, int>{
      for (final c in energyCells)
        _dayKey(c.occurredAt): (c.data['value'] as num?)?.toInt() ?? 0,
    };
    final out = <MoodEntry>[];
    for (final c in moodCells) {
      final v = c.data['value'];
      if (v is! num) continue;
      final factors = c.data['factors'];
      out.add(MoodEntry(
        mood: v.toInt(),
        energy: energyByDay[_dayKey(c.occurredAt)] ?? 0,
        factors: factors is List ? factors.map((e) => '$e').toList() : const [],
        date: c.occurredAt,
        note: _text(c.data['note']),
        gratitude: _text(c.data['gratitude']),
      ));
    }
    out.sort((a, b) => b.date.compareTo(a.date)); // en yeni önce
    return out.take(days).toList();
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
  (ref) => ref.watch(moodBrainControllerProvider).entryFor(DateTime.now()),
);

/// Son 30 günün mood geçmişi (geçmiş ekranı / sparkline).
final moodHistoryProvider = FutureProvider<List<MoodEntry>>(
  (ref) => ref.watch(moodBrainControllerProvider).history(),
);
