import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/foundation.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/onboarding/onboarding_state.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';
import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/application/compute/day_closure_service.dart';
import 'package:lifeos/application/today/completion_evaluators.dart';

/// Config-driven Today builder service. Lives in application so it can use DB.
class TodayBuilderServiceV2 {
  final AppDatabase _db;
  final OnboardingRepository _onboardingRepo;
  final RoutineComputeService _routineCompute;
  final DayClosureService _dayClosure;

  TodayBuilderServiceV2(
    this._db,
    this._onboardingRepo,
    this._routineCompute,
    this._dayClosure,
  );

  /// Rutin kartı altyazısı. Seri parçası yalnız [showStreak] iken girer;
  /// parçalar " · " ile birleşir, boş parça yüzünden baştaki/sondaki ayraç
  /// ya da "null" oluşmaz. Hiç parça yoksa `null`.
  @visibleForTesting
  static String? routineSubtitle({
    required bool showStreak,
    required int streak,
    required bool done,
    required bool missed,
  }) {
    String? subtitle = showStreak ? '🔥 $streak day streak' : null;
    if (done) {
      subtitle = subtitle == null ? '✅ Done today' : '✅ Done today · $subtitle';
    }
    if (missed) {
      subtitle = subtitle == null
          ? '⚠️ Missed yesterday'
          : '⚠️ Missed yesterday · $subtitle';
    }
    return subtitle;
  }

  /// [showStreak]: D5 (LIFE-130) — seri metni yalnız tercih açıkken altyazıya
  /// girer. Seri sayısı (`streak`) hesaplanmaya ve modelde kalmaya devam eder.
  /// [isPaused]: seri duraklatma yoklaması (LIFE-128); null = duraklatma yok.
  Future<TodayViewModel> buildViewModel(
    DateTime date, {
    bool showStreak = false,
    bool Function(DateTime day)? isPaused,
  }) async {
    final dateKey = _formatDate(date);
    final evaluators = CompletionEvaluators(_db);

    await _dayClosure.ensureTodayEntry();

    final allConfigs = await (_db.select(
      _db.todayCardConfigs,
    )..orderBy([(t) => OrderingTerm.asc(t.position)])).get();

    OnboardingState? onboardingState;
    try {
      onboardingState = await _onboardingRepo.getState();
    } catch (_) {}

    final routines = <String, RoutineData>{};
    final routineLogs = <String, List<RoutineLogData>>{};
    try {
      final allRoutines = await _db.select(_db.routines).get();
      for (final r in allRoutines) {
        routines[r.id] = r;
      }
      final allLogs = await _db.select(_db.routineLogs).get();
      for (final l in allLogs) {
        routineLogs.putIfAbsent(l.routineId, () => []).add(l);
      }
    } catch (_) {}

    final yesterday = date.subtract(const Duration(days: 1));
    List<String> missedIds = [];
    try {
      missedIds = await _dayClosure.getMissedRoutineIds(yesterday);
    } catch (_) {}

    final cards = <TodayCardViewModel>[];

    for (final config in allConfigs) {
      if (!config.isEnabled) continue;

      if (onboardingState != null &&
          onboardingState.isModuleDisabled(config.module)) {
        continue;
      }

      final type = tryParseTodayCardType(config.cardType);
      if (type == null) {
        if (kDebugMode) {
          cards.add(
            TodayCardViewModel(
              configId: config.id,
              type: TodayCardType.routine,
              module: config.module,
              title: 'Unknown: ${config.cardType}',
              position: config.position,
              status: CardCompletionStatus.error,
              disableReason: 'unknown_type',
              errorMessage: 'Card type "${config.cardType}" not recognized',
            ),
          );
        }
        continue;
      }

      Map<String, dynamic> payload;
      try {
        payload = jsonDecode(config.payloadJson) as Map<String, dynamic>;
      } catch (_) {
        payload = {};
      }

      final result = await evaluators.evaluate(type, dateKey, payload);
      final publicResult = result.toPublic();

      String title = _titleForType(type, payload, routines);
      String? subtitle;

      String? routineId;
      int streak = 0;
      bool missed = false;

      if (type == TodayCardType.routine) {
        routineId = payload['routineId'] as String?;
        if (routineId != null) {
          final routine = routines[routineId];
          if (routine != null) {
            title = routine.name;

            final logs = routineLogs[routineId] ?? [];
            final logMaps =
                logs
                    .map(
                      (l) => {
                        'date': l.date,
                        'completed': l.completed,
                        'skipped': l.skipped,
                      },
                    )
                    .toList()
                  ..sort(
                    (a, b) =>
                        (b['date'] as String).compareTo(a['date'] as String),
                  );

            streak = _routineCompute.getCurrentStreak(
              logs: logMaps,
              streakType: routine.streakType,
              frequencyType: routine.frequencyType,
              specificDaysJson: routine.specificDays,
              isPaused: isPaused,
            );

            missed = missedIds.contains(routineId);

            subtitle = routineSubtitle(
              showStreak: showStreak,
              streak: streak,
              done: publicResult.status == CardCompletionStatus.done,
              missed: missed,
            );
          } else {
            title = 'Missing Routine';
            subtitle = 'Routine removed. Reconfigure?';
          }
        }
      } else {
        subtitle = _subtitleForType(type);
        if (publicResult.status == CardCompletionStatus.done) {
          subtitle = '✅ Done · ${subtitle ?? ""}';
        }
      }

      cards.add(
        TodayCardViewModel(
          configId: config.id,
          type: type,
          module: config.module,
          title: title,
          subtitle: subtitle,
          position: config.position,
          status: publicResult.status,
          progress: publicResult.progress,
          isRequired: config.isRequired,
          gatingTier: config.gatingTier,
          payload: payload,
          routineId: routineId,
          streak: streak,
          missedYesterday: missed,
          disableReason: config.disableReason,
        ),
      );
    }

    final requiredCards = cards
        .where((c) => c.isRequired && !_isCardExcludedFromProgress(c.status))
        .toList();
    final completedCards = requiredCards
        .where((c) => _isCardComplete(c.status))
        .toList();

    final progress = requiredCards.isEmpty
        ? 1.0
        : completedCards.length / requiredCards.length;

    final hasAnyHealth = cards.any(
      (c) =>
          c.type == TodayCardType.healthWorkout ||
          c.type == TodayCardType.healthDiet ||
          c.type == TodayCardType.healthHydration ||
          c.type == TodayCardType.healthSleep ||
          c.type == TodayCardType.healthStress ||
          c.type == TodayCardType.healthMeds,
    );
    final hasEducation = cards.any(
      (c) => c.type == TodayCardType.educationStudy,
    );
    final hasFinance = cards.any(
      (c) => c.type == TodayCardType.financeQuickEntry,
    );
    final hasLife = cards.any((c) => c.type == TodayCardType.lifeAlignment);
    final routineCards = cards
        .where((c) => c.type == TodayCardType.routine)
        .toList();

    return TodayViewModel(
      cards: cards,
      overallProgress: progress,
      dayCompleted: progress >= 1.0,
      dateKey: dateKey,
      requiredCount: requiredCards.length,
      completedCount: completedCards.length,
      routineCards: routineCards,
      hasAnyHealth: hasAnyHealth,
      hasEducation: hasEducation,
      hasFinance: hasFinance,
      hasLife: hasLife,
    );
  }

