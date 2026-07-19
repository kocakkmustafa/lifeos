import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/validation/data_validator.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

/// Applies AI-parsed actions to the database via proper DB operations.
///
/// Hard rule: AI NEVER writes to DB directly.
/// This service is the sole bridge from AI output → DB writes.
///
/// All writes are wrapped in a single transaction for atomicity.
/// Data is validated BEFORE any DB write.
class AiEntryApplyService {
  final AppDatabase _db;

  AiEntryApplyService(this._db);

  /// Apply all actions from a parse result inside a transaction.
  /// Returns the count of successfully applied actions.
  Future<int> apply(AiParseResult result) async {
    return _db.transaction(() async {
      int applied = 0;

      for (final action in result.actions) {
        try {
          switch (action.type) {
            case 'health_log':
              await _applyHealthLog(action);
              applied++;
              break;
            case 'education_log':
              await _applyEducationLog(action);
              applied++;
              break;
            case 'finance_tx':
              await _applyFinanceTx(action);
              applied++;
              break;
            case 'life_alignment':
              await _applyLifeAlignment(action);
              applied++;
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
      }

      if (applied > 0) {
        await _ensureDailyEntry(result.actions);
      }

      return applied;
    });
  }

  Future<void> _applyHealthLog(AiAction action) async {
    final dateStr = action.date.isNotEmpty ? action.date : _todayStr();
    final cal = action.calories ?? 0;
    final prot = action.proteinG ?? 0;
    final carb = action.carbsG ?? 0;
    final fat = action.fatsG ?? 0;
    final water = action.waterMl ?? 0;
    final sleep = action.sleepHours ?? 0.0;
    final cardio = action.cardioMinutes ?? 0;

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

    await _db.into(_db.healthDailyLogs).insertOnConflictUpdate(
          HealthDailyLogsCompanion.insert(
            date: dateStr,
            caloriesConsumed: cal,
            protein: prot,
            carbs: carb,
            fats: fat,
            waterMl: water,
            sleepHours: sleep,
            workoutCompleted: action.workoutCompleted ?? false,
            cardioMinutes: cardio,
            stretchCompleted: false,
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _applyEducationLog(AiAction action) async {
    final dateStr = action.date.isNotEmpty ? action.date : _todayStr();
    final mins = action.minutesStudied ?? 0;

    DataValidator.educationLog(date: dateStr, minutesStudied: mins);

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await _db.into(_db.studyDailyLogs).insert(
          StudyDailyLogsCompanion.insert(
            id: id,
            date: dateStr,
            courseId: action.courseName ?? 'general',
            minutesStudied: mins,
            completed: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _applyFinanceTx(AiAction action) async {
    final dateStr = action.date.isNotEmpty ? action.date : _todayStr();
    final amt = action.amount ?? 0;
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

    await _db.into(_db.financeTransactions).insert(
          FinanceTransactionsCompanion.insert(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            date: dateStr,
            type: type,
            amount: amt,
            category: cat,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _applyLifeAlignment(AiAction action) async {
    final dateStr = action.date.isNotEmpty ? action.date : _todayStr();
    final score = (action.alignmentScore ?? 50).toDouble();

    DataValidator.date(dateStr, 'date');
    DataValidator.percentage(score, 'alignmentScore');

    await _db.into(_db.dailyAlignmentLogs).insertOnConflictUpdate(
          DailyAlignmentLogsCompanion.insert(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            date: dateStr,
            alignmentScore: score,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _ensureDailyEntry(List<AiAction> actions) async {
    final dateStr = _todayStr();

    final hasHealth = actions.any((a) => a.type == 'health_log');
    final hasEducation = actions.any((a) => a.type == 'education_log');
    final hasFinance = actions.any((a) => a.type == 'finance_tx');
    final hasLife = actions.any((a) => a.type == 'life_alignment');

    final existing = await (_db.select(_db.dailyEntries)
          ..where((e) => e.date.equals(dateStr)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.dailyEntries).insert(
            DailyEntriesCompanion.insert(
              date: dateStr,
              hasHealthEntry: hasHealth,
              hasFinanceEntry: hasFinance,
              hasEducationEntry: hasEducation,
              hasLifeEntry: hasLife,
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
    }
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
