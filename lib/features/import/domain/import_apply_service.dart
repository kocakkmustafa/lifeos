import 'package:uuid/uuid.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart'
    show financeImportNamedRun;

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

/// L2-043 — bir içe aktarımın finans satırlarını TEK birim olarak yazan
/// sink. Bütçe toplamları ile hareket listesi, kesilen bir içe aktarımda da
/// ayrışmaz: ya hepsi ya hiçbiri (bkz. FinanceEntryService.recordImportBatch).
/// Aynı [batchId] ikinci kez gelirse yeni satır yazılmaz.
/// It also brings the expenses into the spending of their days, each under
/// the id of its row; the rows of a run cut before that are finished later.
abstract interface class ImportFinanceBatchSink {
  Future<void> addFinanceBatch(String batchId, List<ImportFinanceLine> lines);
}

/// L2-229 — a sink whose store cannot hold every service of a thing (one
/// before 1970): such a row is kept in the old store and answered with false.
abstract interface class ImportAssetRecordKeeper {
  /// Says beforehand what [addOrKeepAssetRecord] will answer.
  Future<bool> takesAssetRecord({
    required String assetId,
    double? amount,
    required DateTime date,
    double? odometerKm,
  });

  Future<bool> addOrKeepAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  });
}

/// Bir finans satırı (gün kovasına yuvarlanmış tarih).
class ImportFinanceLine {
  const ImportFinanceLine({
    required this.index,
    required this.type,
    required this.amount,
    this.category,
    this.note,
    required this.date,
  });

  /// Place of the row in the plan: the row's id is fixed by plan and place,
  /// so applying the same plan again (also with more rows chosen) stores
  /// each row once.
  final int index;
  final String type;
  final double amount;
  final String? category;
  final String? note;
  final DateTime date;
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

/// L2-080 — a mood that came from a file and was deleted by the person: the
/// file's entries of that day are offered as duplicates, never written by
/// themselves.
abstract interface class ImportDeletedMoods {
  Future<bool> fileMoodDeleted(DateTime day);
}

/// Bir satır için planlama kararı. `noTarget`, satırın hedef yüzeyi
/// (varlık/rutin) kullanıcı tarafından henüz seçilmediği anlamına gelir;
/// `duplicate`, hedef yüzeyde aynı gün+tutar eşdeğeri zaten bulunduğu
/// anlamına gelir. `notTaken`: the app cannot show the row; applying the plan
/// keeps it in the old store and lists it in the result (reason `before1970`,
/// else `noRecord`).
enum ImportRowDecision { apply, duplicate, noTarget, notTaken }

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
  /// duplicateRoutine | deletedMood — decision `apply` ise null.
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
  ImportPlan(
    this.items, {
    this.targetAssetId,
    this.routineIdByHabit = const {},
    String? batchId,
  }) : batchId = batchId ?? '$financeImportNamedRun${const Uuid().v4()}';

  final List<ImportPlanItem> items;

  /// L2-043 — bu planın kimliği: finans satırlarının kimlikleri buna bağlıdır,
  /// aynı plan iki kez uygulanırsa finans satırları bir kez yazılır.
  final String batchId;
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
    this.notTaken = const [],
  });

  final int written;
  final int skippedDuplicates;
  final int skippedNoTarget;

  /// Kind başına YAZILAN (mükerrer/no-target hariç) satır sayısı.
  final Map<ImportRowKind, int> byKind;

  /// Rows kept in the old store because the app cannot show them, in the
  /// order of the plan; not counted as written.
  final List<ImportPlanItem> notTaken;
}

/// The account changed while a file was written; the rest was left out.
class ImportAccountChanged implements Exception {
  const ImportAccountChanged();
}

class ImportApplyService {
  const ImportApplyService(this._sinks, this._dedup);

  final ImportSinks _sinks;
  final ImportDedupSource _dedup;

  static DateTime _bucket(DateTime d) => DateTime(d.year, d.month, d.day);

  ImportAssetRecordKeeper? get _keeper => _sinks is ImportAssetRecordKeeper
      ? _sinks as ImportAssetRecordKeeper
      : null;

  static ImportPlanItem _notTaken(ImportRow row) => ImportPlanItem(
    row: row,
    decision: ImportRowDecision.notTaken,
    reason: row.date.year < 1970 ? 'before1970' : 'noRecord',
  );

  static bool _isFinance(ImportRowKind k) =>
      k == ImportRowKind.financeExpense || k == ImportRowKind.financeIncome;

