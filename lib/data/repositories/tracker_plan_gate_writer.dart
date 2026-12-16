/// LIFE-099c2b6 — izci planı (`tracker_plans`) upsert yazımının yazma kapısı
/// girişi. `TrackerPlanWriter.upsertPlan` buraya devreder; akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü
/// `TrackerEntryGateWriter.executor`; kapı yokken eski doğrudan yol
/// `HiveService.writeTrackerPlan`; kapı bağlıyken rejected/ham istisna ya da
/// günlüğe hiç yazılmadan failed → plandaki kapsama doğrudan yazım, günlüğe
/// yazılmış rolledBack/failed → StateError). Değer olduğu gibi yazılır (plan
/// kaydında localSync* bayrağı yoktur; ileri adım yükü yeniden kurulmaz).
/// Plan silme [delete] ile aynı kapıdan geçer; mezar taşı yazımı kapsam dışıdır
/// (çağıran `deletePlan` yazar).
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerPlanGateWriter {
  static const String kind = 'tracker_plan';

  /// Plan silme (LIFE-099c2b9). Mezar taşını ÇAĞIRAN (`deletePlan`) önce
  /// yazar; bu yalnız içerik silmesidir. Kapı yokken eski yol
  /// (`HiveService.deleteTrackerPlan`, oturum kapsamı); bağlıyken günlüğe
  /// `tracker_plan`/delete girer, kapsam ÇAĞRI anındaki oturum kapsamıdır ve
  /// ret/çökme/günlüksüz failed'da doğrudan silme AYNI kapsama gider.
  /// `deleteTrackerRecordInScope` eski yol gibi veri-değişti bildirimi yapar.
  static Future<void> delete(String id) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.deleteTrackerPlan(id);
    final scope = HiveService.currentScope();
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: 'tracker_plans',
      kind: kind,
      label: 'tracker plan delete',
      scope: scope,
      id: id,
      stored: const {},
      op: WriteOp.delete,
      occurredAt: null,
      direct: () =>
          HiveService.deleteTrackerRecordInScope('tracker_plans', scope, id),
    );
  }

  /// Diriltme kapanışı: kimlik için mezar taşı (kalıcı olsun olmasın) varsa
  /// plan yazılmaz. Kapı yolunda kilit içinde ileri adımda ([guardForward]);
  /// doğrudan yolda da uygulanır (ret/çökme sonrası yedek yazım silmeyle
  /// yarışıp planı geri getirmesin). Mezar taşı oturum kapsamında okunur
  /// (hedef kapsam API'si yok): hesap değişmişse bu denetim korumaz (bilinen
  /// sınır). Kapısız eski yol bilerek değişmedi.
  static void _refuseIfTombstoned(String id) {
    if (HiveService.readTombstone(id) != null) {
      throw _PlanTombstoned(id);
    }
  }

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
    Future<void> direct() {
      if (HiveService.readTombstone(id) != null) {
        throw StateError('Plan was deleted (tombstone present)');
      }
      return HiveService.putTrackerRecordInScope(
        'tracker_plans',
        scope,
        id,
        data,
      );
    }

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
      guardForward: () => _refuseIfTombstoned(id),
    );
  }
}

/// Silinmiş (mezar taşlı) plana yazım reddi. Exception: kapı telafi eder
/// (rolledBack → çağıranda StateError); direct yolda olduğu gibi yayılır.
final class _PlanTombstoned implements Exception {
  const _PlanTombstoned(this.id);
  final String id;
  @override
  String toString() => 'Plan was deleted (tombstone present)';
}
