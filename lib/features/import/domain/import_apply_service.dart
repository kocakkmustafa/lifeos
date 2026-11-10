import 'package:lifeos/domain/compute/import_model.dart';

/// v2 L6 WP2 — onaylı import uygulaması.
///
/// SESSİZ yazım YOK: dosya parse edilip [ImportParseReport] üretildikten
/// sonra kullanıcı önizleme ekranında satırları görüp onaylar (WP3); bu
/// servis yalnız ONAYLANMIŞ satırları uygular. Yazım hedef yüzeyler
/// [ImportSinks] soyutlamasıyla tek-yazar yollarına (FinanceEntryService /
/// MoodBrainController.submitMoodOnly / AssetsRepository.insertRecord /
/// RoutineRepository.markCompleted|markSkipped) yönlendirilir — doğrudan
/// Hive/Drift yazımı YOK. Mükerrer koruması [ImportDedupSource] ile
/// varsayılan AÇIKTIR; kullanıcı bilinçli olarak "yine de ekle" seçebilir
/// (`includeDuplicates`).
abstract class ImportSinks {
  /// finance*: kalıcı finans kaydı (Hive+Drift köprüsü — bkz.
  /// FinanceEntryService.record).
  Future<void> addFinance(
    String type,
    double amount,
    String? category,
    String? note,
    DateTime date,
  );

  /// YALNIZ financeExpense için korelasyon köprü hücresi (L3 emsali: gelir
  /// köprülenmez — günlük korelasyon sinyali değil).
  Future<void> financeCell(double amount, DateTime date);

  /// Gün-başına mood yazımı (idempotent — MoodBrainController.submitMoodOnly).
  ///
  /// v2 L-034 — [note] Daylio'nun günlük metnini (başlık+gövde+aktiviteler)
  /// taşır. İmzada not YOKKEN parser'ın topladığı metin sessizce atılıyordu;
  /// "verini getir" vaadinin tam kalbindeki veri kaybıydı.
  Future<void> setMood(int mood, DateTime date, {String? note});

  /// Varlık bakım/gider kaydı (AssetsRepository.insertRecord). Import finansa
  /// KÖPRÜLENMEZ — bu yalnız varlığın kendi defterine düşen bir kayıt notudur
  /// (financeTxId burada asla set edilmez).
  Future<void> addAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  });

  /// [done]=true → RoutineRepository.markCompleted; false → bilinçli atlama
  /// (markSkipped).
  ///
  /// v2 L-035 — [note] Loop Habit Tracker'ın uzun-format (`Date,Value,Notes`)
  /// export'undaki gün notunu taşır; `RoutineLogs.note` kolonu ve rutin
  /// detay ekranının "son notlar" listesi bunu ZATEN destekliyordu.
  Future<void> markRoutineDay(
    String routineId,
    DateTime day, {
    required bool done,
    String? note,
  });
}

/// Uygulamadan ÖNCE, hedef yüzeyde aynı gün için eşdeğer bir kayıt olup
/// olmadığını sorgular — dosya iki kez import edilirse (veya kullanıcı zaten
/// elle girmişse) çift kayıt oluşmasın diye.
abstract class ImportDedupSource {
  /// [day] + [amount] + tür ([isExpense]: gider / gelir) eşleşen
  /// (soft-delete HARİÇ) bir finans işlemi var mı? Tür anahtardadır (D17):
  /// aynı gün+tutarlı gelir ile gider birbirinin mükerreri sayılmaz.
  Future<bool> financeExists(
    DateTime day,
    double amount, {
    required bool isExpense,
  });

  /// [financeExists] ile aynı anahtarla eşleşen kayıt SAYISI (D12 sayaçlı
  /// dedup: dosyadaki N özdeş satırın M'si zaten varsa yalnız N−M yenidir).
  Future<int> financeCount(
    DateTime day,
    double amount, {
    required bool isExpense,
  });

  /// [assetId] + [day] + [amount] eşleşen bir bakım/gider kaydı var mı?
  /// [amount] null olabilir (ör. yalnız km kaydı) — o durumda tutar
  /// karşılaştırması yapılmaz, yalnız gün+varlık eşleşmesi aranır.
  Future<bool> assetRecordExists(String assetId, DateTime day, double? amount);

  /// [routineId] + [day] için (soft-delete HARİÇ) bir log satırı var mı?
  Future<bool> routineLogExists(String routineId, DateTime day);
}

