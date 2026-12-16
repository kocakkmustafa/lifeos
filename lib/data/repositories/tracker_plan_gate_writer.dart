/// LIFE-099c2b6 — izci planı (`tracker_plans`) upsert yazımının yazma kapısı
/// girişi. `TrackerPlanWriter.upsertPlan` buraya devreder; akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü
/// `TrackerEntryGateWriter.executor`; kapı yokken eski doğrudan yol
/// `HiveService.writeTrackerPlan`; kapı bağlıyken rejected/ham istisna ya da
/// günlüğe hiç yazılmadan failed → plandaki kapsama doğrudan yazım, günlüğe
/// yazılmış rolledBack/failed → StateError). Değer olduğu gibi yazılır (plan
/// kaydında localSync* bayrağı yoktur; ileri adım yükü yeniden kurulmaz).
/// Plan silme (mezar taşı) kapsam dışıdır.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerPlanGateWriter {
  static const String kind = 'tracker_plan';

  /// [data] = `TrackerPlan.toMap()`. Kalıcı silinmiş kimlik/izci: StateError.
  static Future<void> write(
    String id,
    Map<String, dynamic> data, {
    required WriteOp op,
  }) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.writeTrackerPlan(id, data);
    final scope = HiveService.currentScope();
    // Doğrudan yol PLANDAKİ kapsama yazar (girdi yazıcısıyla aynı): arada
    // hesap değişse de plan yanlış hesaba gitmez.
    Future<void> direct() =>
        HiveService.putTrackerRecordInScope('tracker_plans', scope, id, data);
    final trackerId = data['trackerId'] ?? data['categoryId'];
    if (HiveService.isPermanentlyErased(
      id,
      trackerId: trackerId is String ? trackerId : null,
    )) {
      throw StateError('Record was permanently erased');
    }
    final updatedAt = data['updatedAtEpochMs'];
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: 'tracker_plans',
      kind: kind,
      label: 'tracker plan',
      scope: scope,
      id: id,
      stored: data,
      op: op,
      occurredAt: updatedAt is int ? updatedAt : null,
      direct: direct,
    );
  }
}
