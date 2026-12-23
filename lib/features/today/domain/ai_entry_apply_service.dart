import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/validation/data_validator.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:uuid/uuid.dart';

/// Applies AI-parsed actions to the database via proper DB operations.
///
/// Hard rule: AI NEVER writes to DB directly.
/// This service is the sole bridge from AI output → DB writes.
///
/// All writes are wrapped in a single transaction for atomicity.
/// Data is validated BEFORE any DB write.
class AiEntryApplyService {
  final AppDatabase _db;

  /// LIFE-UI-08f köprü: ekranlar su/uyku için Today-Hive deposunu
  /// (`DailyEntry`) okur; AI günlüğü ise `healthDailyLogs`'a yazar. Drift
  /// işlemi kesinleştikten SONRA, yalnız eylemin kendi taşıdığı su/uyku
  /// değeri bu geri çağrıyla ekranın okuduğu depoya da yazılır (tek kez; ekran
  /// yalnız Hive'ı okur, Drift'ten toplanmaz: çift sayım yok).
  final Future<void> Function(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  )?
  _mirrorToScreens;

  AiEntryApplyService(
    this._db, {
    Future<void> Function(
      String trackerType,
      double value,
      String? unit,
      DateTime date,
    )?
    mirrorToScreens,
    // ignore: prefer_initializing_formals
  }) : _mirrorToScreens = mirrorToScreens;

