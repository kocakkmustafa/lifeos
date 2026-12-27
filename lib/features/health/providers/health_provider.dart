import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/repositories/health_repository.dart';

// Repository Provider
final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return HealthRepositoryImpl();
});

// Selected Date Provider (Defaults to Today)
final selectedDateProvider = Provider<DateTime>(
  (ref) => ref.watch(appDayProvider),
);

// ─── DOMAIN PROVIDERS ────────────────────────────────────────────────────────

// v2 C dalgası (2026-07-29): healthScoreProvider SÖKÜLDÜ — üretimde
// OLMAYAN 'health_scores' tablosunu sorguluyordu (L-041 kanıtı) ve hiçbir
// ekran tüketmiyordu; hata sessizce yutulup boş modele düşüyordu.

// v2 L-043 — 2..5 numaralı provider'lar (fitness / nutrition / vitals /
// bodyComp) SÖKÜLDÜ: yazarı olmayan Hive anahtarlarını okuyorlardı, yani
// yapısal olarak kalıcı boştular. Kanonik karşılıkları
// `health_detail_providers.dart` içinde, tek yazarın (`HealthRepositoryV2`)
// deposuna bağlı.

// 6. Medication Provider
final medicationProvider =
    FutureProvider.family<List<MedicationScheduleModel>, DateTime>((
      ref,
      date,
    ) async {
      final repository = ref.watch(healthRepositoryProvider);
      return repository.getMedications(date);
    });

// ─── AGGREGATED STATE (Optional, for simplified UI access if needed) ──────────
/*
 * We can keep the old 'HealthProvider' if we want a monolithic state object,
 * but for this refactor, it's better to use the granular FutureProviders above
 * which allows independent loading states for each widget.
 */
