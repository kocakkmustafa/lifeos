import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart'
    show kHealthEntryTextOnly;
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/core/validation/data_validator.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Writes one health day entry where the screens read it; [photoText] is
/// kept inside that entry.
typedef HealthEntryMirror =
    Future<void> Function(
      String trackerType,
      double value,
      String? unit,
      DateTime date, {
      String? photoText,
    });

/// L2-094: the place in [result] of the one entry the text of a photo is
/// kept with, or null when the sending makes no entry of its own (nothing
/// that is saved, or a day's alignment only): then the text is not kept.
/// Health first, then money, then study: a text that belongs to several
/// stays with the most private one, once.
int? photoTextEntryOf(AiParseResult result, bool Function(int row) canSave) {
  int? find(bool Function(AiAction a) fits) {
    for (final (i, a) in result.actions.indexed) {
      if (canSave(i) && fits(a)) return i;
    }
    return null;
  }

  return find((a) => a.type == 'health_log') ??
      find((a) => a.type == 'finance_tx') ??
      find(
        (a) =>
            a.type == 'education_log' &&
            (a.courseName?.trim().isNotEmpty ?? false),
      );
}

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
  final HealthEntryMirror? _mirrorToScreens;

  AiEntryApplyService(
    this._db, {
    HealthEntryMirror? mirrorToScreens,
    // The parameter is public, the field is private.
    // ignore: prefer_initializing_formals
  }) : _mirrorToScreens = mirrorToScreens;

  /// Apply all actions from a parse result inside a transaction.
  /// Returns the count of successfully applied actions.
  ///
  /// L2-061: [source] is the text the model read. Every action is checked
  /// against it here, right before the write; an action with a value that has
  /// no source in the person's words (and was not confirmed on the card) is
  /// not written.
  ///
  /// L2-094: [photoText] is what the person sent when words of a photo were
  /// in it. It is kept inside one entry of this sending
  /// ([photoTextEntryOf]); [onPhotoTextNotKept] is called when it was not.
  /// Throws [HealthValueNotAllowed] when nothing is left to write after the
  /// person did not agree to save health values (they were told).
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    final verdict = source.check(result);
    final text = photoText?.trim() ?? '';
    var kept = false;
    // L2-061: an empty model date is the day of the clock the card showed
    // the answer with, the same one the check used, not the wall clock.
    final today = _dayStr(source.now);
    // Finance actions are bound to the owner of THIS apply, captured before
    // the first await; an account change aborts the whole transaction.
    // L2-044: the owner of every other row of this apply, taken once.
    final owner = OwnerAtWrite.now();
    final financeOwner = result.actions.any((a) => a.type == 'finance_tx')
        ? FinanceOwner.capture()
        : null;
    // Asked before the write starts; without the consent the health actions
    // are left out and the others are written.
    bool isHealth(int i) => result.actions[i].type == 'health_log';
    final healthOk =
        !Iterable<int>.generate(
          result.actions.length,
        ).any((i) => isHealth(i) && verdict.canSave(i)) ||
        await HealthValueConsent.given(owner.scope);
    bool canSave(int i) => verdict.canSave(i) && (healthOk || !isHealth(i));
    if (!healthOk &&
        !Iterable<int>.generate(result.actions.length).any(canSave)) {
      throw const HealthValueNotAllowed();
    }
    final textEntry = text.isEmpty ? null : photoTextEntryOf(result, canSave);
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
          if (!healthOk && isHealth(i)) continue;
          final note = i == textEntry ? text : null;
          try {
            switch (action.type) {
              case 'health_log':
                await _applyHealthLog(action, owner, today);
                applied++;
                appliedActions.add(action);
                break;
              case 'education_log':
                await _applyEducationLog(action, today, note);
                kept = kept || note != null;
                applied++;
                appliedActions.add(action);
                break;
              case 'finance_tx':
                await _applyFinanceTx(action, financeOwner!, today, note);
                kept = kept || note != null;
                applied++;
                appliedActions.add(action);
                break;
              case 'life_alignment':
                await _applyLifeAlignment(action, owner, today);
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
          await _ensureDailyEntry(appliedActions, owner, today);
        }

        check();
        committed.addAll(appliedActions);
        return applied;
      });
      final inHealth = await _mirrorHealth(
        committed,
        operation.checkCurrent,
        source.now,
        textAction: textEntry == null ? null : result.actions[textEntry],
        text: text,
      );
      if (text.isNotEmpty && !kept && !inHealth) onPhotoTextNotKept?.call();
      return count;
    });
  }

  /// True when [text] was written with the entry of [textAction].
  Future<bool> _mirrorHealth(
    List<AiAction> actions,
    void Function() check,
    DateTime now, {
    required AiAction? textAction,
    required String text,
  }) async {
    final mirror = _mirrorToScreens;
    if (mirror == null) return false;
    var written = false;
    for (final a in actions) {
      if (a.type != 'health_log') continue;
      final parsed = DateTime.tryParse(a.date);
      final d = parsed ?? now;
      final day = DateTime(d.year, d.month, d.day);
      final water = a.waterMl;
      final sleep = a.sleepHours;
      Future<void> put(String type, double value, String? unit) async {
        check();
        final note = identical(a, textAction) && !written ? text : null;
        await mirror(type, value, unit, day, photoText: note);
        if (note != null) written = true;
      }

      try {
        if (water != null && water > 0) {
          await put(TrackerTypes.hydrationMl, water.toDouble(), 'ml');
        }
        if (sleep != null && sleep > 0) {
          await put(TrackerTypes.sleepTstMin, sleep * 60, 'dk');
        }
        // Only totals of the day changed: the text gets an entry of its own.
        if (identical(a, textAction) && !written) {
          await put(kHealthEntryTextOnly, 0, null);
        }
      } on Object catch (e) {
        if (e is BackupOperationCancelled) rethrow;
        debugPrint('AiEntryApplyService: ekran köprüsü yazılamadı: $e');
      }
    }
    return written;
  }

  Future<void> _applyHealthLog(
    AiAction action,
    OwnerAtWrite owner,
    String today,
  ) async {
    final dateStr = action.date.isNotEmpty ? action.date : today;
    // AI may omit fields. Preserve existing manual data, identity and timestamps.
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

    await DayWrites(_db).upsertHealthDay(owner, dateStr, (saved) {
      // Read again inside the write: what the AI omits keeps the saved value.
      final s = saved ?? existing;
      return HealthDailyLogsCompanion.insert(
        date: dateStr,
        caloriesConsumed: action.calories ?? s?.caloriesConsumed ?? 0,
        protein: action.proteinG ?? s?.protein ?? 0,
        carbs: action.carbsG ?? s?.carbs ?? 0,
        fats: action.fatsG ?? s?.fats ?? 0,
        waterMl: action.waterMl ?? s?.waterMl ?? 0,
        sleepHours: action.sleepHours ?? s?.sleepHours ?? 0.0,
        workoutCompleted:
            action.workoutCompleted ?? s?.workoutCompleted ?? false,
        cardioMinutes: action.cardioMinutes ?? s?.cardioMinutes ?? 0,
        stretchCompleted:
            action.stretchCompleted ?? s?.stretchCompleted ?? false,
        id: s?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt: s?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );
    });
  }

  /// v2 L-040 — eskiden `courseId: action.courseName ?? 'general'` yazıyordu:
  /// kurs ADI, FK'lı ID kolonuna. `PRAGMA foreign_keys = ON` açık olduğu için
  /// insert `FOREIGN KEY constraint failed (787)` veriyor, [apply]'ın
  /// `catch (_)` bloğu da sessizce yutuyordu → AI ile girilen HER çalışma
  /// kaydı kayboluyordu (eğitim analitiğinin hiç dolmamasının ikinci yapısal
  /// nedeni). Artık ad → ID çözülür; kurs yoksa kullanıcının kendi
  /// kelimeleriyle oluşturulur. Adsız kayıt yazılamaz (uydurma kurs yok) —
  /// bu durumda [apply] onu uygulanmamış sayar, sessizce "oldu" demez.
  Future<void> _applyEducationLog(
    AiAction action,
    String today,
    String? note,
  ) async {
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
      note: note,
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
    String? note,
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

    await DayWrites(_db).insertFinanceTx(
      owner.ref,
      // Minted by the writer: a model payload never chooses the ID or owner.
      (id) => FinanceTransactionsCompanion.insert(
        id: id,
        date: dateStr,
        type: type,
        amount: amt,
        category: cat,
        note: note == null ? const Value.absent() : Value(note),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _applyLifeAlignment(
    AiAction action,
    OwnerAtWrite owner,
    String today,
  ) async {
    final dateStr = action.date.isNotEmpty ? action.date : today;
    final score = (action.alignmentScore ?? 50).toDouble();

    DataValidator.date(dateStr, 'date');
    DataValidator.percentage(score, 'alignmentScore');

    await DayWrites(_db).upsertAlignment(owner, dateStr, score, DateTime.now());
  }

  /// Gün özeti, kaydın KENDİ gününe yazılır ("dün" bugünü işaretlemez).
  Future<void> _ensureDailyEntry(
    List<AiAction> actions,
    OwnerAtWrite owner,
    String today,
  ) async {
    final byDay = <String, List<AiAction>>{};
    for (final a in actions) {
      (byDay[a.date.isNotEmpty ? a.date : today] ??= []).add(a);
    }
    for (final MapEntry(key: day, value: list) in byDay.entries) {
      await _ensureDay(day, list, owner);
    }
  }

  Future<void> _ensureDay(
    String dateStr,
    List<AiAction> actions,
    OwnerAtWrite owner,
  ) async {
    final hasHealth = actions.any((a) => a.type == 'health_log');
    final hasEducation = actions.any((a) => a.type == 'education_log');
    final hasFinance = actions.any((a) => a.type == 'finance_tx');
    final hasLife = actions.any((a) => a.type == 'life_alignment');

    await DayWrites(_db).ensureDailyEntry(
      owner,
      dateStr,
      DateTime.now(),
      health: hasHealth,
      finance: hasFinance,
      education: hasEducation,
      life: hasLife,
    );
  }

  static String _dayStr(DateTime now) {
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