  String _titleForType(
    TodayCardType type,
    Map<String, dynamic> payload,
    Map<String, RoutineData> routines,
  ) {
    switch (type) {
      case TodayCardType.healthWorkout:
        return 'Workout';
      case TodayCardType.healthDiet:
        return 'Diet';
      case TodayCardType.healthHydration:
        return 'Hydration';
      case TodayCardType.healthSleep:
        return 'Sleep';
      case TodayCardType.healthStress:
        return 'Stress';
      case TodayCardType.healthMeds:
        return 'Medications';
      case TodayCardType.educationStudy:
        return 'Study';
      case TodayCardType.financeQuickEntry:
        return 'Finance';
      case TodayCardType.lifeAlignment:
        return 'Alignment';
      case TodayCardType.aiJournal:
        return 'AI Journal';
      case TodayCardType.routine:
        final rid = payload['routineId'] as String?;
        return routines[rid]?.name ?? 'Routine';
    }
  }

  String? _subtitleForType(TodayCardType type) {
    switch (type) {
      case TodayCardType.healthWorkout:
        return "Today's training session";
      case TodayCardType.healthDiet:
        return 'Track calories & macros';
      case TodayCardType.healthHydration:
        return 'Track water intake';
      case TodayCardType.healthSleep:
        return "Log last night's sleep";
      case TodayCardType.healthStress:
        return 'Log stress level';
      case TodayCardType.healthMeds:
        return 'Track medications';
      case TodayCardType.educationStudy:
        return "Today's learning progress";
      case TodayCardType.financeQuickEntry:
        return 'Quick transaction entry';
      case TodayCardType.lifeAlignment:
        return "Rate today's alignment";
      case TodayCardType.aiJournal:
        return 'Write with AI assistance';
      case TodayCardType.routine:
        return null;
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _isCardExcludedFromProgress(CardCompletionStatus status) {
    return status == CardCompletionStatus.locked ||
        status == CardCompletionStatus.disabled ||
        status == CardCompletionStatus.error;
  }

  bool _isCardComplete(CardCompletionStatus status) {
    return status == CardCompletionStatus.done;
  }
}
