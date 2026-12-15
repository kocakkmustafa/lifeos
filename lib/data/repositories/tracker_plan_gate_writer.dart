/// LIFE-099c2b6 — izci planı (`tracker_plans`) upsert yazımının yazma kapısı
/// girişi. `TrackerPlanWriter.upsertPlan` buraya devreder; akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü
/// `TrackerEntryGateWriter.executor`; kapı yokken eski doğrudan yol
/// `HiveService.writeTrackerPlan`, rejected/ham istisna → doğrudan,
/// rolledBack/failed → StateError). Değer olduğu gibi yazılır (plan kaydında
/// localSync* bayrağı yoktur). Plan silme (mezar taşı) kapsam dışıdır.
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
    Future<void> direct() => HiveService.writeTrackerPlan(id, data);
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return direct();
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
      scope: HiveService.currentScope(),
      id: id,
      stored: data,
      op: op,
      occurredAt: updatedAt is int ? updatedAt : null,
      direct: direct,
    );
  }
}
