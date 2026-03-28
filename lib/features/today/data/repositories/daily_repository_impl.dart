import 'package:flutter/foundation.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/today/domain/repositories/daily_repository.dart';
import 'package:lifeos/features/today/data/supabase/daily_supabase_service.dart';

class DailyRepositoryImpl implements DailyRepository {
  final DailySupabaseService _supabaseService;

  DailyRepositoryImpl({DailySupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? DailySupabaseService();

  @override
  Future<DailySummary> getDailySummary(DateTime date) async {
    final dateKey = _dateKey(date);

    // 1. Try Local Hive (Fastest)
    final localData = HiveService.dailySummariesBox.get(dateKey);
    if (localData != null) {
      debugPrint('DailyRepository: Loaded from Hive ($dateKey)');
      // Background sync if network available
      _syncInBackground(date);
      return localData;
    }

    // 2. Try Remote (If local missing)
    try {
      final remoteData = await _supabaseService.getDailySummary(date);
      if (remoteData != null) {
        debugPrint('DailyRepository: Loaded from Supabase ($dateKey)');
        // Cache locally
        await HiveService.dailySummariesBox.put(dateKey, remoteData);
        return remoteData;
      }
    } catch (e) {
      debugPrint('DailyRepository: Sync failed: $e');
    }

    // 3. Return Default (Empty) if nothing found
    debugPrint('DailyRepository: No data found, returning default ($dateKey)');
    return _createDefaultSummary(date);
  }

  @override
  Future<void> logEvent({
    required DateTime date,
    required LifeOSModule module,
    required LifeOSEntity entity,
    required LifeOSAction action,
    required Map<String, dynamic> payload,
    required LifeOSSource source,
    DateTime? clientTs,
    String? sourceRef,
  }) async {
    try {
      await _supabaseService.applyEvent(
        date: date,
        module: module,
        entity: entity,
        action: action,
        payload: payload,
        source: source,
        clientTs: clientTs,
        sourceRef: sourceRef,
      );
      debugPrint('DailyRepository: Logged event ${module.name}.${entity.name}');
    } catch (e) {
      debugPrint('DailyRepository: Failed to log event: $e');
      // Queue for offline sync — persist to Hive and retry on next connectivity
      final queueBox = HiveService.healthV2CacheBox;
      final raw = queueBox.get('offline_event_queue');
      final pending = raw != null
          ? List<Map<String, dynamic>>.from(
              (raw['items'] as List).map((e) => Map<String, dynamic>.from(e)))
          : <Map<String, dynamic>>[];
      pending.add({
        'date': date.toIso8601String(),
        'module': module.name,
        'entity': entity.name,
        'action': action.name,
        'payload': payload,
        'source': source.name,
        'clientTs': (clientTs ?? DateTime.now()).toIso8601String(),
        'sourceRef': sourceRef,
      });
      await queueBox.put('offline_event_queue', {'items': pending});
      debugPrint('DailyRepository: Queued event for offline sync (${pending.length} pending)');
    }
  }

  @override
  Future<void> saveDailySummary(DailySummary summary) async {
    final dateKey = _dateKey(summary.date);

    // 1. Save Local (Instant)
    await HiveService.dailySummariesBox.put(dateKey, summary);
    debugPrint('DailyRepository: Saved to Hive ($dateKey)');

    // 2. Remote Save is DEPRECATED in favor of Event Sourcing.
    // We do not push full snapshots anymore.
    debugPrint(
        'DailyRepository: saveDailySummary is deprecated. Remote sync skipped.');
  }

  @override
  Future<void> syncDailySummary(DateTime date) async {
    await _syncInBackground(date);
  }

  Future<void> _syncInBackground(DateTime date) async {
    try {
      final remoteData = await _supabaseService.getDailySummary(date);
      if (remoteData != null) {
        final dateKey = _dateKey(date);
        // Last-write-wins: update local cache with remote data so
        // that events applied on other devices are reflected locally.
        await HiveService.dailySummariesBox.put(dateKey, remoteData);
        debugPrint('DailyRepository: Background sync updated Hive ($dateKey)');
      }
    } catch (e) {
      debugPrint('DailyRepository: Background sync failed: $e');
    }
  }

  DailySummary _createDefaultSummary(DateTime date) {
    return DailySummary(
      date: date,
      health: const DailyHealthData(
        fitnessProgramName: 'Rest Day',
        fitnessProgress: 0.0,
        isFitnessCompleted: false,
        caloriesConsumed: TrackedValue(manual: 0),
        caloriesGoal: 2000,
        waterIntakeMl: TrackedValue(manual: 0),
        nextMeal: 'Breakfast',
        dietProgress: 0.0,
        sleepDuration: TrackedValue(manual: 0.0),
        sleepEfficiency: TrackedValue(manual: 0.0),
        sleepTargetMet: false,
        stress: ComputedStress(score: 0, label: 'Unknown', breakdown: []),
        meds: [], // Initialize empty
      ),
      education: const DailyEducationData(
        focusedMinutes: 0,
        goalMinutes: 60,
        activeTasks: [],
        completedTasks: [],
      ),
      finance: const DailyFinanceData(
        todayNetChange: 0,
        todayIncome: 0,
        todayExpense: 0,
        todaySavings: 0,
        intradayTrend: [],
      ),
      life: const DailyLifeData(
        alignmentScore: 0,
        aiComment: 'Day initialized.',
      ),
    );
  }

  String _dateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
