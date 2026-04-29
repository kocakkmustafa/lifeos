import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';

class DailySupabaseService {
  static const String _snapshotsTable = 'daily_snapshots';

  /// Applies an event using the V3 RPC 'apply_event'.
  /// This ensures atomic updates to the log and the daily snapshot.
  Future<void> applyEvent({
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
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final params = {
        'p_date': _dateKey(date),
        'p_timezone': DateTime.now().timeZoneName,
        'p_module': module.name,
        'p_entity': entity.name,
        'p_action': action.name,
        'p_payload': payload,
        'p_source': source.name,
        'p_client_ts': (clientTs ?? DateTime.now()).toIso8601String(),
        'p_source_ref': sourceRef,
      };

      await SupabaseService.client.rpc('apply_event', params: params);
      debugPrint(
          'DailySupabaseService: Applied event ${module.name}.${entity.name}.${action.name}');
    } catch (e) {
      debugPrint('DailySupabaseService Error (ApplyEvent): $e');
      rethrow;
    }
  }

  /// Fetches daily summary for a specific date (V3 Schema).
  /// Constructs DailySummary from split snapshot columns.
  Future<DailySummary?> getDailySummary(DateTime date) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return null;

      final dateKey = _dateKey(date);

      // Join days to find the correct snapshot
      final response =
          await SupabaseService.client.from(_snapshotsTable).select('''
            health_snapshot,
            education_snapshot,
            finance_snapshot,
            life_snapshot,
            days!inner(date)
          ''').eq('user_id', user.id).eq('days.date', dateKey).maybeSingle();

      if (response == null) return null;

      // Construct combined JSON for DailySummary.fromJson
      // Mapping V3 Snapshot (Nested Entities) to V2 Model (Flat Fields)
      final healthV3 = response['health_snapshot'] ?? {};
      final eduV3 = response['education_snapshot'] ?? {};
      final finV3 = response['finance_snapshot'] ?? {};
      final lifeV3 = response['life_snapshot'] ?? {};

      final combined = {
        'date': date.toIso8601String(),
        'health': _mapHealth(healthV3),
        'education': _mapEducation(eduV3),
        'finance': _mapFinance(finV3),
        'life': _mapLife(lifeV3),
      };

      return DailySummary.fromJson(combined);
    } catch (e) {
      debugPrint('DailySupabaseService Error (Get): $e');
      return null;
    }
  }

  // --- MAPPERS ---

  Map<String, dynamic> _mapHealth(Map<String, dynamic> v3) {
    // Helper to get effective value payload
    dynamic getEff(String key) {
      final metric = v3[key];
      if (metric == null) return null;
      if (metric is! Map) return null;
      // TrackedValue structure: { manual: {value:...}, effective: {value:...} }
      // We assume payload is wrapped in 'value' if it was primitive, or just the object.
      final eff = metric['effective'] ??
          metric['manual'] ??
          metric['auto'] ??
          metric['ai'];
      if (eff == null) return null;
      // Unwrap 'value' if present (for primitives)
      if (eff is Map && eff.containsKey('value')) return eff['value'];
      return eff;
    }

    // Helper for TrackedValue structure (pass-through)
    Map<String, dynamic> getTracked(String key) =>
        Map<String, dynamic>.from(v3[key] ?? {});

    return {
      // Fitness / Workout
      'fitnessProgramName': getEff('workout')?['programName'] ?? '',
      'fitnessProgress': getEff('workout')?['progress'] ?? 0.0,
      'isFitnessCompleted': getEff('workout')?['completed'] ?? false,
      'workoutDurationMinutes': getEff('workout')?['duration'] ?? 0,
      'caloriesBurned': getEff('workout')?['calories'] ?? 0,
      'exercises': getEff('workout')?['exercises'] ?? [],

      // Cardio
      'cardioProgramName': getEff('cardio')?['programName'] ?? '',
      'cardioDurationMinutes': getEff('cardio')?['duration'] ?? 0,
      'cardioTargetMinutes': getEff('cardio')?['target'] ?? 0,
      'isCardioCompleted': getEff('cardio')?['completed'] ?? false,

      // Diet
      'caloriesConsumed': getTracked('caloriesConsumed'),
      'waterIntakeMl': getTracked('water'),
      'meals':
          getEff('diet')?['meals'] ?? [], // Diet entity might store meals list
      // Wait, schema says: meal entity stores per-mealKey.
      // upsert_metric for 'diet' was generic.
      // If we used p_entity='meal', we updated v_health->'diet'.
      // But upsert_metric merges keys.
      // If 'diet' metric accumulates meals... e.g. diet: { manual: { meals: [...] } }
      // This depends on how Aggregator sends it.

      // Sleep
      'sleepDuration': getTracked('sleepDuration'),
      'sleepEfficiency': getTracked('sleepEfficiency'),
      'sleepQualityScore': getEff('sleepQualityScore') ?? 0, // Int
      'sleepTargetMet':
          ((getEff('sleepDuration') ?? 0) >= 7.0), // Derived or stored?

      // Stress & Meds
      'stress':
          getEff('stress') ?? {'score': 0, 'label': 'Unknown', 'breakdown': []},
      'meds': getEff('meds') ?? [],

      // Defaults for others
      'caloriesGoal':
          2000, // Should be in profile/settings, using default for now
      'waterGoalMl': 2500,
    };
  }

  Map<String, dynamic> _mapEducation(Map<String, dynamic> v3) {
    dynamic getEff(String key) {
      final metric = v3[key];
      if (metric == null) return null;
      if (metric is! Map) return null;
      final eff = metric['effective'] ?? metric['manual'] ?? metric['auto'];
      if (eff == null) return null;
      if (eff is Map && eff.containsKey('value')) return eff['value'];
      return eff;
    }

    return {
      'focusedMinutes': getEff('focusedMinutes') ?? 0,
      'goalMinutes': getEff('goalMinutes') ?? 60,
      'activeTasks': getEff('activeTasks') ?? [],
      'completedTasks': getEff('completedTasks') ?? [],
    };
  }

  Map<String, dynamic> _mapFinance(Map<String, dynamic> v3) {
    dynamic getEff(String key) {
      final metric = v3[key];
      if (metric == null) return null;
      if (metric is! Map) return null;
      final eff = metric['effective'] ?? metric['manual'] ?? metric['auto'];
      if (eff == null) return null;
      if (eff is Map && eff.containsKey('value')) return eff['value'];
      return eff;
    }

    return {
      'todayNetChange': getEff('netChange') ?? 0,
      'todayIncome': getEff('income') ?? 0,
      'todayExpense': getEff('expense') ?? 0,
      'todaySavings': getEff('savings') ?? 0,
      'intradayTrend': getEff('intradayTrend') ?? [],
    };
  }

  Map<String, dynamic> _mapLife(Map<String, dynamic> v3) {
    dynamic getEff(String key) {
      final metric = v3[key];
      if (metric == null) return null;
      if (metric is! Map) return null;
      final eff = metric['effective'] ?? metric['manual'] ?? metric['auto'];
      if (eff == null) return null;
      if (eff is Map && eff.containsKey('value')) return eff['value'];
      return eff;
    }

    return {
      'alignmentScore': getEff('alignmentScore') ?? 0,
      'aiComment': getEff('aiComment') ?? 'No data.',
    };
  }

  String _dateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
