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
import 'package:lifeos/core/storage/record_write_lock.dart';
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
  /// [scope] verilirse (ör. `deletePlan` başta okur) silme O kapsamda yapılır;
  /// verilmezse çağrı anındaki oturum kapsamı.
  static Future<void> delete(String id, {String? scope}) async {
    final ex = TrackerEntryGateWriter.executor;
    final target = scope ?? HiveService.currentScope();
    if (ex == null) {
      return target == HiveService.currentScope()
          ? HiveService.deleteTrackerPlan(id)
          : HiveService.deleteTrackerRecordInScope('tracker_plans', target, id);
    }
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: 'tracker_plans',
      kind: kind,
      label: 'tracker plan delete',
      scope: target,
      id: id,
      stored: const {},
      op: WriteOp.delete,
      occurredAt: null,
      direct: () =>
          HiveService.deleteTrackerRecordInScope('tracker_plans', target, id),
    );
  }

  /// Diriltme kapanışı: kimlik için mezar taşı (kalıcı olsun olmasın) varsa
  /// plan yazılmaz. Kapı yolunda kilit içinde ileri adımda ([guardForward]);
  /// doğrudan yolda da uygulanır (ret/çökme sonrası yedek yazım silmeyle
  /// yarışıp planı geri getirmesin). Mezar taşı HEDEF kapsamda okunur
  /// (`readTombstoneInScope`), oturum kapsamında değil. Kapısız eski yol
  /// bilerek değişmedi.
  static void _refuseIfTombstoned(String scope, String id) {
    if (HiveService.readTombstoneInScope(scope, id) != null) {
      throw _PlanTombstoned(id);
    }
  }

  /// LIFE-099c2b9 takip: plan HEM canlı HEM bizim cihazın mezar taşlı kalabilir
  /// (silme hesap değişiminde düştü; mezar taşı yazıldıktan sonra süreç öldü;
  /// yedekten geri yükleme ikisini birlikte yazdı). Kullanıcı planı DÜZENLİYOR:
  /// son açık niyeti düzenlemedir; plan canlı görünür ve hiçbir veri
  /// kaybedilmez, bu yüzden mezar taşı düşer ve plan yeniden düzenlenebilir olur.
  /// Silinmiş (canlı satırı olmayan), kalıcı, başka cihazın ya da başka türün
  /// mezar taşına DOKUNULMAZ (yazım eskisi gibi reddedilir). Kayıt kilidi
  /// altında, hesap denetimi ve canlı satır/mezar taşı yeniden okuması kilit
  /// İÇİNDE; hesap değiştiyse atlanır (yazım yine eskisi gibi reddedilir).
  static Future<void> _dropStaleOwnTombstone(String scope, String id) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    await RecordWriteLock.run<void>([id], () async {
      if (HiveService.currentScope() != scope) return;
      final tomb = HiveService.readTombstoneInScope(scope, id);
      if (tomb == null || tomb['permanent'] == true) return;
      if (tomb['entityType'] != kind || tomb['deviceId'] != deviceId) return;
      if (HiveService.readTrackerRecordInScope('tracker_plans', scope, id) ==
          null) {
        return;
      }
      await HiveService.deleteTombstone(id);
    });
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
      if (HiveService.readTombstoneInScope(scope, id) != null) {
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
    if (op == WriteOp.update) await _dropStaleOwnTombstone(scope, id);
    // Giriş denetimi: günlük satırı açılmadan açık hata (kilit içi denetim de
    // ayrıca durur; bu yalnız erken ve temiz ret).
    if (HiveService.readTombstoneInScope(scope, id) != null) {
      throw StateError('Plan was deleted (tombstone present)');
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
      guardForward: () => _refuseIfTombstoned(scope, id),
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
