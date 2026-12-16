/// LIFE-099c2c1 — kalıcı silmenin (`TrackerErasureService._purge`) içerik
/// silme adımının yazma kapısı girişi. Kalıcı silme mezar taşı
/// (`writePermanentErasures`, eşitleme iç işi) AYRI ve ÖNCE yazılır; bu yalnız
/// kayıt satırını siler: izci (`tracker`), girdi (`tracker_entry`), plan
/// (`tracker_plan`). Akış [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR.
///
/// Kapı bağlıyken silme günlüğe `delete` olarak girer (kilit: `erase:<kimlik>`
/// + hedef kilidi, commit'in kendisi alır). Kapı yokken (test, kurulum henüz
/// bitmedi/başarısız) eski doğrudan yol, ama aynı kayıt kilidi altında
/// ([RecordWriteLock]).
///
/// Hesap denetimi: silme, [scope] (silme niyetinin yazıldığı hesap) ile oturum
/// kapsamı aynı değilken YAPILMAZ ([BackupOperationCancelled]). Denetim hesap
/// değişimi bariyeri ([AccountSwitchBarrier.hold]) içinde yapılır, commit aynı
/// bariyerde iç içe sayılır; yani denetimle silme arasında kapsam değişemez.
/// Reddedilen silme başka hesabın satırına HİÇ dokunmaz; satır ve mezar taşı
/// özgün hesapta kalır. Oturumlu hesap yeniden açılınca (`synchronize` →
/// `_purge`) aynı niyet tamamlanır (silme idempotenttir). Misafir kapsamında
/// `synchronize` oturumsuz çalışmaz: kkendiliğinden hiçbir şey tamamlanmaz,
/// kullanıcı silmeyi yeniden yapar. Ayrıca kapı hedefi reddedecekse (`::`,
/// aşırı uzun anahtar, boş kimlik) silme eski doğrudan yoldan yapılır.
library;

import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerErasureGateWriter {
  /// [type] = `tracker` | `entry` | `plan` (mezar taşı varlık türleri).
  /// [verify] hesap bariyeri içinde (ve kapısız yolda kayıt kilidi içinde)
  /// çağrılır; kira iptalinde fırlatır.
  static Future<void> delete(
    String type,
    String id, {
    required String scope,
    void Function()? verify,
  }) {
    final (box, kind, label) = switch (type) {
      'tracker' => ('trackers', TrackerGateWriter.kind, 'tracker erase'),
      'entry' => (
        'tracker_entries',
        TrackerEntryGateWriter.kind,
        'tracker entry erase',
      ),
      'plan' => (
        'tracker_plans',
        TrackerPlanGateWriter.kind,
        'tracker plan erase',
      ),
      _ => throw ArgumentError.value(type, 'type', 'unknown erasure type'),
    };
    void check() {
      verify?.call();
      if (HiveService.currentScope() != scope) {
        throw const BackupOperationCancelled();
      }
    }

    return AccountSwitchBarrier.hold<void>(() async {
      check();
      final ex = TrackerEntryGateWriter.executor;
      Future<void> direct() =>
          HiveService.deleteTrackerRecordInScope(box, scope, id);
      // Targets the gate would refuse (`::`, over-long key, empty id) keep the
      // old direct delete: such a row must not block the purge forever.
      if (ex == null || !_gateable(scope, id)) {
        return RecordWriteLock.run<void>([id], () async {
          check();
          await direct();
        });
      }
      return TrackerEntryGateWriter.commitRecord(
        ex,
        box: box,
        kind: kind,
        label: label,
        scope: scope,
        id: id,
        stored: const {},
        op: WriteOp.delete,
        occurredAt: null,
        direct: direct,
      );
    });
  }

  /// Mirrors `WriteGate.planHive` / `TrackerHiveExecutor` target rules.
  static bool _gateable(String scope, String id) =>
      scope.isNotEmpty &&
      id.trim().isNotEmpty &&
      !scope.contains('::') &&
      !id.contains('::') &&
      '$scope::$id'.length <= 255;
}