  /// [rows] için uygulama planı çıkarır — HENÜZ YAZMAZ. Her satır `apply` /
  /// `duplicate` / `noTarget` kararına ayrılır; UI bu planı gösterip
  /// kullanıcının onayını aldıktan sonra [apply] çağrılır.
  Future<ImportPlan> planImport(
    List<ImportRow> rows, {
    String? targetAssetId,
    Map<String, String> routineIdByHabit = const {},
  }) async {
    final items = <ImportPlanItem>[];
    final keeper = _keeper;
    // D12 sayaçlı dedup: anahtar (gün|tutar|tür) başına DB'deki mevcut sayı
    // bir kez okunur; aynı anahtarlı satırlar sırayla bu sayıyı tüketir.
    final financeExisting = <String, int>{};
    final financeSeen = <String, int>{};
    final moodGone = <DateTime, bool>{};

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
          // Günün ruh hâli zaten varsa import ona dokunmaz: çift kayıt riski
          // yok. Yalnız kullanıcının sildiği dosya kaydı geri getirilmez.
          final day = _bucket(row.date);
          final gone = moodGone[day] ??=
              _dedup is ImportDeletedMoods &&
              await (_dedup as ImportDeletedMoods).fileMoodDeleted(day);
          items.add(
            ImportPlanItem(
              row: row,
              decision: gone
                  ? ImportRowDecision.duplicate
                  : ImportRowDecision.apply,
              reason: gone ? 'deletedMood' : null,
            ),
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
          if (!dup &&
              keeper != null &&
              !await keeper.takesAssetRecord(
                assetId: targetAssetId,
                amount: row.amount,
                date: _bucket(row.date),
                odometerKm: row.odometerKm,
              )) {
            items.add(_notTaken(row));
            continue;
          }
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
  ///
  /// The account is fixed when this is called: after a change of account the
  /// rest of the file is not written ([ImportAccountChanged]).
  Future<ImportApplyResult> apply(
    ImportPlan plan, {
    bool includeDuplicates = false,
    Set<int> includeDuplicateIndexes = const {},
  }) async {
    final begun = ScopeService.generation;
    void sameAccount() {
      if (ScopeService.generation != begun) throw const ImportAccountChanged();
    }

    var written = 0;
    var skippedDuplicates = 0;
    var skippedNoTarget = 0;
    final byKind = <ImportRowKind, int>{};
    final notTaken = <ImportPlanItem>[];
    final keeper = _keeper;

    bool selected(int i) {
      final item = plan.items[i];
      if (item.decision == ImportRowDecision.noTarget) return false;
      return item.decision != ImportRowDecision.duplicate ||
          includeDuplicates ||
          includeDuplicateIndexes.contains(i);
    }

    // Asked once, before the first write; without the consent the rows of a
    // mood are left out and the others are written.
    final healthOk =
        !Iterable<int>.generate(plan.items.length).any(
          (i) => plan.items[i].row.kind == ImportRowKind.mood && selected(i),
        ) ||
        await HealthValueConsent.given();
    // The question stays open as long as the person likes.
    sameAccount();

    // L2-043: with a batch sink every selected finance row is written FIRST,
    // as one unit; a cut before or inside it writes no finance row at all.
    final batch = _sinks is ImportFinanceBatchSink
        ? _sinks as ImportFinanceBatchSink
        : null;
    if (batch != null) {
      final lines = <ImportFinanceLine>[
        for (var i = 0; i < plan.items.length; i++)
          if (selected(i) && _isFinance(plan.items[i].row.kind))
            ImportFinanceLine(
              index: i,
              type: plan.items[i].row.kind == ImportRowKind.financeExpense
                  ? 'expense'
                  : 'income',
              amount: plan.items[i].row.amount!,
              category: plan.items[i].row.category,
              note: plan.items[i].row.note,
              date: _bucket(plan.items[i].row.date),
            ),
      ];
      if (lines.isNotEmpty) await batch.addFinanceBatch(plan.batchId, lines);
    }

    for (var i = 0; i < plan.items.length; i++) {
      final item = plan.items[i];
      if (item.decision == ImportRowDecision.noTarget) {
        skippedNoTarget++;
        continue;
      }
      if (!selected(i)) {
        skippedDuplicates++;
        continue;
      }

      final row = item.row;
      if (!healthOk && row.kind == ImportRowKind.mood) continue;
      final day = _bucket(row.date);
      sameAccount();

      switch (row.kind) {
        case ImportRowKind.financeExpense:
          if (batch == null) {
            await _sinks.addFinance(
              'expense',
              row.amount!,
              row.category,
              row.note,
              day,
            );
            sameAccount();
            await _sinks.financeCell(row.amount!, day);
          }

        case ImportRowKind.financeIncome:
          if (batch == null) {
            await _sinks.addFinance(
              'income',
              row.amount!,
              row.category,
              row.note,
              day,
            );
          }

        case ImportRowKind.mood:
          await _sinks.setMood(row.mood!, day, note: row.note);

        case ImportRowKind.fuelRecord:
        case ImportRowKind.costRecord:
          final type =
              row.recordType ??
              (row.kind == ImportRowKind.fuelRecord ? 'fuel' : 'other');
          if (keeper == null) {
            await _sinks.addAssetRecord(
              assetId: plan.targetAssetId!,
              type: type,
              amount: row.amount,
              date: day,
              odometerKm: row.odometerKm,
              note: row.note ?? '',
            );
          } else if (!await keeper.addOrKeepAssetRecord(
            assetId: plan.targetAssetId!,
            type: type,
            amount: row.amount,
            date: day,
            odometerKm: row.odometerKm,
            note: row.note ?? '',
          )) {
            // The store answers, not the plan: the owner may have been
            // handed over in between.
            notTaken.add(_notTaken(row));
            continue;
          }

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
      notTaken: notTaken,
    );
  }
}
