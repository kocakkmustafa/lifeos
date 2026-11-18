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
  Future<List<models.MedicationScheduleModel>> getMedications(DateTime date);
  Future<void> syncData(DateTime date);
}

class HealthRepositoryImpl implements HealthRepository {
  // Helper to generate keys
  String _key(String prefix, DateTime date) =>
      '${prefix}_${date.year}_${date.month}_${date.day}';

  @override
  Future<List<models.MedicationScheduleModel>> getMedications(
    DateTime date,
  ) async {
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
