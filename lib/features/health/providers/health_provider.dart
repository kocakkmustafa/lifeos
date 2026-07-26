import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/repositories/health_repository.dart';

// Repository Provider
final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  return HealthRepositoryImpl();
});

// Selected Date Provider (Defaults to Today)
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// ─── DOMAIN PROVIDERS ────────────────────────────────────────────────────────

// 1. Health Score Provider
final healthScoreProvider =
    FutureProvider.family<HealthScoreModel, DateTime>((ref, date) async {
  final repository = ref.watch(healthRepositoryProvider);
  return repository.getDailyScore(date);
});

// v2 L-043 — 2..5 numaralı provider'lar (fitness / nutrition / vitals /
// bodyComp) SÖKÜLDÜ: yazarı olmayan Hive anahtarlarını okuyorlardı, yani
// yapısal olarak kalıcı boştular. Kanonik karşılıkları
// `health_detail_providers.dart` içinde, tek yazarın (`HealthRepositoryV2`)
// deposuna bağlı.

// 6. Medication Provider
final medicationProvider =
    FutureProvider.family<List<MedicationScheduleModel>, DateTime>(
        (ref, date) async {
  final repository = ref.watch(healthRepositoryProvider);
  return repository.getMedications(date);
});

// ─── AGGREGATED STATE (Optional, for simplified UI access if needed) ──────────
/*
 * We can keep the old 'HealthProvider' if we want a monolithic state object,
 * but for this refactor, it's better to use the granular FutureProviders above
 * which allows independent loading states for each widget.
 */