/// Bir satır için planlama kararı. `noTarget`, satırın hedef yüzeyi
/// (varlık/rutin) kullanıcı tarafından henüz seçilmediği anlamına gelir;
/// `duplicate`, hedef yüzeyde aynı gün+tutar eşdeğeri zaten bulunduğu
/// anlamına gelir.
enum ImportRowDecision { apply, duplicate, noTarget }

/// Tek bir satırın planlanmış hali: satır + karar + (varsa) makine-okunur
/// neden anahtarı. Önizleme ekranı (WP3) [reason]'ı l10n'a çevirip gösterir.
class ImportPlanItem {
  const ImportPlanItem({
    required this.row,
    required this.decision,
    this.reason,
  });

  final ImportRow row;
  final ImportRowDecision decision;

  /// noTargetAsset | noTargetRoutine | duplicateFinance | duplicateAsset |
  /// duplicateRoutine — decision `apply` ise null.
  final String? reason;
}

/// [ImportApplyService.planImport] çıktısı. `apply` sırasında fuel/cost
/// satırları için hedef varlık id'si ve habitCheck satırları için hedef
/// rutin id'si buradan (plan üzerinden) okunur — satır kendi başına hedefi
/// taşımaz (kullanıcı UI'da seçer).
///
/// [targetAssetId] TEKİL kalır (Fuelio v1'de tek araç varsayımı). Rutin
/// hedefi ise TEKİL DEĞİL: Loop Habit Tracker export'u tek dosyada birden
/// çok alışkanlık içerir (her satırda [ImportRow.habitName] dolu gelir) —
/// bu yüzden [routineIdByHabit] haritası kullanılır (anahtar = habitName).
/// Haritada karşılığı olmayan habitName → `noTarget`.
class ImportPlan {
  const ImportPlan(
    this.items, {
    this.targetAssetId,
    this.routineIdByHabit = const {},
  });

  final List<ImportPlanItem> items;
  final String? targetAssetId;
  final Map<String, String> routineIdByHabit;
}

/// [ImportApplyService.apply] çıktısı — önizleme/özet ekranı için sayaçlar.
class ImportApplyResult {
  const ImportApplyResult({
    required this.written,
    required this.skippedDuplicates,
    required this.skippedNoTarget,
    required this.byKind,
  });

  final int written;
  final int skippedDuplicates;
  final int skippedNoTarget;

  /// Kind başına YAZILAN (mükerrer/no-target hariç) satır sayısı.
  final Map<ImportRowKind, int> byKind;
}

class ImportApplyService {
  const ImportApplyService(this._sinks, this._dedup);

  final ImportSinks _sinks;
  final ImportDedupSource _dedup;

  static DateTime _bucket(DateTime d) => DateTime(d.year, d.month, d.day);

  /// [rows] için uygulama planı çıkarır — HENÜZ YAZMAZ. Her satır `apply` /
  /// `duplicate` / `noTarget` kararına ayrılır; UI bu planı gösterip
  /// kullanıcının onayını aldıktan sonra [apply] çağrılır.
  Future<ImportPlan> planImport(
    List<ImportRow> rows, {
    String? targetAssetId,
    Map<String, String> routineIdByHabit = const {},
  }) async {
    final items = <ImportPlanItem>[];
    // D12 sayaçlı dedup: anahtar (gün|tutar|tür) başına DB'deki mevcut sayı
    // bir kez okunur; aynı anahtarlı satırlar sırayla bu sayıyı tüketir.
    final financeExisting = <String, int>{};
    final financeSeen = <String, int>{};

    for (final row in rows) {
      switch (row.kind) {
        case ImportRowKind.financeExpense:
        case ImportRowKind.financeIncome:
          final isExpense = row.kind == ImportRowKind.financeExpense;
          final day = _bucket(row.date);
          final key = '${day.toIso8601String()}|${row.amount}|$isExpense';
          final existing = financeExisting[key] ??= await _dedup.financeCount(
            day,
            row.amount!,
            isExpense: isExpense,
          );
          final seen = financeSeen[key] = (financeSeen[key] ?? 0) + 1;
          final dup = seen <= existing;
          items.add(
            ImportPlanItem(
              row: row,
              decision: dup
                  ? ImportRowDecision.duplicate
                  : ImportRowDecision.apply,
              reason: dup ? 'duplicateFinance' : null,
            ),
          );

        case ImportRowKind.mood:
          // Mood ASLA duplicate sayılmaz: submitMoodOnly gün-değerini
          // DEĞİŞTİRİR (idempotent yeniden-yazım), çift kayıt riski yok.
          items.add(
            ImportPlanItem(row: row, decision: ImportRowDecision.apply),
          );

        case ImportRowKind.fuelRecord:
        case ImportRowKind.costRecord:
          if (targetAssetId == null) {
            items.add(
              ImportPlanItem(
                row: row,
                decision: ImportRowDecision.noTarget,
                reason: 'noTargetAsset',
              ),
            );
            continue;
          }
          final dup = await _dedup.assetRecordExists(
            targetAssetId,
            _bucket(row.date),
            row.amount,
          );
          items.add(
            ImportPlanItem(
              row: row,
              decision: dup
                  ? ImportRowDecision.duplicate
                  : ImportRowDecision.apply,
              reason: dup ? 'duplicateAsset' : null,
            ),
          );

        case ImportRowKind.habitCheck:
          final routineId = routineIdByHabit[row.habitName];
          if (routineId == null) {
            items.add(
              ImportPlanItem(
                row: row,
                decision: ImportRowDecision.noTarget,
                reason: 'noTargetRoutine',
              ),
            );
            continue;
          }
          final dup = await _dedup.routineLogExists(
            routineId,
            _bucket(row.date),
          );
          items.add(
            ImportPlanItem(
              row: row,
              decision: dup
                  ? ImportRowDecision.duplicate
                  : ImportRowDecision.apply,
              reason: dup ? 'duplicateRoutine' : null,
            ),
          );
      }
    }

    return ImportPlan(
      items,
      targetAssetId: targetAssetId,
      routineIdByHabit: routineIdByHabit,
    );
  }

