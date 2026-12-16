/// LIFE-099c2b8 — izci kaydının (`trackers`) kendi yazımlarının yazma kapısı
/// girişi. `TrackerWriter` (oluştur/güncelle/arşivle/arşivden çıkar) buraya
/// devreder; akış [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı
/// yürütücü `TrackerEntryGateWriter.executor`; kapı yokken eski doğrudan yol
/// `HiveService.writeTracker(s)`; kapı bağlıyken rejected/ham istisna ya da
/// günlüğe hiç yazılmadan failed → plandaki kapsama doğrudan yazım, günlüğe
/// yazılmış rolledBack/failed → StateError). Değer olduğu gibi yazılır.
///
/// Toplu yazım (`writeAll`) kapı bağlıyken tek Hive putAll DEĞİL, kayıt başına
/// ayrı tek adımlı commit'tir (WriteGate.planHive tek adımlıdır). Süreç
/// ortada ölürse grubun bir kısmı yazılmış kalabilir; kapasite ön denetimi
/// grup için çağıran tarafça önceden yapıldığından sınır aşılmaz.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerGateWriter {
  static const String kind = 'tracker';
  static const String _box = 'trackers';

  /// [data] = `Tracker.toMap()`. Kalıcı silinmiş kimlik: StateError.
  static Future<void> write(
    String id,
    Map<String, dynamic> data, {
    required WriteOp op,
  }) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.writeTracker(id, data);
    return _commit(ex, HiveService.currentScope(), id, data, op);
  }

  /// Çok kayıtlı yazım. Kapı yokken eski tek toplu yol; kapı bağlıyken kayıtlar
  /// SIRAYLA ayrı commit edilir (op: [existingIds] içindeyse update, değilse
  /// create), her kayıttan önce [beforeEach] çağrılır.
  static Future<void> writeAll(
    Map<String, Map<String, dynamic>> records, {
    required Set<String> existingIds,
    void Function()? beforeEach,
  }) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.writeTrackers(records);
    final scope = HiveService.currentScope();
    for (final e in records.entries) {
      beforeEach?.call();
      await _commit(
        ex,
        scope,
        e.key,
        e.value,
        existingIds.contains(e.key) ? WriteOp.update : WriteOp.create,
      );
    }
  }

  static Future<void> _commit(
    StoreExecutor ex,
    String scope,
    String id,
    Map<String, dynamic> data,
    WriteOp op,
  ) {
    // Doğrudan yol PLANDAKİ kapsama yazar (girdi yazıcısıyla aynı).
    Future<void> direct() =>
        HiveService.putTrackerRecordInScope(_box, scope, id, data);
    if (HiveService.isPermanentlyErased(id)) {
      throw StateError('Record was permanently erased');
    }
    final updatedAt = data['updatedAtEpochMs'];
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: _box,
      kind: kind,
      label: 'tracker',
      scope: scope,
      id: id,
      stored: data,
      op: op,
      occurredAt: updatedAt is int ? updatedAt : null,
      direct: direct,
    );
  }
}
