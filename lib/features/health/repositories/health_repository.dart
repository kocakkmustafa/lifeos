import 'package:lifeos/core/services/supabase_service.dart' as supabase;
import 'package:lifeos/features/health/models/health_models.dart' as models;
import 'package:lifeos/core/storage/hive_service.dart' as hive;

abstract class HealthRepository {
  Future<models.HealthScoreModel> getDailyScore(DateTime date);
  Future<models.FitnessProgressModel> getFitnessProgress(DateTime date);
  Future<models.NutritionProgressModel> getNutritionProgress(DateTime date);
  Future<List<models.VitalMeasurementModel>> getVitals(DateTime date);
  Future<models.BodyCompositionModel?> getBodyComposition(DateTime date);
  Future<List<models.MedicationScheduleModel>> getMedications(DateTime date);
  Future<void> syncData(DateTime date);
}

class HealthRepositoryImpl implements HealthRepository {
  // Helper to generate keys
  String _key(String prefix, DateTime date) =>
      '${prefix}_${date.year}_${date.month}_${date.day}';

  @override
  Future<models.HealthScoreModel> getDailyScore(DateTime date) async {
    final key = _key('score', date);

    try {
      if (supabase.SupabaseService.isConfigured) {
        try {
          final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
          final response = await supabase.SupabaseService.client
              .from('health_scores')
              .select()
              .eq('date', dateStr)
              .maybeSingle();
          if (response != null) {
            final data = models.HealthScoreModel.fromMap(
                Map<String, dynamic>.from(response));
            await hive.HiveService.healthV2CacheBox.put(key, data.toMap());
            return data;
          }
        } catch (e) {
          // Fall through to local/default data
        }
      }

      // Check local cache first
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.HealthScoreModel.fromMap(
            Map<String, dynamic>.from(cached));
      }

      // No remote or cache available -> honest empty model (zeroed scores).
      // Do not fabricate scores or poison the cache; the screen renders an
      // empty-state until real data arrives.
      return models.HealthScoreModel(date: date);
    } catch (e) {
      // Return cached if failed
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.HealthScoreModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
      // If no cache and no network, return default empty model
      return models.HealthScoreModel(date: date);
    }
  }

  @override
  Future<models.FitnessProgressModel> getFitnessProgress(DateTime date) async {
    final key = _key('fitness', date);
    try {
      // Read real data from local cache if present; never fabricate.
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.FitnessProgressModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
      // No data yet -> honest empty/zeroed model (screen renders empty-state).
      return models.FitnessProgressModel(
          date: date,
          steps: 0,
          activeMinutes: 0,
          caloriesBurned: 0,
          workoutCompleted: false,
          completionPercentage: 0);
    } catch (e) {
      return models.FitnessProgressModel(
          date: date,
          steps: 0,
          activeMinutes: 0,
          caloriesBurned: 0,
          workoutCompleted: false,
          completionPercentage: 0);
    }
  }

  @override
  Future<models.NutritionProgressModel> getNutritionProgress(
      DateTime date) async {
    final key = _key('nutrition', date);
    try {
      // Read real data from local cache if present; never fabricate.
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.NutritionProgressModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
      // No data yet -> honest zeroed consumption (only targets defaulted).
      return models.NutritionProgressModel(
          date: date,
          caloriesConsumed: 0,
          calorieTarget: 2000,
          proteinConsumed: 0,
          proteinTarget: 150,
          carbsConsumed: 0,
          carbsTarget: 200,
          fatConsumed: 0,
          fatTarget: 60);
    } catch (e) {
      return models.NutritionProgressModel(
          date: date,
          caloriesConsumed: 0,
          calorieTarget: 2000,
          proteinConsumed: 0,
          proteinTarget: 150,
          carbsConsumed: 0,
          carbsTarget: 200,
          fatConsumed: 0,
          fatTarget: 60);
    }
  }

  @override
  Future<List<models.VitalMeasurementModel>> getVitals(DateTime date) async {
    final key = _key('vitals', date);
    try {
      // Read real data from local cache if present; never fabricate.
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        final list = (cached['list'] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return list
            .map((e) => models.VitalMeasurementModel.fromMap(e))
            .toList();
      }
      // No data yet -> empty list (screen renders empty-state).
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<models.BodyCompositionModel?> getBodyComposition(DateTime date) async {
    final key = _key('bodyComp', date);
    try {
      // Read real data from local cache if present; never fabricate.
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.BodyCompositionModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
      // No data yet -> null (screen renders empty-state).
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<models.MedicationScheduleModel>> getMedications(
      DateTime date) async {
    final key = _key('meds', date);
    try {
      // Read real data from local cache if present; never fabricate.
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        final list = (cached['list'] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return list
            .map((e) => models.MedicationScheduleModel.fromMap(e))
            .toList();
      }
      // No data yet -> empty list (screen renders empty-state).
      return [];
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> syncData(DateTime date) async {
    if (!supabase.SupabaseService.isConfigured) return;

    try {
      // 1. Fetch remote changes and update local Hive
      // await SupabaseService.client...

      // 2. Push local unsynced changes
      // await SupabaseService.client...

      // For now, this is a placeholder for future implementation
      await Future.delayed(const Duration(seconds: 1));
    } catch (e) {
      // Handle sync error (e.g. offline)
    }
  }
}
