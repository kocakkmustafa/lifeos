// Callers read the result by its fields and never name its type.
// ignore_for_file: library_private_types_in_public_api
import 'package:drift/drift.dart' hide Column;

import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';

/// Evaluates per-card completion status for the current day.
/// Lives in application so it can use AppDatabase.
class CompletionEvaluators {
  final AppDatabase _db;

  CompletionEvaluators(this._db);

  Future<_CompletionResult> evaluate(
    TodayCardType type,
    String dateKey,
    Map<String, dynamic> payload,
  ) async {
    try {
      switch (type) {
        case TodayCardType.healthWorkout:
          return await _evaluateLogExists('health', 'workout', dateKey);
        case TodayCardType.healthDiet:
          return await _evaluateLogExists('health', 'diet', dateKey);
        case TodayCardType.healthHydration:
          return await _evaluateHydration(dateKey, payload);
        case TodayCardType.healthSleep:
          return await _evaluateLogExists('health', 'sleep', dateKey);
        case TodayCardType.healthStress:
          return await _evaluateLogExists('health', 'stress', dateKey);
        case TodayCardType.healthMeds:
          return await _evaluateLogExists('health', 'meds', dateKey);
        case TodayCardType.educationStudy:
          return await _evaluateLogExists('education', 'study', dateKey);
        case TodayCardType.financeQuickEntry:
          return await _evaluateLogExists('finance', 'transaction', dateKey);
        case TodayCardType.lifeAlignment:
          return await _evaluateAlignment(dateKey);
        case TodayCardType.routine:
          return await _evaluateRoutine(dateKey, payload);
        case TodayCardType.aiJournal:
          return await _evaluateLogExists('life', 'journal', dateKey);
      }
    } catch (e) {
      return const _CompletionResult(CardCompletionStatus.error, 0.0);
    }
  }

  Future<_CompletionResult> _evaluateLogExists(
    String module,
    String entityType,
    String dateKey,
  ) async {
    final entry = await (_db.selectOwn(
      _db.dailyEntries,
    )..where((e) => e.date.equals(dateKey))).getSingleOrNull();

    if (entry == null) {
      return const _CompletionResult(CardCompletionStatus.notStarted, 0.0);
    }

    bool has = false;
    switch (module) {
      case 'health':
        has = entry.hasHealthEntry;
      case 'education':
        has = entry.hasEducationEntry;
      case 'finance':
        has = entry.hasFinanceEntry;
      case 'life':
        has = entry.hasLifeEntry;
    }

    return has
        ? const _CompletionResult(CardCompletionStatus.done, 1.0)
        : const _CompletionResult(CardCompletionStatus.notStarted, 0.0);
  }

  Future<_CompletionResult> _evaluateHydration(
    String dateKey,
    Map<String, dynamic> payload,
  ) async {
    final entry = await (_db.selectOwn(
      _db.dailyEntries,
    )..where((e) => e.date.equals(dateKey))).getSingleOrNull();

    if (entry == null || !entry.hasHealthEntry) {
      return const _CompletionResult(CardCompletionStatus.notStarted, 0.0);
    }
    return const _CompletionResult(CardCompletionStatus.done, 1.0);
  }

  Future<_CompletionResult> _evaluateAlignment(String dateKey) async {
    final entry = await (_db.selectOwn(
      _db.dailyAlignmentLogs,
    )..where((e) => e.date.equals(dateKey))).getSingleOrNull();

    if (entry == null) {
      return const _CompletionResult(CardCompletionStatus.notStarted, 0.0);
    }
    return const _CompletionResult(CardCompletionStatus.done, 1.0);
  }

  Future<_CompletionResult> _evaluateRoutine(
    String dateKey,
    Map<String, dynamic> payload,
  ) async {
    final routineId = payload['routineId'] as String?;
    if (routineId == null) {
      return const _CompletionResult(CardCompletionStatus.error, 0.0);
    }

    final log =
        await (_db.selectOwn(_db.routineLogs)..where(
              (l) => l.routineId.equals(routineId) & l.date.equals(dateKey),
            ))
            .getSingleOrNull();

    if (log == null) {
      return const _CompletionResult(CardCompletionStatus.notStarted, 0.0);
    }
    return log.completed
        ? const _CompletionResult(CardCompletionStatus.done, 1.0)
        : const _CompletionResult(CardCompletionStatus.partial, 0.5);
  }
}

class _CompletionResult {
  final CardCompletionStatus status;
  final double progress;

  const _CompletionResult(this.status, this.progress);
}

typedef CompletionResult = ({CardCompletionStatus status, double progress});

extension CompletionResultExt on _CompletionResult {
  CompletionResult toPublic() => (status: status, progress: progress);
}
