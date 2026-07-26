import 'package:lifeos/core/services/supabase_service.dart' as supabase;
import 'package:lifeos/features/health/models/health_models.dart' as models;
import 'package:lifeos/core/storage/hive_service.dart' as hive;

/// v2 L-043 — SÖKÜLEN DÖRT OKUYUCU.
///
/// Bu sınıf `_key('fitness'|'nutrition'|'vitals'|'bodyComp', date)`
/// anahtarlarını okuyordu. `healthV2CacheBox.put` çağrılarının tamamı
/// tarandı: bu dört anahtara YAZAN kod yoktu — dördü de yapısal olarak
/// kalıcı boştu. En keskin hâli split-brain'di: kullanıcı vücut ölçümünü
/// GERÇEKTEN kaydediyor (`HealthRepositoryV2.saveBodyMeasurement` /
/// `saveBiometric`) ama ekran `bodyComp`'u okuduğu için "Henüz vücut verisi
/// yok" diyordu.
///
/// Dördü de `health_detail_providers.dart` üzerinden kanonik depoya
/// (`HealthRepositoryV2` — tek yazar) taşındı ve buradan SÖKÜLDÜ. İkinci bir
/// okuma yolu bırakmak, aynı ayrışmanın geri gelmesinin yoludur.
///
/// Burada kalan iki metot yazarıyla TUTARLI: `meds` anahtarına
/// `medication_detail_screen` yazıyor, `score` anahtarını Supabase yolu
/// dolduruyor.
abstract class HealthRepository {
  Future<models.HealthScoreModel> getDailyScore(DateTime date);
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