  /// Apply all actions from a parse result inside a transaction.
  /// Returns the count of successfully applied actions.
  ///
  /// L2-061: [source] is the text the model read. Every action is checked
  /// against it here, right before the write; an action with a value that has
  /// no source in the person's words (and was not confirmed on the card) is
  /// not written.
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
  }) async {
    final verdict = source.check(result);
    // L2-061: an empty model date is the day of the clock the card showed
    // the answer with, the same one the check used, not the wall clock.
    final today = _dayStr(source.now);
    // Finance actions are bound to the owner of THIS apply, captured before
    // the first await; an account change aborts the whole transaction.
    final financeOwner = result.actions.any((a) => a.type == 'finance_tx')
        ? FinanceOwner.capture()
        : null;
    return BackupLifecycle.run((operation) async {
      void check() {
        operation.checkCurrent();
        financeOwner?.check();
        checkCurrent?.call();
      }

      check();
      final committed = <AiAction>[];
      final count = await _db.transaction(() async {
        check();
        int applied = 0;
        final appliedActions = <AiAction>[];

        for (final (i, action) in result.actions.indexed) {
          check();
          if (!verdict.canSave(i)) continue;
          try {
            switch (action.type) {
              case 'health_log':
                await _applyHealthLog(action, today);
                applied++;
                appliedActions.add(action);
                break;
              case 'education_log':
                await _applyEducationLog(action, today);
                applied++;
                appliedActions.add(action);
                break;
              case 'finance_tx':
                await _applyFinanceTx(action, financeOwner!, today);
                applied++;
                appliedActions.add(action);
                break;
              case 'life_alignment':
                await _applyLifeAlignment(action, today);
                applied++;
                appliedActions.add(action);
                break;
              case 'unknown':
                break;
            }
          } on ValidationException {
            // Invalid data — skip this action, continue with others
            rethrow;
          } catch (_) {
            // DB error — skip but don't break the batch
          }
          check(); // Outside catch: revocation rolls back the transaction.
        }

        if (applied > 0) {
          // Denetim düzeltmesi: eskiden TÜM aksiyonlar veriliyordu; yazılamayan
          // (ör. konusuz eğitim kaydı) aksiyon da günü "eğitim girildi" diye
          // işaretliyordu. Yalnız GERÇEKTEN uygulananlar sayılır.
          await _ensureDailyEntry(appliedActions, today);
        }

        check();
        committed.addAll(appliedActions);
        return applied;
      });
      await _mirrorHealth(committed, operation.checkCurrent, source.now);
      return count;
    });
  }

  Future<void> _mirrorHealth(
    List<AiAction> actions,
    void Function() check,
    DateTime now,
  ) async {
    final mirror = _mirrorToScreens;
    if (mirror == null) return;
    for (final a in actions) {
      if (a.type != 'health_log') continue;
      final parsed = DateTime.tryParse(a.date);
      final d = parsed ?? now;
      final day = DateTime(d.year, d.month, d.day);
      final water = a.waterMl;
      final sleep = a.sleepHours;
      try {
        if (water != null && water > 0) {
          check();
          await mirror(TrackerTypes.hydrationMl, water.toDouble(), 'ml', day);
        }
        if (sleep != null && sleep > 0) {
          check();
          await mirror(TrackerTypes.sleepTstMin, sleep * 60, 'dk', day);
        }
      } on Object catch (e) {
        if (e is BackupOperationCancelled) rethrow;
        debugPrint('AiEntryApplyService: ekran köprüsü yazılamadı: $e');
      }
    }
  }

  Future<void> _applyHealthLog(AiAction action, String today) async {
    final dateStr = action.date.isNotEmpty ? action.date : today;
    // AI may omit fields. Preserve existing manual data, identity and timestamps.
    final owner = OwnedRows.forWrite();
    final existing = await (_db.selectOwn(
      _db.healthDailyLogs,
    )..where((t) => t.date.equals(dateStr))).getSingleOrNull();
    final cal = action.calories ?? existing?.caloriesConsumed ?? 0;
    final prot = action.proteinG ?? existing?.protein ?? 0;
    final carb = action.carbsG ?? existing?.carbs ?? 0;
    final fat = action.fatsG ?? existing?.fats ?? 0;
    final water = action.waterMl ?? existing?.waterMl ?? 0;
    final sleep = action.sleepHours ?? existing?.sleepHours ?? 0.0;
    final cardio = action.cardioMinutes ?? existing?.cardioMinutes ?? 0;

    DataValidator.healthLog(
      date: dateStr,
      calories: cal,
      protein: prot,
      carbs: carb,
      fats: fat,
      waterMl: water,
      sleepHours: sleep,
      cardioMinutes: cardio,
    );

    await _db
        .into(_db.healthDailyLogs)
        .insertOnConflictUpdate(
          HealthDailyLogsCompanion.insert(
            ownerRef: Value(owner),
            date: dateStr,
            caloriesConsumed: cal,
            protein: prot,
            carbs: carb,
            fats: fat,
            waterMl: water,
            sleepHours: sleep,
            workoutCompleted:
                action.workoutCompleted ?? existing?.workoutCompleted ?? false,
            cardioMinutes: cardio,
            stretchCompleted:
                action.stretchCompleted ?? existing?.stretchCompleted ?? false,
            id:
                existing?.id ??
                DateTime.now().millisecondsSinceEpoch.toString(),
            createdAt: existing?.createdAt ?? DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// v2 L-040 — eskiden `courseId: action.courseName ?? 'general'` yazıyordu:
  /// kurs ADI, FK'lı ID kolonuna. `PRAGMA foreign_keys = ON` açık olduğu için
  /// insert `FOREIGN KEY constraint failed (787)` veriyor, [apply]'ın
  /// `catch (_)` bloğu da sessizce yutuyordu → AI ile girilen HER çalışma
  /// kaydı kayboluyordu (eğitim analitiğinin hiç dolmamasının ikinci yapısal
  /// nedeni). Artık ad → ID çözülür; kurs yoksa kullanıcının kendi
  /// kelimeleriyle oluşturulur. Adsız kayıt yazılamaz (uydurma kurs yok) —
  /// bu durumda [apply] onu uygulanmamış sayar, sessizce "oldu" demez.
  Future<void> _applyEducationLog(AiAction action, String today) async {
    final dateStr = action.date.isNotEmpty ? action.date : today;
    final mins = action.minutesStudied ?? 0;
    // Süre 0, negatif ya da bir günden uzun (1440 dk) çalışma kaydı olmaz.
    if (mins <= 0 || mins > 1440) {
      throw const ValidationException(
        'minutesStudied must be between 1 and 1440',
      );
    }

    DataValidator.educationLog(date: dateStr, minutesStudied: mins);

    final written = await StudyLogService(_db).logStudy(
      minutes: mins,
      courseName: action.courseName,
      createCourseIfMissing: true,
      date: DateTime.tryParse(dateStr) ?? DateTime.parse(today),
    );
    if (!written) {
      throw StateError('education_log: hedef kurs çözülemedi (ad yok)');
    }
  }

  Future<void> _applyFinanceTx(
    AiAction action,
    FinanceOwner owner,
    String today,
  ) async {
    final dateStr = action.date.isNotEmpty ? action.date : today;
    final amt = action.amount ?? 0;
    // Tutarsız/sonsuz/sıfır tutar finans kaydı olmaz (onay kartı da reddeder).
    if (!amt.isFinite || amt <= 0) {
      throw const ValidationException(
        'amount must be a positive finite number',
      );
    }
    // Kanonik type normalizasyonu (L4.0): AI şeması 'saving'/'invest' tekil
    // üretebiliyor; depoya Hive sabitleriyle aynı kanonik set yazılır.
    final type = switch (action.txType ?? 'expense') {
      'saving' => 'savings',
      'invest' => 'investment_allocation',
      final t => t,
    };
    final cat = action.category ?? 'general';

    DataValidator.financeTransaction(
      date: dateStr,
      amount: amt,
      type: type,
      category: cat,
    );

    await _db
        .into(_db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            // Minted here: a model payload never chooses the ID or the owner.
            id: const Uuid().v4(),
            ownerRef: Value(owner.ref),
            date: dateStr,
            type: type,
            amount: amt,
            category: cat,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _applyLifeAlignment(AiAction action, String today) async {
    final dateStr = action.date.isNotEmpty ? action.date : today;
    final score = (action.alignmentScore ?? 50).toDouble();

    DataValidator.date(dateStr, 'date');
    DataValidator.percentage(score, 'alignmentScore');

    await _db
        .into(_db.dailyAlignmentLogs)
        .insertOnConflictUpdate(
          DailyAlignmentLogsCompanion.insert(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            date: dateStr,
            alignmentScore: score,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// Gün özeti, kaydın KENDİ gününe yazılır ("dün" bugünü işaretlemez).
  Future<void> _ensureDailyEntry(List<AiAction> actions, String today) async {
    final byDay = <String, List<AiAction>>{};
    for (final a in actions) {
      (byDay[a.date.isNotEmpty ? a.date : today] ??= []).add(a);
    }
    for (final MapEntry(key: day, value: list) in byDay.entries) {
      await _ensureDay(day, list);
    }
  }

  Future<void> _ensureDay(String dateStr, List<AiAction> actions) async {
    final hasHealth = actions.any((a) => a.type == 'health_log');
    final hasEducation = actions.any((a) => a.type == 'education_log');
    final hasFinance = actions.any((a) => a.type == 'finance_tx');
    final hasLife = actions.any((a) => a.type == 'life_alignment');

    final owner = OwnedRows.forWrite();
    final existing = await (_db.selectOwn(
      _db.dailyEntries,
    )..where((e) => e.date.equals(dateStr))).getSingleOrNull();

    if (existing == null) {
      await _db
          .into(_db.dailyEntries)
          .insert(
            DailyEntriesCompanion.insert(
              ownerRef: Value(owner),
              date: dateStr,
              hasHealthEntry: hasHealth,
              hasFinanceEntry: hasFinance,
              hasEducationEntry: hasEducation,
              hasLifeEntry: hasLife,
              id: const Uuid().v4(),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
    }
  }

  static String _dayStr(DateTime now) {
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
