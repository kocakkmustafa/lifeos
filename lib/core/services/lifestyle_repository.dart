import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';

/// Reactive read-only provider for lifestyle activities.
final lifestyleActivitiesProvider = Provider<List<LifestyleActivity>>((ref) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readLifestyleActivities();
  final items = <LifestyleActivity>[];
  for (final map in raw) {
    // Aynı kutuda başka biçimli satırlar (yaşam faktörleri `lf_…`) olabilir;
    // okunamayan satır atlanır, ekran hata göstermez.
    try {
      items.add(LifestyleActivity.fromMap(map));
    } catch (_) {}
  }
  items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return items;
});

/// Writer class for lifestyle CRUD – mirrors TrackerWriter / CategoryWriter.
class LifestyleWriter {
  static Future<void> addActivity(LifestyleActivity activity) =>
      LifestyleGateWriter.write(activity.id, activity.toMap());

  static Future<void> updateActivity(LifestyleActivity activity) =>
      LifestyleGateWriter.write(activity.id, activity.toMap());

  /// Silme kapıdan GEÇMEZ (LIFE-099c2d, sert silme): kapıdaki delete satırı
  /// silinen değeri günlükte bırakırdı. Doğrudan silme kayıt kilidi altında
  /// yapılır, ardından o kaydın günlük ters bilgisi boşaltılır.
  static Future<void> deleteActivity(String id) =>
      RecordErasureHook.guard<void>([id], () async {
        await HiveService.deleteLifestyleActivity(id);
        await RecordErasureHook.erased(id);
      });
}