  /// Planı sink'lere yazar. `duplicate` kararlı satırlar varsayılan ATLANIR.
  /// SATIR BAZLI seçim: [includeDuplicateIndexes] = `plan.items` içindeki
  /// indeksler; yalnız bu mükerrer satırlar yazılır (LIFE-P1-01c).
  /// [includeDuplicates]=true tüm mükerrerleri yazar ("tümünü seç" kısayolu).
  /// UI bunu "emin misin" diliyle sunar (expense cell'leri gün toplamına
  /// İKİNCİ kez eklenir, bilerek). Mükerrer olmayan satırlar hep yazılır;
  /// `noTarget` hiçbir zaman yazılmaz.
  Future<ImportApplyResult> apply(
    ImportPlan plan, {
    bool includeDuplicates = false,
    Set<int> includeDuplicateIndexes = const {},
  }) async {
    var written = 0;
    var skippedDuplicates = 0;
    var skippedNoTarget = 0;
    final byKind = <ImportRowKind, int>{};

    for (var i = 0; i < plan.items.length; i++) {
      final item = plan.items[i];
      if (item.decision == ImportRowDecision.noTarget) {
        skippedNoTarget++;
        continue;
      }
      if (item.decision == ImportRowDecision.duplicate &&
          !includeDuplicates &&
          !includeDuplicateIndexes.contains(i)) {
        skippedDuplicates++;
        continue;
      }

      final row = item.row;
      final day = _bucket(row.date);

      switch (row.kind) {
        case ImportRowKind.financeExpense:
          await _sinks.addFinance(
            'expense',
            row.amount!,
            row.category,
            row.note,
            day,
          );
          await _sinks.financeCell(row.amount!, day);

        case ImportRowKind.financeIncome:
          await _sinks.addFinance(
            'income',
            row.amount!,
            row.category,
            row.note,
            day,
          );

        case ImportRowKind.mood:
          await _sinks.setMood(row.mood!, day, note: row.note);

        case ImportRowKind.fuelRecord:
        case ImportRowKind.costRecord:
          await _sinks.addAssetRecord(
            assetId: plan.targetAssetId!,
            type:
                row.recordType ??
                (row.kind == ImportRowKind.fuelRecord ? 'fuel' : 'other'),
            amount: row.amount,
            date: day,
            odometerKm: row.odometerKm,
            note: row.note ?? '',
          );

        case ImportRowKind.habitCheck:
          await _sinks.markRoutineDay(
            plan.routineIdByHabit[row.habitName]!,
            day,
            done: row.habitDone ?? true,
            note: row.note,
          );
      }

      written++;
      byKind[row.kind] = (byKind[row.kind] ?? 0) + 1;
    }

    return ImportApplyResult(
      written: written,
      skippedDuplicates: skippedDuplicates,
      skippedNoTarget: skippedNoTarget,
      byKind: byKind,
    );
  }
}
