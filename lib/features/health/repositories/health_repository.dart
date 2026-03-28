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

      // Default data when no remote or cache available
      final data = models.HealthScoreModel(
        date: date,
        fitnessScore: 78,
        dietScore: 65,
        recoveryScore: 82,
        sleepScore: 90,
        stressLevel: 3,
        energyLevel: 8,
      );

      // Cache data
      await hive.HiveService.healthV2CacheBox.put(key, data.toMap());
      return data;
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
      final data = models.FitnessProgressModel(
        date: date,
        steps: 8432,
        activeMinutes: 45,
        caloriesBurned: 2100,
        workoutCompleted: true,
        workoutPlanName: "Upper Body Power",
        completionPercentage: 1.0,
      );
      await hive.HiveService.healthV2CacheBox.put(key, data.toMap());
      return data;
    } catch (e) {
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.FitnessProgressModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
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
      final data = models.NutritionProgressModel(
        date: date,
        caloriesConsumed: 1850,
        calorieTarget: 2200,
        proteinConsumed: 140,
        proteinTarget: 180,
        carbsConsumed: 200,
        carbsTarget: 250,
        fatConsumed: 60,
        fatTarget: 70,
        waterConsumedMl: 1500,
        waterTargetMl: 3000,
      );
      await hive.HiveService.healthV2CacheBox.put(key, data.toMap());
      return data;
    } catch (e) {
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.NutritionProgressModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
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
      final data = [
        models.VitalMeasurementModel(
          type: models.HealthMetricType.heartRate,
          value: 72,
          unit: 'bpm',
          timestamp: DateTime.now(),
          source: models.MetricSource.wearable,
        ),
        models.VitalMeasurementModel(
          type: models.HealthMetricType.bloodOxygen,
          value: 98,
          unit: '%',
          timestamp: DateTime.now(),
          source: models.MetricSource.wearable,
        ),
      ];
      await hive.HiveService.healthV2CacheBox
          .put(key, {'list': data.map((e) => e.toMap()).toList()});
      return data;
    } catch (e) {
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        final list = (cached['list'] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return list
            .map((e) => models.VitalMeasurementModel.fromMap(e))
            .toList();
      }
      return [];
    }
  }

  @override
  Future<models.BodyCompositionModel?> getBodyComposition(DateTime date) async {
    final key = _key('bodyComp', date);
    try {
      final data = models.BodyCompositionModel(
        date: date,
        weight: 75.5,
        bodyFatPercentage: 15.2,
        muscleMassPercentage: 42.5,
      );
      await hive.HiveService.healthV2CacheBox.put(key, data.toMap());
      return data;
    } catch (e) {
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        return models.BodyCompositionModel.fromMap(
            Map<String, dynamic>.from(cached));
      }
      return null;
    }
  }

  @override
  Future<List<models.MedicationScheduleModel>> getMedications(
      DateTime date) async {
    final key = _key('meds', date);
    try {
      final data = [
        models.MedicationScheduleModel(
          id: '1',
          name: 'Vitamin D3',
          dosage: '5000 IU',
          scheduledTime: DateTime(date.year, date.month, date.day, 8, 0),
          isTaken: true,
          type: 'supplement',
        ),
        models.MedicationScheduleModel(
          id: '2',
          name: 'Magnesium',
          dosage: '400 mg',
          scheduledTime: DateTime(date.year, date.month, date.day, 21, 0),
          isTaken: false,
          type: 'supplement',
        ),
      ];
      await hive.HiveService.healthV2CacheBox
          .put(key, {'list': data.map((e) => e.toMap()).toList()});
      return data;
    } catch (e) {
      final cached = hive.HiveService.healthV2CacheBox.get(key);
      if (cached != null) {
        final list = (cached['list'] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return list
            .map((e) => models.MedicationScheduleModel.fromMap(e))
            .toList();
      }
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
